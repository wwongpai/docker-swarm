# Datadog Docker Swarm Showcase

This repo is a minimal Docker Swarm stack that demonstrates Datadog APM with a
Java Spring Boot app and a PHP Laravel app. It includes images with and without
APM instrumentation so you can compare baseline vs traced services.

References:
- Docker Agent: https://docs.datadoghq.com/containers/docker/?tab=linux
- Tracing Docker Apps: https://docs.datadoghq.com/containers/docker/apm/?tab=linux
- Unified Service Tagging (Docker): https://docs.datadoghq.com/getting_started/tagging/unified_service_tagging/?tab=docker#containerized-environment
- Sync Datadog images with a private registry: https://docs.datadoghq.com/containers/guide/sync_container_images

## What this stack does

- Runs the Datadog Agent in global mode to collect metrics, logs, and traces.
- Uses standard tracer instrumentation in app images.
- Applies UST via `DD_SERVICE`, `DD_ENV`, `DD_VERSION` and Docker labels.
- Sends all telemetry to Datadog US1 (`datadoghq.com`).

## Datadog images through your Docker Hub repo

Mirror Datadog images to your Docker Hub repo (`wwongpai`) so Swarm pulls from
your local registry namespace rather than the public `datadog/*` namespace.

```bash
docker pull datadog/agent:latest
docker tag datadog/agent:latest wwongpai/datadog-agent:latest
docker push wwongpai/datadog-agent:latest
```

If you add other Datadog images later, mirror them the same way.

## Base images and demo apps (macOS M1)

The demo app Dockerfiles reference images from `wwongpai/*` to avoid public pulls.
Mirror the base images first:

```bash
./scripts/mirror_base_images.sh
```

Build and push the base (no instrumentation) demo apps (defaults to `linux/arm64` for M1):

```bash
./scripts/build_push_apps.sh
```

Build and push the instrumented demo apps:

```bash
./scripts/build_push_instrumented_apps.sh
```

If you need another platform:

```bash
PLATFORM=linux/amd64 ./scripts/build_push_apps.sh
```

## Deploy

1. Ensure your images exist:
   - Base images (no instrumentation):
     - `wwongpai/springboot-ssi-demo:latest`
     - `wwongpai/laravel-ssi-demo:latest`
   - Instrumented images:
     - `wwongpai/springboot-ssi-demo-instrumented:latest`
     - `wwongpai/laravel-ssi-demo-instrumented:latest`

2. Initialize Swarm (if not already):

```bash
docker swarm init
```

3. Deploy the stack:

```bash
docker stack deploy -c docker-stack.no-agent.yml ssi-demo
```

4. Deploy with Datadog Agent + instrumented images:

```bash
docker stack deploy -c docker-stack.with-agent.yml ssi-demo
```

5. Deploy only the Datadog Agent (Swarm global service):

```bash
docker stack deploy -c docker-stack.agent-only.yml ssi-demo
```

## Showcase Guide (Docker Swarm + Datadog APM)

### 1) How Docker Swarm differs from a single Docker host
- Swarm uses **services** and **tasks** instead of one-off containers.
- Services can be **replicated** or **global** (one per node).
- Uses **overlay networks** for multi-node networking and DNS-based service discovery.
- Supports rolling updates, self-healing, and scheduling across nodes.

### 2) How Datadog Agent works in Swarm
- Run the Agent as a **global service** so each node has an Agent.
- Apps send traces to the Agent over TCP `8126`.
- SSI is not officially supported in Swarm, so use **standard tracers** inside app images.

### 3) Instrument the apps (Java + PHP)
- Java: include `dd-java-agent` and set `JAVA_TOOL_OPTIONS="-javaagent:/datadog/dd-java-agent.jar"`.
- PHP: install `ddtrace` using the `datadog-setup.php` script during image build.
- Use the instrumented images:
  - `wwongpai/springboot-ssi-demo-instrumented:latest`
  - `wwongpai/laravel-ssi-demo-instrumented:latest`

### 4) Deploy Agent as a global service
```bash
docker stack deploy -c docker-stack.agent-only.yml ssi-demo
```

### 5) Deploy traced apps
```bash
docker stack deploy -c docker-stack.traced-apps.yml ssi-demo
```

### 6) Check if it works
- App endpoints:
  - `http://localhost:8080/work`
  - `http://localhost:8081/work`
- Agent trace stats:
```bash
AGENT_ID=$(docker ps --filter name=ssi-demo_datadog-agent -q | head -n1)
docker exec $AGENT_ID /opt/datadog-agent/bin/agent/agent status | grep -A12 -i 'Receiver (previous minute)'
```

### 7) Tips for investigation
- Enable tracer debug logs (already set in stack files): `DD_TRACE_DEBUG=true`
- Check tracer logs:
  - Java: `docker service logs ssi-demo_springboot-app --tail 200`
  - PHP: `docker service logs ssi-demo_laravel-app --tail 200`
- Validate connectivity to Agent:
```bash
SPRING_ID=$(docker ps --filter name=ssi-demo_springboot-app -q | head -n1)
docker exec $SPRING_ID bash -c 'exec 3<>/dev/tcp/ssi-demo_datadog-agent/8126; echo -e "GET /info HTTP/1.0\\r\\n\\r\\n" >&3; head -n 1 <&3'
```

## Notes

- If your apps listen on different ports, update the `ports` section.
- The stack includes `DD_LOGS_INJECTION=true` so log correlation works when
  the tracer supports it.
- UST tags are applied via env vars and labels as recommended for containers.
