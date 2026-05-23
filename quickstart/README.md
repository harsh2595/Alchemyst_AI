# Distributed Inferencing Prototype

This quickstart is adapted for the DevOps assignment deployment. The TypeScript caller worker and the iii engine run on the private `caller-worker` VM. The Python `inference-worker` runs on a separate private VM and connects to the caller VM's iii WebSocket bridge over the VPC private subnet.

| Worker | Language | Function | Does |
| --- | --- | --- | --- |
| `caller-worker` | TypeScript | `inference::get_response` | Accepts a chat payload and calls the Python inference worker through iii RPC. |
| `caller-worker` | TypeScript | `http::run_inference_over_http` | Binds `POST /v1/chat/completions` to the caller function and returns JSON. |
| `inference-worker` | Python | `inference::run_inference` | Loads `gemma-3-270m` GGUF on CPU and returns an OpenAI-style chat completion JSON body. |
