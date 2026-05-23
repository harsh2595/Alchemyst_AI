import os
import time
import uuid
from importlib import metadata
from typing import Any, Dict, List

import gguf
from iii import InitOptions, Logger, register_worker
from transformers import AutoModelForCausalLM, AutoTokenizer

if getattr(gguf, "__version__", "N/A") == "N/A":
    gguf.__version__ = metadata.version("gguf")

MODEL_ID = os.environ.get("MODEL_ID", "ggml-org/gemma-3-270m-GGUF")
GGUF_FILE = os.environ.get("GGUF_FILE", "gemma-3-270m-Q8_0.gguf")
MAX_NEW_TOKENS_LIMIT = int(os.environ.get("MAX_NEW_TOKENS_LIMIT", "512"))

iii = register_worker(
    os.environ.get("III_URL", "ws://127.0.0.1:49134"),
    InitOptions(worker_name="inference-worker"),
)
logger = Logger()

logger.info(f"Loading model {MODEL_ID}/{GGUF_FILE}")
tokenizer = AutoTokenizer.from_pretrained(MODEL_ID, gguf_file=GGUF_FILE)
model = AutoModelForCausalLM.from_pretrained(MODEL_ID, gguf_file=GGUF_FILE)

tokenizer.chat_template = """{{ bos_token }}
{%- if messages[0]['role'] == 'system' -%}
    {%- if messages[0]['content'] is string -%}
        {%- set first_user_prefix = messages[0]['content'] + '\n\n' -%}
    {%- else -%}
        {%- set first_user_prefix = messages[0]['content'][0]['text'] + '\n\n' -%}
    {%- endif -%}
    {%- set loop_messages = messages[1:] -%}
{%- else -%}
    {%- set first_user_prefix = "" -%}
    {%- set loop_messages = messages -%}
{%- endif -%}
{%- for message in loop_messages -%}
    {%- if (message['role'] == 'user') != (loop.index0 % 2 == 0) -%}
        {{ raise_exception("Conversation roles must alternate user/assistant/user/assistant/...") }}
    {%- endif -%}
    {%- if (message['role'] == 'assistant') -%}
        {%- set role = "model" -%}
    {%- else -%}
        {%- set role = message['role'] -%}
    {%- endif -%}
    {{ '<start_of_turn>' + role + '\n' + (first_user_prefix if loop.first else "") }}
    {{ message['content'] | trim }}
    {{ '<end_of_turn>\n' }}
{%- endfor -%}
{%- if add_generation_prompt -%}
    {{'<start_of_turn>model\n'}}
{%- endif -%}
"""


def _messages_from_payload(payload: Dict[str, Any]) -> List[Dict[str, str]]:
    messages = payload.get("messages", [])
    if not isinstance(messages, list) or not messages:
        raise ValueError("payload.messages must be a non-empty list")
    return messages


def run_inference_handler(payload: Dict[str, Any]) -> Dict[str, Any]:
    messages = _messages_from_payload(payload)
    requested_max_tokens = int(payload.get("max_new_tokens", 128))
    max_new_tokens = max(1, min(requested_max_tokens, MAX_NEW_TOKENS_LIMIT))
    temperature = float(payload.get("temperature", 0.0))

    prompt = tokenizer.apply_chat_template(
        messages,
        tokenize=False,
        add_generation_prompt=True,
    )
    inputs = tokenizer(prompt, return_tensors="pt").to(model.device)

    started_at = time.time()
    generation_kwargs = {
        **inputs,
        "max_new_tokens": max_new_tokens,
        "do_sample": temperature > 0,
    }
    if temperature > 0:
        generation_kwargs["temperature"] = temperature

    output = model.generate(**generation_kwargs)
    completion_ids = output[0][inputs["input_ids"].shape[-1] :]
    completion = tokenizer.decode(completion_ids, skip_special_tokens=True).strip()

    prompt_tokens = int(inputs["input_ids"].shape[-1])
    completion_tokens = int(completion_ids.shape[-1])
    logger.info(
        f"inference completed in {time.time() - started_at:.2f}s "
        f"prompt_tokens={prompt_tokens} completion_tokens={completion_tokens}"
    )

    return {
        "id": f"chatcmpl-{uuid.uuid4().hex[:12]}",
        "object": "chat.completion",
        "created": int(time.time()),
        "model": MODEL_ID,
        "choices": [
            {
                "index": 0,
                "message": {"role": "assistant", "content": completion},
                "finish_reason": "stop",
            }
        ],
        "usage": {
            "prompt_tokens": prompt_tokens,
            "completion_tokens": completion_tokens,
            "total_tokens": prompt_tokens + completion_tokens,
        },
    }


iii.register_function("inference::run_inference", run_inference_handler)
logger.info("Inference worker started and listening for RPC calls")
