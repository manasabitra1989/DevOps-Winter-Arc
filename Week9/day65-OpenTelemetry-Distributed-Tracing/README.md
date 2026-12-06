# Day 65 — OpenTelemetry & Distributed Tracing

## Assignment: Vendor-Neutral Telemetry, OTel Collector & Trace Analysis

---

# 1. Introduction

Day 65 focuses on Distributed Tracing and OpenTelemetry (OTel).

In modern applications, a single user request may travel through multiple microservices before a response is returned.

For example, when a customer places an order in an e-commerce application, the request might pass through:

- API Gateway
- Checkout Service
- Payment Service
- Inventory Service
- Database Service

If the request becomes slow or fails, identifying the exact service responsible can be difficult.

Traditional monitoring tools provide useful information, but metrics and logs alone may not show the complete journey of a request across multiple services.

This is where Distributed Tracing becomes important.

OpenTelemetry provides a vendor-neutral standard for generating, collecting, processing, and exporting telemetry.

In this assignment, we will:

- Understand distributed tracing.
- Learn the concepts of Trace, Span, trace_id, span_id, and parent-child relationships.
- Understand context propagation using the W3C traceparent header.
- Learn OpenTelemetry architecture.
- Understand the OpenTelemetry Collector pipeline.
- Learn the difference between auto-instrumentation and manual instrumentation.
- Compare head-based and tail-based sampling.
- Deploy an OpenTelemetry Collector and Jaeger using Docker Compose.
- Generate synthetic traces using telemetrygen.
- Inspect trace waterfalls in the Jaeger UI.
- Generate error traces using payment-service.
- Understand how traces can be correlated with structured logs from Day 63.

The entire practical lab runs locally using Docker containers.

No AWS resources or cloud charges are required.

---

# 2. Why Is Distributed Tracing Important?

## 2.1 Understanding Microservices

A microservices architecture divides an application into smaller, independent services.

Each service performs a specific responsibility.

For example, an e-commerce application may contain:

| Service | Responsibility |
|---|---|
| API Gateway | Receives incoming requests |
| Checkout Service | Handles order checkout |
| Payment Service | Processes payments |
| Inventory Service | Checks product availability |
| Notification Service | Sends order notifications |
| Database Service | Stores application data |

These services communicate with each other through network requests.

One user request may therefore involve many different operations.

## 2.2 The Problem Without Distributed Tracing

Imagine a customer places an order.

The request takes eight seconds to complete, whereas the expected duration is one second.

Metrics might show:

- High request latency.
- Increased error rate.
- Increased resource usage.

Logs might show:

- Payment service processing started.
- Inventory service returned a response.
- Database query completed.

However, without a way to connect these events, it can be difficult to determine:

- Which service took the most time?
- Which operation caused the delay?
- Which service called another service?
- Where did the failure originate?
- How long did each operation take?

Distributed tracing solves this problem by tracking the complete request journey.

## 2.3 What Distributed Tracing Provides

Distributed tracing records the operations performed during a request.

It shows:

- The sequence of service calls.
- The time taken by each operation.
- Parent-child relationships between operations.
- Errors and failed operations.
- The complete duration of a request.

For example:

```text
Customer Request
      |
      v
API Gateway
      |
      v
Checkout Service
      |
      +----------+
      |          |
      v          v
Payment      Inventory
Service      Service
      |          |
      +----------+
           |
           v
       Response
```

If the payment service takes six seconds, the trace helps identify it as the source of latency.

**Main purpose:** Distributed tracing helps engineers understand where time is spent and where failures occur across distributed systems.

---

# 3. Core Distributed Tracing Concepts

## 3.1 Trace

A Trace represents the complete end-to-end journey of a single request through an application.

For example, when a customer places an order, the trace may contain operations from:

- API Gateway
- Checkout Service
- Payment Service
- Inventory Service
- Database

All these operations can belong to the same trace.

A trace has a unique identifier called `trace_id`.

Example:

```text
Trace ID: abc123

Checkout Service
       |
       +------ Payment Service
       |
       +------ Inventory Service
       |
       +------ Database Operation
```

All spans belonging to this trace share the same trace ID.

## 3.2 Span

A Span represents one individual operation within a trace.

Examples:

- Receiving an HTTP request.
- Calling a payment API.
- Executing a database query.
- Checking product availability.
- Sending a notification.

A trace contains one or more spans.

Each span records information such as:

- Span name.
- Start time.
- End time.
- Duration.
- Trace ID.
- Span ID.
- Parent span ID.
- Attributes.
- Status.

Example:

```text
Trace: Checkout Request

Root Span:
  Checkout Service

Child Span:
  Payment Service

Child Span:
  Inventory Service

Child Span:
  Database Operation
```

The root span represents the beginning of the trace, while child spans represent operations performed as part of the request.

## 3.3 trace_id

A `trace_id` uniquely identifies an entire trace.

All spans that belong to the same trace share this identifier.

Example:

```text
trace_id = abc123
```

If Checkout, Payment, and Inventory belong to the same request, all their spans use the same trace ID.

This makes it possible to find and inspect the complete request journey.

## 3.4 span_id

A `span_id` uniquely identifies an individual span within a trace.

Each span has its own span ID.

Example:

```text
Checkout Span:
  trace_id = abc123
  span_id  = 001

Payment Span:
  trace_id = abc123
  span_id  = 002

Inventory Span:
  trace_id = abc123
  span_id  = 003
```

The trace ID is shared, but each span ID is different.

## 3.5 parent_span_id

The `parent_span_id` identifies the parent operation that caused or initiated the current span.

It establishes relationships between spans.

Example:

```text
Trace ID: abc123

Checkout Span
  span_id: 001
  parent_span_id: None

  Payment Span
    span_id: 002
    parent_span_id: 001

  Inventory Span
    span_id: 003
    parent_span_id: 001
```

Here:

- Checkout is the root span.
- Payment is a child of Checkout.
- Inventory is a child of Checkout.

This relationship helps reconstruct the request execution hierarchy.

## 3.6 Difference Between Trace and Span

| Trace | Span |
|---|---|
| Represents the complete request journey | Represents one operation |
| Contains multiple spans in a distributed request | Belongs to a trace |
| Has a unique trace ID | Has a unique span ID |
| Shows the end-to-end request flow | Shows the timing and details of an individual operation |

**Easy way to remember:**

A Trace is the complete journey.

A Span is one step in that journey.

---

# 4. Context Propagation and W3C traceparent

## 4.1 What Is Context Propagation?

Context propagation means passing trace information from one service to another.

When one microservice calls another, the receiving service needs to know that the incoming request belongs to an existing trace.

Otherwise, each service might create an unrelated trace.

Context propagation connects the spans together.

## 4.2 W3C traceparent Header

The W3C Trace Context standard defines the `traceparent` HTTP header.

It carries the trace context between services.

A simplified example:

```text
traceparent: 00-<trace-id>-<parent-span-id>-01
```

The header contains four parts:

| Part | Meaning |
|---|---|
| Version | Trace Context format version |
| Trace ID | Identifier of the complete trace |
| Parent ID | Span ID of the calling operation |
| Trace Flags | Information such as sampling decisions |

Example:

```text
traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01
```

When a service receives this header, its tracing instrumentation can extract the trace context and create a child span.

## 4.3 How Context Propagation Works

Suppose Checkout Service calls Payment Service.

1. Checkout Service creates a span.
2. It generates or continues a trace context.
3. The trace context is added to the outgoing HTTP request using `traceparent`.
4. Payment Service receives the HTTP request.
5. Payment Service extracts the trace context.
6. Payment Service creates a child span.
7. Both spans belong to the same trace.

Example:

```text
Checkout Service
      |
      | HTTP Request
      |
      | traceparent header
      v
Payment Service
```

This allows engineers to inspect the complete distributed request instead of separate traces from individual services.

---

# 5. OpenTelemetry (OTel)

## 5.1 What Is OpenTelemetry?

OpenTelemetry is an open-source, vendor-neutral observability framework.

It provides a standard way to generate, collect, process, and export telemetry.

It supports three major types of telemetry:

1. Traces
2. Metrics
3. Logs

## 5.2 The Three Pillars of Observability

### Traces

Show the complete journey of a request across services.

Useful for identifying:

- Latency.
- Slow operations.
- Failed service calls.
- Service dependencies.

### Metrics

Represent numerical measurements collected over time.

Examples:

- CPU utilization.
- Memory usage.
- Request count.
- Error rate.
- Request latency.

Metrics help identify trends and system health.

### Logs

Record individual events generated by applications and infrastructure.

Examples:

- Application errors.
- Authentication failures.
- Payment processing failures.
- Database connection errors.

Logs provide detailed information about events.

## 5.3 Why Is OpenTelemetry Vendor-Neutral?

Before standardized telemetry frameworks, organizations often used vendor-specific agents and instrumentation.

This could create vendor lock-in.

If an organization wanted to change its observability backend, it might need to modify application instrumentation.

OpenTelemetry reduces this problem by providing a common standard.

Applications can generate telemetry using OpenTelemetry and export it through the OpenTelemetry Collector.

The Collector can then send telemetry to different backends.

For example:

```text
Application
     |
     v
OpenTelemetry
     |
     v
OTel Collector
     |
     +------ Jaeger
     |
     +------ Grafana Tempo
     |
     +------ Datadog
```

The application instrumentation does not need to be rewritten simply because the backend changes, provided the destination supports the telemetry format and required features.

## 5.4 OTLP — OpenTelemetry Protocol

OTLP stands for OpenTelemetry Protocol.

It is the protocol used to transfer telemetry between applications, Collectors, and observability backends.

The assignment uses two OTLP ports:

| Port | Protocol | Purpose |
|---|---|---|
| 4317 | gRPC | OTLP over gRPC |
| 4318 | HTTP | OTLP over HTTP |

The practical lab exposes both ports on the OpenTelemetry Collector.

The telemetry generator will use port 4317.

---

# 6. OpenTelemetry Collector Architecture

## 6.1 What Is the OTel Collector?

The OpenTelemetry Collector is a service that receives, processes, and exports telemetry.

It acts as an intermediary between applications and observability backends.

Instead of connecting every application directly to a vendor-specific backend, applications can send telemetry to the Collector.

The Collector then handles the telemetry pipeline.

## 6.2 Three Stages of the Collector Pipeline

The pipeline has three main stages:

1. Receivers
2. Processors
3. Exporters

### A. Receivers

Receivers accept incoming telemetry.

Examples include:

- OTLP receiver.
- Prometheus receiver.
- Jaeger receiver.

The assignment uses the OTLP receiver.

```yaml
receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317
      http:
        endpoint: 0.0.0.0:4318
```

It accepts incoming telemetry over gRPC and HTTP.

### B. Processors

Processors modify or prepare telemetry before exporting it.

Examples:

- Batch processor.
- Memory limiter.
- Filter processor.
- Attributes processor.
- Resource processor.

The assignment uses the Batch processor.

```yaml
processors:
  batch:
    timeout: 2s
```

The Batch processor groups telemetry before exporting it.

Benefits include:

- Improved export efficiency.
- Reduced number of individual export requests.
- Better handling of telemetry traffic.

### C. Exporters

Exporters send processed telemetry to an observability backend or another destination.

Examples:

- OTLP exporter.
- Debug exporter.
- Prometheus exporter.
- Jaeger-related OTLP destination.

The assignment uses two exporters:

1. OTLP exporter to Jaeger.
2. Debug exporter to Collector logs.

Jaeger exporter configuration:

```yaml
otlp/jaeger:
  endpoint: jaeger:4317
  tls:
    insecure: true
```

Debug exporter configuration:

```yaml
debug:
  verbosity: normal
```

The OTLP exporter sends traces to Jaeger, while the Debug exporter prints received telemetry information in the Collector logs.

## 6.3 Complete Collector Pipeline

```text
          Incoming Telemetry
                  |
                  v
             Receivers
                OTLP
                  |
                  v
             Processors
                Batch
                  |
                  v
              Exporters
               /     \
              /       \
             v         v
          Jaeger     Debug
            |          |
            v          v
        Trace UI    Collector Logs
```

## 6.4 Why Is the Collector Important?

The Collector decouples application instrumentation from backend vendors.

For example:

Today:

```text
Application → OTel Collector → Jaeger
```

Later:

```text
Application → OTel Collector → Grafana Tempo
```

The application can continue exporting standard OTLP telemetry while the Collector's exporter configuration changes.

This makes the observability architecture more flexible.

---

# 7. Auto-Instrumentation vs Manual Instrumentation

## 7.1 Auto-Instrumentation

Auto-instrumentation automatically generates telemetry for supported frameworks and libraries.

It can capture operations such as:

- Incoming HTTP requests.
- Outgoing HTTP requests.
- Database calls.
- Framework-level operations.

Developers may not need to manually create every span.

Advantages:

- Faster setup.
- Less application code modification.
- Useful for standard frameworks.
- Consistent instrumentation.

Limitations:

- Custom business operations may not be captured automatically.
- Supported frameworks and libraries vary.
- Additional configuration may be required.

## 7.2 Manual Instrumentation

Manual instrumentation means developers explicitly create spans in application code.

For example, a developer may create a custom span around payment processing.

Conceptual example:

```text
Start Span: Process Payment

    Validate Payment
    Call Payment Gateway
    Save Transaction

End Span: Process Payment
```

Advantages:

- More control over tracing.
- Can capture custom business operations.
- Useful for application-specific workflows.

Disadvantages:

- Requires code changes.
- Requires developer understanding of tracing APIs.
- Can be more time-consuming.

## 7.3 Comparison

| Auto-Instrumentation | Manual Instrumentation |
|---|---|
| Automatically captures supported operations | Developers explicitly create spans |
| Requires less code modification | Requires application code changes |
| Good for common frameworks | Good for custom business logic |
| Less control over individual custom operations | More control over span creation and attributes |

Both approaches can be used together.

---

# 8. Trace Sampling Strategies

Sampling determines which traces should be retained.

In high-traffic systems, recording every trace may require significant storage, processing, and network resources.

Sampling helps control telemetry volume.

The assignment focuses on two sampling strategies:

1. Head-based sampling.
2. Tail-based sampling.

## 8.1 Head-Based Sampling

Head-based sampling decides whether to retain a trace at the beginning, when the first span is created.

Example:

A 10% sampling rate means approximately 10% of eligible traces are selected.

```text
Incoming Traces: 1000

       |
       v

Head-Based Sampling
       |
       v

Keep 10%
       |
       v

100 Traces Retained
```

### Advantages

- Low memory overhead.
- Sampling decisions happen early.
- Reduces telemetry volume before the complete trace is recorded.

### Disadvantages

The decision is made before the complete request outcome is known.

Therefore, rare errors or slow requests may be dropped.

For example, an error trace may not be retained if the initial sampling decision was to drop it.

## 8.2 Tail-Based Sampling

Tail-based sampling waits until the complete trace reaches the Collector before deciding whether to retain it.

The Collector can examine the trace's outcome and duration.

Example:

```text
Incoming Traces
       |
       v
OTel Collector
       |
       v
Wait for Complete Trace
       |
       v
Evaluate Trace
       |
       +----------+
       |          |
       v          v
     Error      Normal
       |          |
       v          v
     Keep       Drop
```

The assignment describes a policy that:

- Keeps 100% of error traces.
- Keeps high-latency traces.
- Drops normal traffic when appropriate.

### Advantages

- Can retain important error traces.
- Can retain slow traces.
- Makes sampling decisions based on the complete trace.

### Disadvantages

- Requires more memory.
- Requires the Collector to retain traces while making decisions.
- Needs careful configuration and resource management.

## 8.3 Head-Based vs Tail-Based Sampling

| Head-Based Sampling | Tail-Based Sampling |
|---|---|
| Decides at the beginning | Decides after the complete trace is available |
| Low memory overhead | Higher memory requirements |
| Cannot know the final outcome at decision time | Can inspect the complete trace |
| May drop rare errors or slow requests | Can prioritize error and high-latency traces |
| Useful for reducing volume early | Useful when important traces must be retained selectively |

## 8.4 When Should Each Be Used?

Use head-based sampling when:

- The system generates very high trace volumes.
- Low resource overhead is important.
- A representative sample is sufficient.
- The sampling decision can be made without knowing the final outcome.

Use tail-based sampling when:

- Error traces must be retained.
- Slow requests are important to investigate.
- Trace outcomes should influence sampling.
- The Collector has sufficient memory and capacity.

**Important:** The Day 65 practical configuration does not implement a head-based or tail-based sampling processor. Sampling is a conceptual topic in this assignment.

---

# 9. Jaeger and Trace Visualization

## 9.1 What Is Jaeger?

Jaeger is a distributed tracing platform.

It allows engineers to:

- Collect and store traces.
- Search traces by service.
- Inspect individual spans.
- View parent-child relationships.
- Analyze request durations.
- Investigate errors.
- Identify slow operations.

The assignment uses Jaeger All-in-One version 1.60.

## 9.2 What Is a Trace Waterfall?

A Trace Waterfall is a visual representation of spans within a trace.

It shows:

- Span names.
- Parent-child relationships.
- Start times.
- Durations.
- Execution order.
- Attributes and tags.

Example:

```text
Checkout Request
|
|-----------------------------|
    Checkout Service
    |
    |---------|
        Payment Service
    |
    |-----|
        Inventory Service
    |
    |-------------|
        Database Query
```

Each horizontal span represents an operation.

The length of the span represents its duration relative to the trace timeline.

This helps engineers quickly identify the slowest operation.

---

# 10. Practical Lab — Local OpenTelemetry Collector and Jaeger

## 10.1 Prerequisites

Required tools:

- Docker.
- Docker Compose.
- A terminal.
- A web browser.

The assignment uses these Docker images:

| Component | Docker Image |
|---|---|
| Jaeger | `jaegertracing/all-in-one:1.60` |
| OpenTelemetry Collector | `otel/opentelemetry-collector-contrib:0.109.0` |
| Telemetry Generator | `ghcr.io/open-telemetry/opentelemetry-collector-contrib/telemetrygen:v0.109.0` |

No AWS account or cloud resources are needed.

---

# 11. Create the Project Directory

Open your terminal.

Run:

```bash
mkdir -p day65-opentelemetry-tracing
cd day65-opentelemetry-tracing
```

Create the two required files:

```bash
touch otel-collector-config.yaml
touch docker-compose.yml
```

The folder structure should be:

```text
day65-opentelemetry-tracing/
│
├── otel-collector-config.yaml
│
└── docker-compose.yml
```

The assignment requires these two configuration files.

---

# 12. Configure otel-collector-config.yaml

Open the file:

```bash
nano otel-collector-config.yaml
```

Add the following configuration:

```yaml
receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317
      http:
        endpoint: 0.0.0.0:4318

processors:
  batch:
    timeout: 2s

exporters:
  otlp/jaeger:
    endpoint: jaeger:4317
    tls:
      insecure: true

  debug:
    verbosity: normal

service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [batch]
      exporters: [otlp/jaeger, debug]
```

Save the file.

Nano shortcuts:

- `Ctrl + O` to save.
- Press Enter to confirm.
- `Ctrl + X` to exit.

## 12.1 Explain the Configuration

### Receivers

```yaml
receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317
      http:
        endpoint: 0.0.0.0:4318
```

The OTLP receiver accepts incoming telemetry.

It supports:

- gRPC on port 4317.
- HTTP on port 4318.

The `0.0.0.0` address allows the Collector to listen on all available container network interfaces.

### Processors

```yaml
processors:
  batch:
    timeout: 2s
```

The Batch processor groups telemetry before exporting it.

The timeout is two seconds.

This helps improve export efficiency.

### Exporters

```yaml
otlp/jaeger:
  endpoint: jaeger:4317
  tls:
    insecure: true
```

Sends traces to Jaeger through OTLP gRPC.

The hostname `jaeger` is the Docker Compose service name.

```yaml
debug:
  verbosity: normal
```

Prints telemetry information in the Collector logs.

This allows us to verify that the Collector receives spans.

### Service Pipeline

```yaml
service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [batch]
      exporters: [otlp/jaeger, debug]
```

Defines the traces pipeline.

The flow is:

1. Receive traces through OTLP.
2. Process traces using Batch.
3. Export traces to Jaeger.
4. Print debug information in Collector logs.

---

# 13. Configure docker-compose.yml

Open:

```bash
nano docker-compose.yml
```

Paste:

```yaml
services:
  jaeger:
    image: jaegertracing/all-in-one:1.60
    container_name: day65-jaeger
    ports:
      - "16686:16686"
    environment:
      - COLLECTOR_OTLP_ENABLED=true

  otel-collector:
    image: otel/opentelemetry-collector-contrib:0.109.0
    container_name: day65-otel-collector
    command: ["--config=/etc/otelcol-contrib/config.yaml"]
    volumes:
      - ./otel-collector-config.yaml:/etc/otelcol-contrib/config.yaml:ro
    ports:
      - "4317:4317"
      - "4318:4318"
    depends_on:
      - jaeger
```

Save the file.

## 13.1 Explain the Configuration

### Jaeger Service

```yaml
jaeger:
  image: jaegertracing/all-in-one:1.60
```

Runs Jaeger All-in-One version 1.60.

All-in-One combines the Jaeger components needed for this local lab.

### Jaeger Container Name

```yaml
container_name: day65-jaeger
```

Assigns a fixed container name.

### Jaeger Port

```yaml
ports:
  - "16686:16686"
```

Exposes the Jaeger Web UI on port 16686.

### Enable OTLP

```yaml
environment:
  - COLLECTOR_OTLP_ENABLED=true
```

Enables OTLP ingestion in Jaeger.

### OpenTelemetry Collector Service

```yaml
otel-collector:
  image: otel/opentelemetry-collector-contrib:0.109.0
```

Runs the OpenTelemetry Collector Contrib distribution.

### Container Name

```yaml
container_name: day65-otel-collector
```

Assigns a fixed name to the Collector container.

### Collector Command

```yaml
command: ["--config=/etc/otelcol-contrib/config.yaml"]
```

Tells the Collector which configuration file to load.

### Volume Mount

```yaml
volumes:
  - ./otel-collector-config.yaml:/etc/otelcol-contrib/config.yaml:ro
```

Mounts the local configuration file inside the container.

The `:ro` suffix makes the mounted file read-only.

### OTLP Ports

```yaml
ports:
  - "4317:4317"
  - "4318:4318"
```

Exposes the Collector's OTLP endpoints:

- 4317 for gRPC.
- 4318 for HTTP.

### depends_on

```yaml
depends_on:
  - jaeger
```

Starts Jaeger before the Collector.

This establishes a startup dependency, but does not guarantee Jaeger is fully ready to receive telemetry. If the Collector logs an initial connection error, check Jaeger health and retry after it becomes ready.

---

# 14. Validate the Configuration

Before starting the containers, check your files:

```bash
ls -l
```

You should see:

```text
otel-collector-config.yaml
docker-compose.yml
```

Validate Docker Compose:

```bash
docker compose config
```

If there are no configuration errors, proceed.

If you receive YAML errors, check:

- Indentation.
- Missing colons.
- Incorrect spaces.
- Incorrect list formatting.
- File names and paths.

YAML uses indentation to represent hierarchy. Use spaces rather than tabs.

---

# 15. Start the Jaeger and Collector Stack

Run:

```bash
docker compose up -d
```

This starts the two services in detached mode.

Check container status:

```bash
docker compose ps
```

Expected containers:

```text
day65-jaeger
day65-otel-collector
```

Both should be running.

Check logs:

```bash
docker compose logs --tail=50
```

Check the Collector separately:

```bash
docker compose logs otel-collector
```

Check Jaeger separately:

```bash
docker compose logs jaeger
```

If the Collector exits, inspect its logs for configuration or connection errors.

---

# 16. Generate Synthetic Traces Using telemetrygen

## 16.1 What Is telemetrygen?

telemetrygen is a utility used to generate synthetic OpenTelemetry telemetry.

It allows engineers to test telemetry pipelines without building a complete application.

In this assignment, it generates sample traces and sends them directly to the OpenTelemetry Collector.

We will generate traces for:

```text
checkout-service
```

## 16.2 Generate Checkout Service Traces

Run the following command from your terminal:

```bash
docker run --rm --network host \
  ghcr.io/open-telemetry/opentelemetry-collector-contrib/telemetrygen:v0.109.0 \
  traces --otlp-endpoint=localhost:4317 --otlp-insecure \
  --service=checkout-service --traces=5 --child-spans=3
```

This is the command specified in the assignment PDF.

### Explanation of Each Option

| Option | Explanation |
|---|---|
| `docker run` | Starts a temporary Docker container |
| `--rm` | Removes the container after it exits |
| `--network host` | Uses host networking |
| `telemetrygen` | Runs the telemetry generator |
| `traces` | Generates trace telemetry |
| `--otlp-endpoint=localhost:4317` | Sends telemetry to the Collector |
| `--otlp-insecure` | Uses an insecure local OTLP connection |
| `--service=checkout-service` | Sets the service name |
| `--traces=5` | Generates five traces |
| `--child-spans=3` | Generates three child spans per trace |

### Expected Result

The generator should complete successfully and send five traces to the Collector.

Each generated trace should contain:

- One root span.
- Three child spans.

This means each trace contains four spans in total.

Across five traces, the expected total is approximately 20 spans.

### Important Networking Note

The PDF uses `--network host`.

This works naturally with Linux Docker host networking.

If you use Docker Desktop on Windows or macOS, host networking behavior may differ depending on your Docker Desktop configuration.

If the generator cannot connect to `localhost:4317`, do not change the Collector configuration immediately.

First verify that the Collector is running and that port 4317 is exposed.

For Docker Desktop, a common alternative is to use:

```bash
docker run --rm \
  ghcr.io/open-telemetry/opentelemetry-collector-contrib/telemetrygen:v0.109.0 \
  traces --otlp-endpoint=host.docker.internal:4317 --otlp-insecure \
  --service=checkout-service --traces=5 --child-spans=3
```

This uses Docker Desktop's host gateway address.

Use the original PDF command first. Use the alternative only if the original networking approach fails in your environment.

---

# 17. Verify Traces in OpenTelemetry Collector Logs

After generating traces, run:

```bash
docker compose logs otel-collector
```

The Debug exporter should print information about received telemetry.

Look for:

- Resource information.
- Service name.
- Trace ID.
- Span ID.
- Span name.
- Span attributes.
- Span status.

The output should contain information associated with:

```text
checkout-service
```

This confirms that the Collector received the synthetic spans.

## Why Are Debug Logs Important?

The Debug exporter provides visibility into telemetry entering the Collector.

It helps verify:

1. The generator successfully sent telemetry.
2. The Collector received the telemetry.
3. The trace pipeline processed the data.
4. The Collector attempted to export the traces.

If the debug exporter displays spans but Jaeger does not show them, investigate the Jaeger exporter connection and Jaeger ingestion logs.

---

# 18. Inspect Checkout Traces in Jaeger UI

Open your browser.

Visit:

```text
http://localhost:16686
```

This is the Jaeger UI.

## Step 1: Select the Service

Find the Service dropdown.

Select:

```text
checkout-service
```

## Step 2: Find Traces

Click:

```text
Find Traces
```

Jaeger should display the available traces for checkout-service.

## Step 3: Open a Trace

Click any trace from the results list.

Jaeger will open the trace details.

## Step 4: Inspect the Trace Waterfall

Identify the following:

### Root Span

The root span represents the beginning of the trace.

For this assignment, it is the main generated operation.

### Child Spans

The trace should contain three child spans.

They represent individual operations under the root span.

### Total Duration

The total trace duration represents the time covered by the complete trace.

### Trace ID

Find the unique trace ID.

All spans belonging to that trace share it.

### Span Attributes or Tags

Inspect the attributes associated with the spans.

Attributes provide additional information about an operation.

Examples can include:

- Service name.
- Operation details.
- HTTP information.
- Span status.
- Other contextual metadata.

The exact attributes depend on the telemetry generator and instrumentation.

## Expected Trace Structure

```text
checkout-service
|
|--- Root Span
     |
     |--- Child Span 1
     |
     |--- Child Span 2
     |
     |--- Child Span 3
```

The Jaeger waterfall helps you understand the relationship between these spans and their durations.

---

# 19. Generate Error Traces for payment-service

The assignment requires a second telemetrygen run using:

```text
payment-service
```

and an Error status.

Run the command specified in the PDF:

```bash
docker run --rm --network host \
  ghcr.io/open-telemetry/opentelemetry-collector-contrib/telemetrygen:v0.109.0 \
  traces --otlp-endpoint=localhost:4317 --otlp-insecure \
  --service=payment-service --status-code=Error
```

### Explanation

| Option | Meaning |
|---|---|
| `--service=payment-service` | Sets the service name |
| `--status-code=Error` | Marks generated spans with an error status |
| `--otlp-endpoint=localhost:4317` | Sends telemetry to the Collector |
| `--otlp-insecure` | Uses an insecure local OTLP connection |

The command uses the telemetry generator's default trace count because the PDF does not specify a `--traces` value for this second run.

## Inspect Payment Service Errors in Jaeger

1. Open `http://localhost:16686`.
2. Select `payment-service` in the Service dropdown.
3. Click Find Traces.
4. Open a trace.
5. Inspect its spans and status.
6. Filter or search for traces containing errors using the Jaeger UI.

The error status helps distinguish failed operations from successful ones.

This demonstrates how distributed tracing can help investigate application failures.

---

# 20. Collector Pipeline and Sampling Reference

The assignment includes a comparison of the Collector and sampling strategies.

## 20.1 OpenTelemetry Collector

The Collector receives OTLP telemetry, processes it, and exports it to an observability backend.

Production benefit:

It decouples application instrumentation from vendors.

For example, the organization can switch from Jaeger to Grafana Tempo or Datadog by changing the Collector's exporter configuration, rather than rewriting application instrumentation.

## 20.2 Head-Based Sampling

Head-based sampling decides whether to keep or drop a trace at the first span.

Example:

```text
Sampling Rate: 10%
```

Only approximately 10% of eligible traces are retained.

Production benefit:

- Low memory overhead.
- Reduces telemetry volume early.

Limitation:

Rare errors or slow requests may be dropped because the decision happens before the complete trace is known.

## 20.3 Tail-Based Sampling

Tail-based sampling waits for the complete trace to reach the Collector.

It then evaluates the trace before deciding whether to retain it.

Production benefit:

- Can retain 100% of error traces according to policy.
- Can retain high-latency traces.
- Can drop normal traffic.

Limitation:

Requires more memory and processing because the Collector must hold trace data while making the decision.

## 20.4 Important Practical Distinction

The Day 65 Collector configuration uses:

- OTLP receiver.
- Batch processor.
- Jaeger OTLP exporter.
- Debug exporter.

It does not implement a sampling processor.

Head-based and tail-based sampling are concepts covered by the assignment's reference section, not additional configuration tasks in this lab.

---

# 21. Correlating Traces with Logs — Day 63 Connection

The assignment includes an important correlation tip.

It recommends injecting `trace_id` into structured JSON logs.

This connects Day 65 distributed tracing with Day 63 centralized logging.

## 21.1 What Is Correlation?

Correlation means connecting related telemetry data using shared identifiers or context.

For example, a slow trace in Jaeger can be connected to the exact log entries generated during that request.

## 21.2 Example Structured JSON Log

```json
{
  "timestamp": "2026-12-06T10:00:00Z",
  "level": "ERROR",
  "service": "payment-service",
  "message": "Payment processing failed",
  "trace_id": "abc123"
}
```

The important field is:

```json
"trace_id": "abc123"
```

This identifier connects the log event to the trace.

## 21.3 How Engineers Use It

Imagine a customer reports that payment processing failed.

The engineer:

1. Finds the failed trace in Jaeger.
2. Copies its trace ID.
3. Searches the same trace ID in Loki.
4. Finds the corresponding application logs.
5. Investigates the exact error message.
6. Identifies the cause of the failure.

This makes troubleshooting faster.

## 21.4 The Three Pillars Together

| Telemetry | Main Question |
|---|---|
| Metrics | What is happening? |
| Logs | What happened? |
| Traces | Where did it happen? |

Together, metrics, logs, and traces provide a more complete view of application behavior.

---

# 22. Written Assignment Questions and Answers

## Question 1: Explain the difference between a Trace and a Span, and how traceparent connects microservices.

**Answer:**

A Trace represents the complete end-to-end journey of a request through a distributed application.

A Span represents one individual operation within that trace.

For example, an order request may involve Checkout, Payment, and Inventory services. All these operations can belong to one trace, with each operation represented by a separate span.

The `trace_id` identifies the complete trace, while each span has its own `span_id`.

The W3C `traceparent` HTTP header carries trace context between microservices.

When one service calls another, it passes the trace ID and parent span information through this header.

The receiving service extracts the context and creates a child span.

This allows engineers to connect operations from different services into one distributed trace.

## Question 2: Compare head-based sampling and tail-based sampling.

**Answer:**

Head-based sampling makes the sampling decision when the first span is created.

For example, a 10% sampling rate retains approximately 10% of eligible traces.

It has low memory overhead because the decision is made early.

However, it may drop rare errors or slow requests because their final outcomes are not yet known.

Tail-based sampling waits until the complete trace reaches the Collector before deciding whether to keep it.

It can retain all error traces and high-latency traces according to configured policies while dropping normal traffic.

Its advantage is that sampling decisions can be based on the complete trace.

Its disadvantage is that it requires more memory and processing because the Collector must temporarily retain trace data.

---

# 23. Interview Questions and Answers

## Question 1: What problem does distributed tracing solve that metrics and logs alone cannot?

**Answer:**

Distributed tracing shows the complete journey of a request across multiple services.

Metrics can indicate high latency or increased errors, while logs can provide individual event details.

However, in a distributed microservices environment, these sources alone may not clearly show the sequence of operations or the time spent in each service.

Distributed tracing connects operations using trace IDs and parent-child span relationships.

It helps engineers identify which service or operation caused latency or failure.

For example, if a checkout request takes eight seconds, the trace waterfall can show whether Checkout, Payment, Inventory, or a database operation consumed most of the time.

## Question 2: Explain the relationship between a Trace, a Span, trace_id, and parent_span_id.

**Answer:**

A Trace represents the complete request journey through an application.

A Span represents one operation within the trace.

The `trace_id` uniquely identifies the complete trace and is shared by all its spans.

The `parent_span_id` identifies the parent operation that initiated the current span.

For example:

```text
Trace ID: abc123

Checkout Span
  Span ID: 001
  Parent: None

Payment Span
  Span ID: 002
  Parent: 001

Inventory Span
  Span ID: 003
  Parent: 001
```

This relationship creates a hierarchy of operations and allows engineers to reconstruct the request flow.

## Question 3: What is OpenTelemetry, and why do organizations adopt it instead of vendor-specific agents?

**Answer:**

OpenTelemetry is an open-source, vendor-neutral observability framework for generating, collecting, processing, and exporting traces, metrics, and logs.

Organizations adopt OpenTelemetry because it provides a common standard for telemetry.

Applications can generate telemetry using OpenTelemetry and send it to the OpenTelemetry Collector.

The Collector can then export that telemetry to different observability backends, such as Jaeger, Grafana Tempo, or Datadog.

This reduces vendor lock-in and makes it easier to change observability backends without rewriting application instrumentation.

## Question 4: Describe the three stages of an OpenTelemetry Collector pipeline: Receivers, Processors, and Exporters.

**Answer:**

The OpenTelemetry Collector pipeline has three stages.

**Receivers:**

Receivers accept incoming telemetry from applications or other sources.

Examples include the OTLP receiver and Prometheus receiver.

**Processors:**

Processors modify or prepare telemetry before exporting it.

Examples include Batch, Memory Limiter, Filter, and Attributes processors.

**Exporters:**

Exporters send processed telemetry to observability backends or other destinations.

Examples include OTLP and Debug exporters.

The overall pipeline is:

```text
Receivers → Processors → Exporters
```

In this assignment:

- Receiver: OTLP.
- Processor: Batch.
- Exporters: Jaeger OTLP and Debug.

## Question 5: How does context propagation work across HTTP calls between microservices?

**Answer:**

Context propagation passes trace information between services.

When a service sends an HTTP request to another service, it includes trace context in the W3C `traceparent` header.

The header contains the trace ID, parent span ID, version, and trace flags.

The receiving service extracts the trace context and creates a child span.

This allows operations performed by different microservices to remain connected to the same trace.

Without context propagation, services may create unrelated traces, making it difficult to reconstruct the complete request journey.

## Question 6: Compare head-based sampling and tail-based sampling—when would you use each?

**Answer:**

Head-based sampling decides whether to keep or drop a trace at the beginning of the request.

It has low memory overhead and reduces telemetry volume early.

It is useful when:

- The application produces a large amount of telemetry.
- A representative sample is sufficient.
- Low resource overhead is important.

Its limitation is that it may drop errors or slow traces before their final outcome is known.

Tail-based sampling waits for the complete trace before deciding whether to retain it.

It is useful when:

- Error traces must be retained.
- High-latency traces are important.
- Sampling decisions should depend on the final request outcome.

It requires more memory and processing because the Collector must temporarily hold trace data.

## Question 7: How do you correlate Metrics, Logs, and Traces together during a high-latency production incident?

**Answer:**

Metrics, logs, and traces provide complementary information.

**Metrics:**

First, inspect metrics to identify the problem.

For example:

- Increased request latency.
- High HTTP 5xx error rate.
- Increased request volume.

Metrics help identify when the problem started and which services are affected.

**Traces:**

Next, inspect distributed traces in Jaeger or another tracing backend.

Find slow traces and examine their span waterfalls.

This helps identify which service or operation is causing the delay.

**Logs:**

Then use the trace ID to find related structured JSON logs in Loki.

The logs provide detailed error messages and application events associated with the request.

Example:

```json
{
  "level": "ERROR",
  "service": "payment-service",
  "message": "Payment processing failed",
  "trace_id": "abc123"
}
```

The same trace ID connects the log entry with the trace.

By combining all three:

- Metrics show what is happening.
- Traces show where the problem occurs.
- Logs explain what happened inside the affected operation.

This gives engineers a complete picture of the incident.

---

# 24. Troubleshooting Common Problems

## Problem 1: OpenTelemetry Collector Container Exits

Check:

```bash
docker compose logs otel-collector
```

Possible causes:

- YAML indentation errors.
- Incorrect configuration path.
- Invalid receiver configuration.
- Unsupported component configuration.

Recheck `otel-collector-config.yaml`.

## Problem 2: Jaeger Is Not Accessible

Open:

```text
http://localhost:16686
```

If it does not load, check:

```bash
docker compose ps
docker compose logs jaeger
```

Make sure the Jaeger container is running and port 16686 is available.

## Problem 3: telemetrygen Cannot Connect to the Collector

Check:

```bash
docker compose ps
```

Check whether port 4317 is exposed.

```bash
docker compose logs otel-collector
```

If you are using Docker Desktop, check whether the `--network host` command is compatible with your environment.

Try the `host.docker.internal` alternative described in the telemetrygen section if necessary.

## Problem 4: Collector Receives No Spans

Check:

- The telemetry generator completed successfully.
- The OTLP endpoint is correct.
- The Collector is running.
- Port 4317 is exposed.
- The Collector logs show no receiver errors.

Run:

```bash
docker compose logs otel-collector
```

## Problem 5: Jaeger Shows No Traces

Check the Collector logs first.

If the Debug exporter prints spans but Jaeger does not display them:

- Check Jaeger container logs.
- Confirm OTLP ingestion is enabled.
- Confirm the Collector exporter endpoint is `jaeger:4317`.
- Confirm both services are in the same Compose network.
- Allow time for traces to be exported and become searchable.

## Problem 6: payment-service Is Not Visible

After running the second telemetrygen command:

1. Refresh the Jaeger UI.
2. Check the Service dropdown.
3. Select `payment-service`.
4. Click Find Traces.
5. Check Collector logs if the service is still missing.

---

# 25. Cleanup, Cost, and Safety

After completing the practical lab, stop and remove the containers.

Navigate to the project directory:

```bash
cd day65-opentelemetry-tracing
```

Run:

```bash
docker compose down -v
```

This command:

- Stops Jaeger.
- Stops the OpenTelemetry Collector.
- Removes the containers.
- Removes Compose-managed volumes and networks.

It does not delete the local configuration files:

```text
otel-collector-config.yaml
docker-compose.yml
```

## Cost

The entire assignment runs locally.

It requires:

- No AWS resources.
- No cloud infrastructure.
- No paid tracing backend.
- No external notification service.

There are no AWS cloud charges from this lab.

## Production Security

The PDF includes important production safety recommendations.

### Enable TLS

The local lab uses:

```yaml
tls:
  insecure: true
```

This is suitable only for the local testing environment.

In production, enable TLS on OTLP endpoints to protect telemetry in transit.

### Scrub Sensitive Attributes

Traces may accidentally contain sensitive information.

Examples include:

- Authorization headers.
- Credit card information.
- Personally identifiable information (PII).
- Passwords or tokens.

Use appropriate Collector processors to remove or redact sensitive attributes before exporting traces.

Never expose sensitive information in telemetry or commit credentials to source control.

---

# 26. Key Takeaways

After completing Day 65, the important concepts learned are:

1. Distributed tracing tracks requests across multiple services.
2. A Trace represents the complete end-to-end request journey.
3. A Span represents one individual operation within a trace.
4. The `trace_id` identifies the complete trace.
5. The `span_id` identifies an individual span.
6. The `parent_span_id` establishes parent-child relationships.
7. The W3C `traceparent` header propagates trace context across HTTP services.
8. OpenTelemetry is a vendor-neutral framework for traces, metrics, and logs.
9. OTLP is the protocol used to transport OpenTelemetry data.
10. OTLP gRPC uses port 4317.
11. OTLP HTTP uses port 4318.
12. The Collector pipeline consists of Receivers, Processors, and Exporters.
13. The Batch processor groups telemetry before exporting it.
14. Jaeger visualizes distributed traces using trace waterfalls.
15. telemetrygen generates synthetic traces for testing.
16. Auto-instrumentation captures supported operations automatically.
17. Manual instrumentation allows developers to create custom spans.
18. Head-based sampling makes decisions at the beginning of a trace.
19. Tail-based sampling makes decisions after the complete trace is available.
20. Trace IDs can connect traces with structured JSON logs.
21. Metrics, logs, and traces work together during production troubleshooting.
22. Production OTLP endpoints should use TLS.
23. Sensitive telemetry attributes should be removed or redacted before export.

---

# 27. Final Conclusion

Day 65 introduces OpenTelemetry and Distributed Tracing.

The assignment demonstrates how to build a vendor-neutral telemetry pipeline using an OpenTelemetry Collector and Jaeger.

The practical lab deploys both services using Docker Compose, generates synthetic checkout traces with telemetrygen, and inspects the resulting spans in the Jaeger UI.

It also generates payment-service error traces to demonstrate how tracing can help identify failed operations.

The assignment introduces important production concepts such as context propagation, Collector pipelines, auto-instrumentation, manual instrumentation, head-based sampling, tail-based sampling, and correlation between metrics, logs, and traces.

The most important lesson is that distributed tracing helps engineers follow a request across service boundaries, identify latency bottlenecks, and investigate failures using a connected view of the complete request journey.

**Trace every hop. Find the bottleneck. Stay vendor-neutral.**
