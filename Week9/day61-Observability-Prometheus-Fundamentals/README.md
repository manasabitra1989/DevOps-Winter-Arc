

# Day 61 — Observability & Prometheus Fundamentals

**DevOps Winter Arc — Day 61**  
**Assignment:** Metrics Collection, Scraping & PromQL

## 1. Objective

This lab introduces observability and Prometheus fundamentals. The practical work deploys Prometheus and Node Exporter locally using Docker Compose, inspects scrape targets, and uses PromQL to measure system health.

The lab runs entirely on local containers. It does not require AWS resources or cloud charges.

By the end of this lab, I should understand:

- The difference between monitoring and observability.
- The three pillars of observability: metrics, logs, and traces.
- How Prometheus collects and stores metrics.
- How Prometheus scrapes exporters over HTTP.
- The Prometheus time-series data model and core metric types.
- How to configure scrape jobs and static targets.
- How to query metrics using PromQL.
- How the Four Golden Signals help describe service health.
- Why high-cardinality labels can harm Prometheus performance.

## 2. Topics and Concepts

### 2.1 Monitoring vs. observability

**Monitoring** is the practice of collecting and checking signals to understand whether a system is operating as expected. It commonly uses dashboards, thresholds, and alerts to detect known problems.

**Observability** is the ability to understand a system’s internal behavior from the information it produces. It helps investigate why a system is behaving unexpectedly, including problems that were not anticipated in advance.

Monitoring and observability are related: monitoring helps identify that something may be wrong, while observability helps investigate what is happening and why.

### 2.2 The three pillars of observability

The three commonly used pillars are:

| Pillar | What it represents | Example |
|---|---|---|
| Metrics | Numeric measurements recorded over time | CPU utilization, request rate, available memory |
| Logs | Records of individual events | An application error message with a timestamp |
| Traces | The path of a request through one or more services | A request’s journey through an API, service, and database |

Metrics are useful for understanding trends and alerting. Logs provide event-level details. Traces help connect work across distributed components.

These signals complement each other. For example, a metric may show that request latency has increased; logs can show errors around the same time; and a trace can reveal which service or dependency contributed most to the delay.

### 2.3 Prometheus architecture

Prometheus is a monitoring system that collects and stores time-series metrics. In this lab, the main components are:

- **Prometheus server:** scrapes configured targets, stores samples, and evaluates PromQL queries.
- **Node Exporter:** exposes machine-level metrics such as CPU and memory measurements in Prometheus exposition format.
- **Scrape targets:** HTTP endpoints that Prometheus periodically reads.
- **Time Series Database (TSDB):** stores metric samples over time.
- **PromQL:** the query language used to select, calculate, and aggregate stored time series.

The local stack has Prometheus scraping itself and Node Exporter:

```text
Prometheus
  ├── scrapes itself: localhost:9090
  └── scrapes Node Exporter: node-exporter:9100

Node Exporter
  └── exposes host metrics at /metrics
```

Within Docker Compose, `node-exporter` is the service name. Compose provides service-name-based networking between the containers.

### 2.4 Pull-based HTTP scraping

Prometheus uses a **pull-based** collection model. It periodically sends HTTP requests to configured targets and retrieves their metrics.

The target exposes metrics, typically at `/metrics`. Prometheus reads the response and stores the samples with their timestamps and labels.

Pull-based scraping lets Prometheus control the scrape interval and check whether a target can be reached. If a scrape fails, Prometheus can record that the target is down.

The lab uses `static_configs`, which lists target addresses explicitly. In Kubernetes, Prometheus can instead use Kubernetes service discovery to find targets dynamically as Pods and Services change.

### 2.5 Prometheus time-series data model

A Prometheus time series is identified by a metric name and its label set. Samples contain a timestamp and a numeric value.

For example:

```text
node_memory_MemAvailable_bytes{job="node_exporter"} 123456789
```

This sample contains:

- **Metric name:** `node_memory_MemAvailable_bytes`
- **Label:** `job="node_exporter"`
- **Timestamp:** when the sample was recorded
- **Sample value:** the numeric measurement

Prometheus samples use `float64` values. A label is a key-value pair, such as `job="node_exporter"` or `mode="idle"`.

A time series is distinguished by its metric name and complete set of label values. Different label combinations create different series.

### 2.6 Scrape configuration

Prometheus configuration is written in YAML. This lab uses the following fields:

| Field | Purpose |
|---|---|
| `global` | Settings that apply globally unless overridden |
| `scrape_interval` | How often Prometheus scrapes targets |
| `evaluation_interval` | How often Prometheus evaluates rules |
| `scrape_configs` | Defines the scrape jobs |
| `job_name` | Names a scrape job and labels its scraped series |
| `static_configs` | Lists targets explicitly |
| `targets` | Hostnames and ports that Prometheus scrapes |

The lab sets both intervals to 15 seconds and configures two jobs: `prometheus` and `node_exporter`.

### 2.7 PromQL fundamentals

PromQL is Prometheus’s query language. It can select time series, filter them by labels, calculate rates, and aggregate results.

#### Instant vectors

An **instant vector** returns the latest sample for each matching time series at the query evaluation time.

Example:

```promql
up
```

This returns the current up/down value for each configured target.

#### Range vectors

A **range vector** selects samples from a time range for each matching series. Range vectors are commonly used with functions such as `rate()`.

Example:

```promql
rate(promhttp_metric_handler_requests_total[5m])
```

The `[5m]` selector gives the function a five-minute range of samples.

#### Label matchers

Label matchers filter time series based on label values.

Example:

```promql
node_cpu_seconds_total{mode="idle"}
```

This selects CPU time series whose `mode` label is `idle`.

#### `rate()`

`rate()` calculates the per-second average rate of increase of a counter over a selected range. It is commonly used with counters because the counter’s raw total does not directly show how quickly events are occurring.

#### `sum()`

`sum()` adds values across matching time series. It can be used with `by (...)` to preserve selected grouping labels.

Example:

```promql
sum by (job) (up)
```

This sums the `up` values grouped by job.

#### `by (...)`

The `by (...)` grouping clause groups an aggregation by the listed labels.

Example:

```promql
avg by (cpu) (...)
```

This produces a separate average for each `cpu` label value.

#### `histogram_quantile()`

`histogram_quantile()` estimates a quantile from histogram bucket data. For example, a query can use it to estimate the 95th percentile (p95) of request duration.

Histogram buckets can be aggregated across instances before calculating the quantile, which makes histograms useful for service-wide latency analysis.

## 3. Metric Types

Prometheus uses four core metric types: Counter, Gauge, Histogram, and Summary.

### 3.1 Counter

A **Counter** is a monotonically increasing value. It normally increases and resets when the instrumented process restarts.

Examples include total HTTP requests and total processed jobs.

A counter’s raw value tells us how many events have occurred since it began counting. To understand how quickly events are occurring, use `rate()` or `increase()`.

Example:

```promql
rate(http_requests_total[5m])
```

This calculates the average per-second increase in the request counter over five minutes.

### 3.2 Gauge

A **Gauge** represents a value that can increase or decrease.

Examples include available memory, active connections, and queue depth.

A gauge is suitable for measurements that can move in either direction. It is generally queried directly rather than wrapped in `rate()`.

Example:

```promql
node_memory_MemAvailable_bytes
```

This returns the available-memory measurement exposed by Node Exporter.

### 3.3 Histogram

A **Histogram** samples observations into configurable buckets. It can be used for measurements such as request duration or response size.

A histogram exposes bucket counts, including cumulative bucket counts, and a count and sum of observations. Histogram bucket data can be aggregated across multiple instances.

Example metric family:

```text
http_request_duration_seconds_bucket
```

`histogram_quantile()` can estimate a latency quantile from the bucket data.

### 3.4 Summary

A **Summary** calculates streaming quantiles on the client side. It can expose request-latency quantiles calculated by the instrumented application.

Summary quantiles cannot be aggregated across multiple instances to produce a correct fleet-wide quantile. For service-wide p95 or p99 latency across multiple Pods, histograms are generally preferred because their bucket counts can be aggregated before calculating the quantile.

## 4. Practical Lab — Local Prometheus and Node Exporter

### 4.1 Prerequisites

This lab uses Docker and Docker Compose. Check that they are installed:

```bash
docker --version
docker compose version
```

Create the lab directory and move into it:

```bash
mkdir -p day61-prometheus-metrics
cd day61-prometheus-metrics
```

The folder should contain these two configuration files:

```text
day61-prometheus-metrics/
├── prometheus.yml
└── docker-compose.yml
```

### 4.2 Create `prometheus.yml`

Create the file:

```bash
nano prometheus.yml
```

Paste the following configuration:

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: "prometheus"
    static_configs:
      - targets: ["localhost:9090"]

  - job_name: "node_exporter"
    static_configs:
      - targets: ["node-exporter:9100"]
```

Save and exit Nano using `Ctrl+O`, `Enter`, then `Ctrl+X`.

#### Configuration explanation

- `scrape_interval: 15s` tells Prometheus to scrape targets every 15 seconds.
- `evaluation_interval: 15s` sets how often Prometheus evaluates rules.
- The `prometheus` job scrapes Prometheus itself at `localhost:9090`.
- The `node_exporter` job scrapes Node Exporter at `node-exporter:9100`.
- `static_configs` defines the targets directly in the configuration.

The `node-exporter` hostname works because it is the Compose service name on the Compose network.

### 4.3 Create `docker-compose.yml`

Create the file:

```bash
nano docker-compose.yml
```

Paste:

```yaml
services:
  prometheus:
    image: prom/prometheus:v2.54.1
    container_name: day61-prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro
    command:
      - "--config.file=/etc/prometheus/prometheus.yml"

  node-exporter:
    image: prom/node-exporter:v1.8.2
    container_name: day61-node-exporter
    ports:
      - "9100:9100"
```

Save and exit Nano.

#### Compose configuration explanation

- `services` defines the containers Compose will run.
- `image` specifies the image and version for each service.
- `container_name` sets a recognizable container name.
- `ports` publishes the container port on the local machine.
- The Prometheus volume mounts `prometheus.yml` into the container.
- `:ro` mounts the configuration read-only.
- `command` tells Prometheus which configuration file to load.

Prometheus is available on local port `9090`; Node Exporter is available on local port `9100`.

### 4.4 Start the stack

Run these commands from inside `day61-prometheus-metrics`:

```bash
docker compose up -d
docker compose ps
```

`docker compose up -d` starts the services in the background. It downloads the specified images if they are not already available locally.

`docker compose ps` lists the Compose services and their status. Both services should be running.

### 4.5 Inspect raw Node Exporter metrics

Open this URL in a browser:

```text
http://localhost:9100/metrics
```

This endpoint displays raw Prometheus exposition text from Node Exporter.

Look for metric names such as:

```text
node_cpu_seconds_total
node_memory_MemAvailable_bytes
```

Node Exporter exposes machine-level metrics. Prometheus periodically scrapes this endpoint and stores the returned samples.

### 4.6 Verify Prometheus scrape targets

Open:

```text
http://localhost:9090/targets
```

Confirm that both jobs are shown with **State: UP**:

- `prometheus`
- `node_exporter`

A target is `UP` when Prometheus can successfully scrape it. If a target is unavailable, Prometheus records its `up` value as `0`.

### 4.7 Open the Prometheus Graph UI

Open:

```text
http://localhost:9090/graph
```

Enter each query and click **Execute**. Switch between **Table** and **Graph** views to inspect the results.

## 5. PromQL Exercises

### Query 1 — Check target availability

```promql
up
```

The `up` metric reports scrape status for each target:

- `1` means the target is up.
- `0` means the target is down.

The result includes a series for each configured target.

### Query 2 — Per-second HTTP request rate to Prometheus’s metrics endpoint

```promql
rate(promhttp_metric_handler_requests_total[5m])
```

This calculates the per-second rate of increase of the Prometheus metrics handler request counter over the previous five minutes.

The value can be low or zero if the endpoint has received little traffic.

### Query 3 — Available memory in megabytes

```promql
node_memory_MemAvailable_bytes / 1024 / 1024
```

Node Exporter reports available memory in bytes. Dividing by 1024 twice converts the value to mebibytes (MiB), though the exercise labels the result megabytes.

### Query 4 — CPU idle percentage per core over a one-minute window

```promql
100 * avg by (cpu) (rate(node_cpu_seconds_total{mode="idle"}[1m]))
```

This query:

1. Selects CPU time series where `mode="idle"`.
2. Uses `rate()` to calculate the rate of idle CPU time over one minute.
3. Groups the results by `cpu`.
4. Multiplies by 100 to express the result as a percentage.

The result estimates the percentage of time each CPU core was idle during the one-minute window.

### Query 5 — Count of scraped time series per job

```promql
count by (job) ({__name__=~".+"})
```

This selects series with a non-empty metric name, counts them, and groups the counts by the `job` label.

It gives an approximate view of how many time series are being scraped for each job.

## 6. Failure Test — Stop and Restart Node Exporter

The purpose of this test is to observe how Prometheus reports a target that becomes unavailable and then returns.

### 6.1 Stop Node Exporter

From the lab directory, run:

```bash
docker compose stop node-exporter
```

Wait 20 seconds.

### 6.2 Check the target status

In the Prometheus Graph UI at `http://localhost:9090/graph`, run:

```promql
up
```

Observe the `node_exporter` series. After Prometheus detects the failed scrape, its value should become `0`. The Prometheus target should remain up.

### 6.3 Restart Node Exporter

Run:

```bash
docker compose start node-exporter
```

Wait for the next scrape, then run the following query again:

```promql
up
```

The `node_exporter` series should return to `1`.

This test demonstrates that Prometheus can detect scrape failures and record target availability as a metric.

## 7. The Four Golden Signals

The Four Golden Signals are a useful starting point for monitoring a service:

| Signal | Meaning | Example measurements |
|---|---|---|
| Latency | How long requests take | Request duration, p95/p99 latency |
| Traffic | How much demand the service receives | Requests per second |
| Errors | How often requests fail | Error count or error rate |
| Saturation | How close a resource is to its capacity | CPU, memory, queue depth |

For a new web service, a useful initial set of measurements is request rate, request latency, request error rate, and resource pressure such as CPU or memory usage.

These signals help answer four practical questions: Is the service slow? How much work is it handling? Are requests failing? Is it approaching a resource limit?

## 8. Metric Cardinality

**Metric cardinality** refers to the number of unique time series produced by metric names and their label combinations.

Every unique combination of metric name and label values creates a separate time series. For example, adding a label such as `user_id` can create a new series for every user observed.

High-cardinality labels can rapidly increase the number of series stored in Prometheus’s TSDB. This increases memory and storage use and can reduce performance.

Avoid unbounded labels such as:

- `user_id`
- `request_id`
- Raw IP addresses

Prefer labels with a bounded set of values, such as service name, HTTP method, or status class, when those labels fit the metric’s purpose.

## 9. Interview Questions and Answers

### 1. What is the difference between monitoring and observability, and what are the three pillars?

Monitoring checks signals and known conditions to identify whether a system is operating as expected. Observability helps understand system behavior from the telemetry it produces, including unexpected behavior.

The three pillars are metrics, logs, and traces. Metrics provide numeric measurements, logs record events, and traces show the path of requests through components.

### 2. Why does Prometheus use pull-based scraping instead of push? When would you use a Pushgateway?

Prometheus uses pull-based scraping so it can control when targets are scraped and check whether each target is reachable. Targets expose metrics over HTTP, and Prometheus retrieves them on a schedule.

A Pushgateway can be useful for short-lived batch jobs that may finish before Prometheus has a chance to scrape them. It is not a general replacement for Prometheus’s pull-based model.

### 3. What is the difference between a Counter and a Gauge, and why should you wrap Counters in `rate()`?

A Counter increases monotonically and resets on restart. A Gauge can increase or decrease.

`rate()` calculates the per-second rate of increase of a counter over a time range. This is useful for measurements such as requests per second, rather than only seeing the total number of requests since the counter began.

### 4. Histogram vs. Summary — why are Histograms preferred for calculating p95/p99 latency across multiple Pods?

A Histogram records observations in configurable buckets. Its bucket counts can be aggregated across Pods before calculating a quantile.

A Summary calculates streaming quantiles on the client side. Those quantiles cannot be correctly aggregated across multiple instances. Histograms are therefore generally preferred for fleet-wide p95/p99 latency calculations.

### 5. What are the Four Golden Signals, and which metrics would you monitor first for a new web service?

The Four Golden Signals are latency, traffic, errors, and saturation.

For a new web service, I would start with request duration, requests per second, request error rate, and resource measurements such as CPU and memory.

### 6. What is metric cardinality, and what happens if a developer adds `user_id` as a label?

Cardinality is the number of unique time series. Each unique combination of metric name and label values creates a separate series.

Adding `user_id` can create a very large number of series, increasing TSDB memory and storage use and harming Prometheus performance. High-cardinality labels should be avoided unless there is a clear need and a deliberate plan for managing their impact.

### 7. How does Prometheus discover targets dynamically in Kubernetes compared to `static_configs`?

With `static_configs`, target addresses are listed explicitly in Prometheus configuration. Kubernetes service discovery can find targets dynamically as Pods and Services change, reducing the need to maintain target addresses manually.

## 10. Cleanup

When finished, run this command from the lab directory:

```bash
docker compose down -v
```

This stops and removes the Compose containers and network. The `-v` option also removes Compose-managed volumes.

The lab runs locally and does not require AWS resources or cloud charges.

### Safety note

In production, never expose Prometheus or Node Exporter ports directly to the public internet without authentication and network restrictions.

## Key Takeaways

- Prometheus collects metrics by periodically scraping HTTP endpoints.
- Node Exporter exposes machine-level metrics for Prometheus to scrape.
- Prometheus stores samples as time series identified by metric names and labels.
- PromQL supports selecting, filtering, calculating, and aggregating time-series data.
- Counters are commonly queried with `rate()` or `increase()`, while Gauges represent values that can move up or down.
- Histograms support aggregation across instances for service-wide quantile calculations.
- The Four Golden Signals are latency, traffic, errors, and saturation.
- High-cardinality labels can create too many time series and exhaust TSDB resources.

**Measure it. Query it. Understand it.**

