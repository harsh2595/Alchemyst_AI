import { Logger, registerWorker } from "iii-sdk";

type ChatMessage = {
  role: "system" | "user" | "assistant";
  content: string;
};

type ChatRequest = {
  messages?: ChatMessage[];
  max_new_tokens?: number;
  temperature?: number;
};

const iii = registerWorker(process.env.III_URL ?? "ws://127.0.0.1:49134");
const logger = new Logger();

iii.registerFunction("inference::get_response", async (payload: ChatRequest) => {
  logger.info("inference::get_response called in TypeScript", payload);

  return iii.trigger({
    function_id: "inference::run_inference",
    payload,
  });
});

iii.registerFunction(
  "http::run_inference_over_http",
  async (payload: { body?: ChatRequest }) => {
    const body = payload.body ?? {};

    if (!Array.isArray(body.messages) || body.messages.length === 0) {
      return {
        status_code: 400,
        body: {
          error: {
            message: "Request body must include a non-empty messages array.",
            type: "invalid_request_error",
          },
        },
        headers: { "Content-Type": "application/json" },
      };
    }

    try {
      const result = await iii.trigger({
        function_id: "inference::get_response",
        payload: body,
      });

      return {
        status_code: 200,
        body: result,
        headers: { "Content-Type": "application/json" },
      };
    } catch (error) {
      logger.error("Inference request failed", error);
      return {
        status_code: 502,
        body: {
          error: {
            message: error instanceof Error ? error.message : String(error),
            type: "inference_worker_error",
          },
        },
        headers: { "Content-Type": "application/json" },
      };
    }
  },
);

iii.registerTrigger({
  type: "http",
  function_id: "http::run_inference_over_http",
  config: { api_path: "/v1/chat/completions", http_method: "POST" },
});

logger.info("Caller worker started and listening for HTTP-triggered inference");
