# Dynamo Quickstart

This repository provides a quick start setup for running NVIDIA AI Dynamo, a distributed inference system for large language models using vLLM.

## Architecture

This setup deploys the following services:
- **Dynamo Frontend**: HTTP API endpoint (port 8000)
- **Dynamo Prefill Worker**: Handles prompt processing on GPUs 0-3
- **Dynamo Decode Worker**: Handles token generation on GPUs 4-7
- **NATS Server**: Message broker for inter-service communication
- **etcd Server**: Distributed coordination and configuration

The default model is `meta-llama/Llama-3.3-70B-Instruct` with tensor parallelism across 4 GPUs per worker.

## Prerequisites

- Docker and Docker Compose
- NVIDIA GPU support (8 GPUs configured by default)
- NVIDIA Container Toolkit

## Getting Started

### 1. Configure Environment Variables

Copy or rename the example environment file to `.env`:

```bash
cp example.env .env
```

If you're accessing a gated model (e.g., Llama 3.3 70B), edit the `.env` file and add your HuggingFace token:

```bash
HF_TOKEN=your_huggingface_token_here
```

You can create a HuggingFace token at https://huggingface.co/settings/tokens

### 2. Start the Services

Run the following command to start all services in detached mode:

```bash
docker compose up -d
```

### 3. Monitor the Startup

Follow the logs to monitor the services as they start up. Wait until the Dynamo services are fully initialized:

```bash
docker compose logs -f
```

This may take several minutes as the model needs to be downloaded and loaded into GPU memory.

You will see log output like the logs below once the model is ready for inference:

```
dynamo-frontend-1  | 2026-02-03T18:48:24.778530Z  INFO dynamo_llm::discovery::watcher: Chat completions is ready
dynamo-frontend-1  | 2026-02-03T18:48:24.778669Z  INFO dynamo_llm::kv_router::prefill_router: Activating prefill router router_mode=KV
dynamo-frontend-1  | 2026-02-03T18:48:24.785250Z  INFO dynamo_llm::kv_router::scheduler: Runtime config found for worker_id: 4121246816007893769
dynamo-frontend-1  | 2026-02-03T18:48:24.798715Z  INFO dynamo_llm::discovery::watcher: Completions is ready
dynamo-frontend-1  | 2026-02-03T18:48:24.798721Z  INFO dynamo_llm::discovery::watcher: added model model_name="meta-llama/Llama-3.3-70B-Instruct" namespace="dynamo"
dynamo-frontend-1  | 2026-02-03T18:48:24.807016Z  INFO dynamo_llm::kv_router: KV Routing initialized
dynamo-frontend-1  | 2026-02-03T18:48:24.807047Z  INFO dynamo_llm::kv_router::prefill_router: Prefill router activated successfully router_mode=KV
```

### 4. Make a Test Request

In a new terminal, run the test curl request to send a request to the Dynamo frontend:

```bash
./make-request.sh
```

This will send a sample inference request to the API and display the response.

### Troubleshooting

- If the test request returns a `503 Service Unavailable`, Dynamo is not ready yet. Check the logs (individually if needed; e.g. `docker compose logs -f dynamo-prefill`) to ensure that none of the services have failed to start. 
- You can also run `docker ps` and confirm that all five service containers (etcd, nats, frontend, prefill, and decode) are still running and have not crashed.
- If the containers appear to be healthy but Dynamo is still not reachable, bouncing the Dynamo containers may help. To do so, run `docker compose up -d --force-recreate dynamo-frontend dynamo-prefill dynamo-decode`

## Configuration

- Model and service settings can be modified in [docker-compose.yml](docker-compose.yml)
- Your HF_TOKEN (Huggingface token) should be placed in the [.env](.env) file

## Stopping the Services

To stop and remove all containers:

```bash
docker compose down
```

To also remove the cached model volumes:

```bash
docker compose down -v
```
