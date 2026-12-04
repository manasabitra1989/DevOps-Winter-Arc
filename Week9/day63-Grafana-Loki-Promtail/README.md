# Day 63 — Log Aggregation with Grafana Loki & Promtail

## Assignment: Centralized Logging, Label Indexing & LogQL

---

# 1. Introduction

Day 63 focuses on centralized logging using Grafana Loki, Promtail, and Grafana.

In the previous days, Prometheus was used to collect metrics and Grafana was used to visualize those metrics through dashboards.

In Day 63, the focus shifts from metrics monitoring to log aggregation and analysis.

Applications generate logs containing information about their activities, warnings, errors, and failures. In a containerized environment, collecting and managing logs from multiple containers can become difficult.

Centralized logging solves this problem by collecting logs from different applications and storing them in a common logging system.

The main objectives of Day 63 are:

- Deploy a local centralized logging stack using Docker Compose.
- Understand Grafana Loki architecture.
- Use Promtail to collect and ship application logs.
- Generate structured JSON application logs.
- Automatically configure Loki as a Grafana data source.
- Understand Loki labels and label cardinality.
- Learn LogQL for searching and analyzing logs.
- Convert log entries into numerical metrics.
- Test real-time log streaming using Grafana Live Tail.
- Understand the architectural differences between Loki and Elasticsearch.

This lab runs entirely using local Docker containers. No AWS resources or cloud charges are required.

---

# 2. Architecture of the Logging Stack

The Day 63 architecture contains three main components:

1. Application logs
2. Promtail
3. Grafana Loki
4. Grafana for visualization and querying

## 2.1 Application Logs

Applications generate logs whenever an event occurs.

Examples:

- User login.
- Order creation.
- Payment failure.
- Database connection timeout.
- API request processing.
- Application warnings and errors.

For this assignment, application logs are stored in:

`logs/app.log`

The logs will use structured JSON format.

Example:

```json
{"level":"error","service":"orders","msg":"database timeout","latency_ms":1250}
```

## 2.2 Grafana Loki

Loki is an open-source log aggregation system developed by Grafana Labs.

Its purpose is to collect, store, and query application logs.

Loki uses a different indexing approach from traditional full-text search systems.

Instead of indexing every word in the log content, Loki primarily indexes metadata labels.

Examples of labels:

```text
job="app-logs"
env="dev"
```

The actual log messages are stored in compressed chunks.

This architecture makes Loki suitable for centralized logging, especially in Kubernetes and containerized environments.

## 2.3 Promtail

Promtail is a log collection agent that reads log files and sends their contents to Loki.

Its responsibilities include:

- Monitoring log files.
- Reading newly generated log entries.
- Attaching metadata labels.
- Tracking reading positions.
- Sending logs to Loki through its HTTP API.

Promtail acts as the log shipper between the application and Loki.

The assignment uses Promtail version `3.1.1`.

Grafana Alloy and Fluent Bit are also mentioned as alternative log shipping tools.

## 2.4 Grafana

Grafana provides the interface for exploring and analyzing logs.

It connects to Loki as a data source and uses LogQL to retrieve log entries.

Grafana allows engineers to:

- Search application logs.
- Filter logs by labels.
- Parse structured JSON fields.
- View error messages.
- Create metric queries from logs.
- Monitor logs in real time using Live Tail.

## 2.5 Complete Logging Data Flow

The logging pipeline works as follows:

1. An application generates a log message.
2. The application writes the message into `logs/app.log`.
3. Promtail monitors the log file.
4. Promtail reads new log entries.
5. Promtail attaches labels such as `job` and `env`.
6. Promtail sends the logs to Loki.
7. Loki stores the logs and indexes their metadata labels.
8. Grafana connects to Loki.
9. Engineers use LogQL in Grafana Explore to search and analyze the logs.

The complete data flow is:

```text
Application
    |
    v
logs/app.log
    |
    v
Promtail
    |
    | Adds labels and tracks positions
    v
Grafana Loki
    |
    | Stores and indexes logs
    v
Grafana
    |
    v
Explore + LogQL
```

---

# 3. Important Concepts to Learn

## 3.1 Why Centralized Logging Matters

In traditional environments, logs may be stored locally on individual servers.

However, modern applications frequently run inside containers and Kubernetes Pods.

Containers and Pods are ephemeral, which means they can be stopped, deleted, or recreated.

If logs are stored only inside individual containers, historical logs can become difficult to access after a container is removed.

Centralized logging solves this problem by collecting logs from different applications and storing them in a central location.

### Advantages of Centralized Logging

**1. Centralized access**

Engineers can search logs from multiple applications in one place.

**2. Easier troubleshooting**

Application errors can be investigated without manually accessing individual containers.

**3. Historical log analysis**

Logs can be retained and searched after containers are stopped or recreated.

**4. Distributed application monitoring**

Logs from multiple microservices can be analyzed together.

**5. Faster incident investigation**

Engineers can identify errors and investigate the events surrounding a failure.

**6. Kubernetes compatibility**

Logs from different Pods and services can be collected into a common logging backend.

## 3.2 Understanding Loki Architecture

Loki uses a label-based indexing architecture.

For example, consider this log entry:

```json
{"level":"error","service":"orders","msg":"database timeout","latency_ms":1250}
```

The log stream might have the following labels:

```text
{job="app-logs", env="dev"}
```

Loki indexes the metadata labels and stores the actual log lines in compressed chunks.

When querying logs, Loki first identifies the matching streams using labels and then processes the log contents.

### Why Does Loki Index Labels Instead of Every Word?

Indexing every word in every log line can require substantial storage and processing resources.

Loki reduces this indexing overhead by concentrating on metadata labels.

Advantages include:

- Efficient label-based log retrieval.
- Reduced indexing overhead.
- Compressed log storage.
- Good integration with Prometheus-style monitoring.
- Suitability for centralized logging in containerized environments.

However, Loki is not designed to provide the same full-text inverted indexing model as Elasticsearch.

## 3.3 Understanding Log Shippers

A log shipper is an agent that collects logs from applications or files and forwards them to a centralized logging backend.

The assignment introduces three tools:

### Promtail

Promtail reads log files, attaches labels, tracks positions, and sends logs to Loki.

### Fluent Bit

Fluent Bit is a lightweight log processor and forwarder that can collect and send logs to different backends.

### Grafana Alloy

Grafana Alloy is Grafana's telemetry collection and processing agent. It supports collecting and forwarding logs, metrics, and traces.

For this assignment, Promtail is used because the provided practical configuration is based on it.

## 3.4 Structured Logging vs Unstructured Logging

### Unstructured Logging

Unstructured logging stores messages as ordinary text.

Example:

```text
ERROR database timeout in orders service
```

Advantages:

- Easy for humans to read.
- Simple to generate.
- Suitable for basic applications.

Disadvantages:

- Difficult to extract individual fields consistently.
- Filtering by service or severity can be harder.
- Automation and analysis are more complicated.

### Structured Logging

Structured logging stores log messages in a defined format, such as JSON or logfmt.

Example:

```json
{"level":"error","service":"orders","msg":"database timeout","latency_ms":1250}
```

Advantages:

- Easy to parse.
- Individual fields can be extracted.
- Easier filtering and searching.
- Supports log-based metric queries.
- Suitable for production microservices.

### Difference

| Unstructured Logging | Structured Logging |
|---|---|
| Plain-text messages | Defined fields and values |
| Harder to parse | Easier to parse |
| Less consistent | More consistent |
| Manual text filtering | Field-based filtering |
| Limited automation | Better for automated analysis |

For Day 63, JSON structured logging is used.

## 3.5 Understanding Promtail Positions

Promtail maintains a positions file:

```text
/tmp/positions.yaml
```

This file stores the reading position of each monitored log file.

For example, imagine that an application generates a log file containing 1,000 bytes.

Promtail has already read 500 bytes.

It records the current reading position so it knows where to continue.

If Promtail restarts, it can read the saved position and continue processing from where it previously stopped.

This helps avoid repeatedly sending previously processed log entries.

The positions file is configured in `promtail-config.yml`:

```yaml
positions:
  filename: /tmp/positions.yaml
```

Promtail manages this file automatically.

It is not a configuration file that must be manually created in the project directory.

## 3.6 Understanding LogQL

LogQL is the query language used by Grafana Loki.

It allows engineers to search, filter, parse, and analyze log entries.

LogQL has two main types of queries:

1. Log queries.
2. Metric queries.

### A. Log Queries

Log queries return actual log lines.

They use stream selectors, line filters, and parsers.

### B. Metric Queries

Metric queries convert matching log entries into numerical results.

They use functions such as:

- `rate()`
- `count_over_time()`

These results can be displayed as graphs in Grafana.

## 3.7 Stream Selectors

A stream selector identifies log streams using metadata labels.

Example:

```logql
{job="app-logs"}
```

This selects logs belonging to the `app-logs` job.

Another example:

```logql
{job="app-logs", env="dev"}
```

This selects application logs from the development environment.

Stream selectors are important because Loki uses labels to identify which log streams should be searched.

## 3.8 Line Filters

Line filters search the actual content of selected log lines.

Example:

```logql
{job="app-logs"} |= "error"
```

The `|=` operator selects log lines containing the specified text.

Other useful operators include:

| Operator | Meaning |
|---|---|
| `|=` | Contains the specified text |
| `!=` | Does not contain the specified text |
| `|~` | Matches a regular expression |
| `!~` | Does not match a regular expression |

Example:

```logql
{job="app-logs"} != "success"
```

This excludes log lines containing the word `success`.

## 3.9 JSON Parser

The JSON parser extracts fields from structured JSON log messages.

Example log:

```json
{"level":"error","service":"orders","msg":"database timeout","latency_ms":1250}
```

Query:

```logql
{job="app-logs"} | json
```

This extracts fields such as:

- `level`
- `service`
- `msg`
- `latency_ms`

You can then filter using those extracted fields.

Example:

```logql
{job="app-logs"} | json | level="error"
```

This returns error-level logs.

## 3.10 Metric Queries

Metric queries convert logs into numerical measurements.

Two important functions are:

### count_over_time()

Counts the number of matching log entries over a specified time range.

Example:

```logql
count_over_time({job="app-logs"}[5m])
```

This counts matching log entries over the previous five minutes.

### rate()

Calculates the average rate of matching log entries over a specified time window.

Example:

```logql
rate({job="app-logs"}[5m])
```

This calculates the per-second rate of log entries over the previous five minutes.

These functions help create monitoring metrics from application logs.

## 3.11 Label Cardinality

Cardinality refers to the number of unique values or combinations of values associated with labels.

For example:

```text
job="app-logs"
env="dev"
```

These are relatively stable labels.

However, consider:

```text
user_id="12345"
trace_id="abc123"
order_id="order-98765"
```

These values can change frequently.

If every request creates new label combinations, Loki can accumulate a huge number of streams.

This is called a high-cardinality problem.

### Best Practice

Do not use unbounded values as Loki stream labels.

Bad practice:

```text
{job="app-logs", user_id="12345", trace_id="abc123"}
```

Better practice:

```text
{job="app-logs", env="dev"}
```

Keep dynamic values inside the JSON log body:

```json
{"level":"error","user_id":"12345","trace_id":"abc123","msg":"request failed"}
```

Extract them at query time:

```logql
{job="app-logs"} | json | user_id="12345"
```

This keeps the number of Loki streams manageable.

## 3.12 Correlating Metrics and Logs

Metrics and logs provide different types of information.

**Metrics** provide numerical measurements.

Examples:

- CPU usage.
- Memory usage.
- Request rate.
- Error rate.

**Logs** provide detailed event information.

Examples:

- Database timeout.
- Authentication failure.
- Payment gateway error.
- Application exception.

Prometheus and Loki can be used together through Grafana.

For example:

1. Prometheus detects an increase in application errors.
2. Grafana displays the error rate in a dashboard.
3. An engineer opens Loki in Grafana Explore.
4. The engineer searches for error-level application logs.
5. The engineer investigates the actual error messages.

This makes it easier to understand what caused a metric anomaly.

---

# 4. Loki vs Elasticsearch (ELK / OpenSearch)

The assignment compares Grafana Loki with Elasticsearch and OpenSearch.

| Dimension | Grafana Loki | Elasticsearch / OpenSearch |
|---|---|---|
| Indexing model | Indexes metadata labels | Full-text inverted index across fields and words |
| Log storage | Stores log lines in compressed chunks | Stores indexed documents |
| Storage and cost | Lightweight and cost-effective; works well with object storage | Higher memory, CPU, and disk footprint for full-text indexing |
| Best used for | Label-based log correlation and Kubernetes/Prometheus environments | Complex ad-hoc full-text search, SIEM, and heavy analytics |

## Why Is Loki Often Paired with Prometheus?

Prometheus and Loki have similar label-based approaches.

Prometheus uses labels to identify metric time series.

Loki uses labels to identify log streams.

Their responsibilities are different:

- Prometheus collects and stores metrics.
- Loki collects and stores logs.
- Grafana visualizes both.

Using both systems makes it easier to correlate application metrics with detailed log messages.

Example:

Prometheus shows that an application error rate has increased.

Loki can then be queried to identify the actual error messages responsible for the increase.

---

# 5. Practical Lab — Local Loki, Promtail & Grafana Stack

## 5.1 Prerequisites

Required tools:

- Docker
- Docker Compose
- Grafana Loki
- Grafana Promtail
- Grafana

The assignment uses these image versions:

| Component | Image version |
|---|---|
| Loki | `grafana/loki:3.1.1` |
| Promtail | `grafana/promtail:3.1.1` |
| Grafana | `grafana/grafana:11.2.2` |

The entire lab runs locally using Docker Compose.

## 5.2 Create the Project Directory

Create a separate directory for Day 63:

```bash
mkdir -p day63-loki-logging/logs

mkdir -p day63-loki-logging/grafana/provisioning/datasources

cd day63-loki-logging
```

The required project structure is:

```text
day63-loki-logging/
├── docker-compose.yml
├── promtail-config.yml
├── logs/
│   └── app.log
└── grafana/
    └── provisioning/
        └── datasources/
            └── loki.yml
```

## 5.3 Create the Application Log File

Create an empty log file:

```bash
touch logs/app.log
```

This file will contain the application log entries.

Promtail will monitor this file and forward new log entries to Loki.

## 5.4 Configure Promtail

Create the configuration file:

```bash
nano promtail-config.yml
```

Add:

```yaml
server:
  http_listen_port: 9080

positions:
  filename: /tmp/positions.yaml

clients:
  - url: http://loki:3100/loki/api/v1/push

scrape_configs:
  - job_name: app-logs
    static_configs:
      - targets: [localhost]
        labels:
          job: app-logs
          env: dev
          __path__: /var/log/demo/*.log
```

Save the file.

### Explanation of the Configuration

**server**

```yaml
server:
  http_listen_port: 9080
```

Configures Promtail's HTTP server.

**positions**

```yaml
positions:
  filename: /tmp/positions.yaml
```

Defines the file used to track how much of each log file Promtail has read.

**clients**

```yaml
clients:
  - url: http://loki:3100/loki/api/v1/push
```

Defines the Loki endpoint where Promtail sends logs.

The URL uses the Docker Compose service name `loki`.

**scrape_configs**

```yaml
scrape_configs:
  - job_name: app-logs
```

Defines the log collection job.

**static_configs**

```yaml
static_configs:
  - targets: [localhost]
```

Defines the static target configuration for the log collection job.

**labels**

```yaml
labels:
  job: app-logs
  env: dev
```

Attaches two labels to the collected logs.

**__path__**

```yaml
__path__: /var/log/demo/*.log
```

Specifies which log files Promtail should monitor.

The wildcard `*.log` means Promtail reads files ending with `.log` inside the configured directory.

## 5.5 Configure Loki as the Grafana Data Source

Create the directory if it does not already exist:

```bash
mkdir -p grafana/provisioning/datasources
```

Create:

```bash
nano grafana/provisioning/datasources/loki.yml
```

Add:

```yaml
apiVersion: 1

datasources:
  - name: Loki
    type: loki
    access: proxy
    url: http://loki:3100
    isDefault: true
    editable: false
```

Save the file.

### Explanation

| Setting | Purpose |
|---|---|
| `apiVersion: 1` | Defines the provisioning format. |
| `name: Loki` | Sets the data source name. |
| `type: loki` | Defines Loki as the data source type. |
| `access: proxy` | Grafana's server connects to Loki. |
| `url` | Specifies Loki's service endpoint. |
| `isDefault: true` | Makes Loki the default data source. |
| `editable: false` | Prevents editing the provisioned data source through the UI. |

The URL is:

```text
http://loki:3100
```

The service name `loki` is used because Grafana and Loki communicate through the Docker Compose network.

## 5.6 Create docker-compose.yml

Create:

```bash
nano docker-compose.yml
```

Add:

```yaml
services:
  loki:
    image: grafana/loki:3.1.1
    container_name: day63-loki
    ports:
      - "3100:3100"
    command: -config.file=/etc/loki/local-config.yaml

  promtail:
    image: grafana/promtail:3.1.1
    container_name: day63-promtail
    volumes:
      - ./promtail-config.yml:/etc/promtail/config.yml:ro
      - ./logs:/var/log/demo:ro
    command: -config.file=/etc/promtail/config.yml

  grafana:
    image: grafana/grafana:11.2.2
    container_name: day63-grafana
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_USER=admin
      - GF_SECURITY_ADMIN_PASSWORD=admin
    volumes:
      - ./grafana/provisioning:/etc/grafana/provisioning:ro
```

Save the file.

### Explanation

**loki service**

Runs the Loki logging backend.

```yaml
image: grafana/loki:3.1.1
```

Uses Loki version 3.1.1.

```yaml
ports:
  - "3100:3100"
```

Exposes Loki on host port 3100.

**promtail service**

Runs the Promtail log collection agent.

```yaml
volumes:
  - ./promtail-config.yml:/etc/promtail/config.yml:ro
```

Mounts the Promtail configuration.

```yaml
- ./logs:/var/log/demo:ro
```

Makes the local logs directory available inside the Promtail container.

The path matches the `__path__` configured in Promtail.

**grafana service**

Runs Grafana.

```yaml
ports:
  - "3000:3000"
```

Exposes Grafana on port 3000.

```yaml
environment:
  - GF_SECURITY_ADMIN_USER=admin
  - GF_SECURITY_ADMIN_PASSWORD=admin
```

Sets the administrator credentials for the local lab.

```yaml
volumes:
  - ./grafana/provisioning:/etc/grafana/provisioning:ro
```

Mounts the Loki data source provisioning configuration into Grafana.

The `:ro` suffix means read-only.

## 5.7 Validate Docker Compose Configuration

Run:

```bash
docker compose config
```

This checks whether the Docker Compose configuration can be parsed.

If the configuration is valid, Docker Compose displays the resolved configuration.

## 5.8 Start the Logging Stack

Run:

```bash
docker compose up -d
```

This starts the Loki, Promtail, and Grafana containers in detached mode.

Check the containers:

```bash
docker compose ps
```

Expected containers:

```text
day63-loki
day63-promtail
day63-grafana
```

Check the logs:

```bash
docker compose logs --tail=50
```

Check individual services:

```bash
docker compose logs loki
docker compose logs promtail
docker compose logs grafana
```

## 5.9 Verify Loki

Open:

```text
http://localhost:3100/ready
```

The expected response is:

```text
ready
```

Alternatively, run:

```bash
curl http://localhost:3100/ready
```

This confirms Loki is ready to accept requests.

## 5.10 Access Grafana

Open:

```text
http://localhost:3000
```

Use the following credentials:

```text
Username: admin
Password: admin
```

These credentials are for the disposable local lab only.

If Grafana asks you to change the password, set a new local lab password.

---

# 6. Generate Structured Application Logs

The assignment requires four JSON log entries.

Make sure you are inside the `day63-loki-logging` directory.

Create the log entries using the following commands.

### Log 1 — Information Message

```bash
echo '{"level":"info","service":"orders","msg":"order created","latency_ms":42}' >> logs/app.log
```

Meaning:

- Level: info
- Service: orders
- Message: order created
- Latency: 42 milliseconds

### Log 2 — Warning Message

```bash
echo '{"level":"warn","service":"payments","msg":"retrying gateway","latency_ms":310}' >> logs/app.log
```

Meaning:

- Level: warn
- Service: payments
- Message: retrying gateway
- Latency: 310 milliseconds

### Log 3 — Orders Service Error

```bash
echo '{"level":"error","service":"orders","msg":"database timeout","latency_ms":1250}' >> logs/app.log
```

Meaning:

- Level: error
- Service: orders
- Message: database timeout
- Latency: 1250 milliseconds

### Log 4 — Authentication Error

```bash
echo '{"level":"error","service":"auth","msg":"invalid token","latency_ms":18}' >> logs/app.log
```

Meaning:

- Level: error
- Service: auth
- Message: invalid token
- Latency: 18 milliseconds

## 6.1 Verify the Log File

Run:

```bash
cat logs/app.log
```

You should see four JSON lines.

The log file now contains:

| Level | Service | Message | Latency |
|---|---|---|---:|
| info | orders | order created | 42 ms |
| warn | payments | retrying gateway | 310 ms |
| error | orders | database timeout | 1250 ms |
| error | auth | invalid token | 18 ms |

## 6.2 Verify Promtail

Run:

```bash
docker compose logs --tail=50 promtail
```

Check for configuration errors or failed connections to Loki.

The Promtail container should be running and monitoring the mounted log directory.

Check Loki readiness again:

```bash
curl http://localhost:3100/ready
```

A successful readiness response confirms Loki is running, but the actual log entries must still be verified through Grafana Explore.

---

# 7. Grafana UI — Step-by-Step Log Exploration

This section explains how to operate the Grafana interface for Day 63.

## 7.1 Open Grafana

Open your browser and navigate to:

```text
http://localhost:3000
```

Log in using:

```text
Username: admin
Password: admin
```

## 7.2 Verify Loki Data Source

After logging in:

1. Open the left sidebar.
2. Navigate to Connections.
3. Select Data sources.
4. Find the Loki data source.
5. Open it.
6. Confirm the URL is:

```text
http://loki:3100
```

7. Click Save & Test if available.

The Loki data source should already exist because it was provisioned using YAML.

If it does not appear, check:

- The provisioning YAML file path.
- The Docker Compose volume mount.
- Grafana container logs.
- Whether the data source YAML is valid.

## 7.3 Open Grafana Explore

1. Open the left sidebar.
2. Select Explore.
3. Find the data source dropdown.
4. Select Loki.
5. Open the query editor.

Explore is where engineers run LogQL queries and inspect returned log lines.

## 7.4 Understand the Explore Interface

The main elements are:

**Data Source Selector**

Selects the logging backend. For Day 63, choose Loki.

**Query Editor**

The area where LogQL queries are written.

**Run Query**

Executes the query and retrieves matching log entries.

**Time Range Selector**

Defines the time period over which logs are searched.

For this assignment, use a range such as Last 15 minutes or Last 1 hour.

**Results Area**

Displays the matching log entries or metric results.

**Live**

Enables real-time streaming of incoming logs.

---

# 8. Practise the Four LogQL Queries

The following four queries are required by the Day 63 assignment.

Run each query separately in Grafana Explore with Loki selected.

## Query 1 — Select All Logs from the app-logs Stream

### Query

```logql
{job="app-logs", env="dev"}
```

### Steps in Grafana

1. Open Explore.
2. Select Loki.
3. Enter the query:

```logql
{job="app-logs", env="dev"}
```

4. Select a suitable time range.
5. Click Run Query.

### Expected Result

All four generated log entries should appear.

### Explanation

`{}` is the stream selector.

`job="app-logs"` selects the application log job.

`env="dev"` filters the development environment.

This query retrieves all log lines belonging to the selected stream.

## Query 2 — Filter Lines Containing "error"

### Query

```logql
{job="app-logs"} |= "error"
```

### Steps in Grafana

1. Open Explore.
2. Select Loki.
3. Enter the query.
4. Click Run Query.

### Expected Result

Two error entries should appear:

```json
{"level":"error","service":"orders","msg":"database timeout","latency_ms":1250}
```

```json
{"level":"error","service":"auth","msg":"invalid token","latency_ms":18}
```

### Explanation

`{job="app-logs"}` selects the application log stream.

`|=` is a line filter operator.

`"error"` is the text being searched.

The query returns log lines containing the word `error`.

This query filters the log content, not the metadata labels.

## Query 3 — Parse JSON and Filter by Service and Level

### Query

```logql
{job="app-logs"} | json | service="orders" | level="error"
```

### Steps in Grafana

1. Open Explore.
2. Select Loki.
3. Enter the query.
4. Click Run Query.

### Expected Result

One log entry should appear:

```json
{"level":"error","service":"orders","msg":"database timeout","latency_ms":1250}
```

### Explanation

`{job="app-logs"}` selects the application log stream.

`| json` parses the JSON log body and extracts its fields.

`service="orders"` filters logs belonging to the orders service.

`level="error"` filters error-level logs.

The query demonstrates how structured logging makes it possible to filter logs using individual JSON fields.

## Query 4 — Count Errors Per Service Over Five Minutes

### Query

```logql
sum by (service) (
  count_over_time(
    {job="app-logs"} | json | level="error" [5m]
  )
)
```

### Steps in Grafana

1. Open Explore.
2. Select Loki.
3. Enter the metric query.
4. Select a suitable time range.
5. Click Run Query.
6. View the metric results.
7. Select the graph visualization if necessary.

### Expected Result

Assuming all four log entries fall within the five-minute window:

| Service | Error Count |
|---|---:|
| orders | 1 |
| auth | 1 |

### Explanation

**sum by (service)**

Groups the numerical results by service.

**count_over_time()**

Counts matching log entries over the specified time window.

**{job="app-logs"}**

Selects the application log stream.

**| json**

Extracts JSON fields.

**| level="error"**

Selects only error-level logs.

**[5m]**

Defines the previous five-minute range.

The result is a numerical metric grouped by service.

This demonstrates how log entries can be converted into metrics and displayed as graphs.

### Important Time Range Note

If the query returns no results, verify:

- The application log entries were generated successfully.
- Promtail is running.
- Loki has received the log entries.
- The selected time range includes when the entries were generated.
- The five-minute range contains the matching error entries.

The four sample entries are not guaranteed to remain within a five-minute window if you wait too long before running the query.

---

# 9. Live Tail Test

The assignment requires testing real-time log streaming.

Live Tail allows engineers to observe new log entries as they arrive.

## 9.1 Open Live Tail

1. Open Grafana.
2. Navigate to Explore.
3. Select Loki.
4. Enter:

```logql
{job="app-logs", env="dev"}
```

5. Click the Live button.

Grafana will start displaying incoming log entries in real time.

## 9.2 Generate Two New Log Entries

Open a second terminal window.

Navigate to your Day 63 directory:

```bash
cd day63-loki-logging
```

Append two new log entries:

```bash
echo '{"level":"info","service":"orders","msg":"order shipped","latency_ms":85}' >> logs/app.log
```

```bash
echo '{"level":"error","service":"payments","msg":"payment failed","latency_ms":950}' >> logs/app.log
```

## 9.3 Verify Live Streaming

Return to Grafana Explore.

The new log entries should appear in the Live Tail interface.

This demonstrates the complete logging pipeline:

1. A new event is written to the log file.
2. Promtail detects the new entry.
3. Promtail sends it to Loki.
4. Loki receives and stores the log.
5. Grafana displays the incoming log entry.

This is useful for investigating application errors as they happen.

---

# 10. Troubleshooting Common Problems

## Problem 1 — Grafana Explore Shows No Logs

Possible causes:

- Promtail is not running.
- Loki is not ready.
- The log file is empty.
- The log file path is incorrect.
- The selected time range excludes the log entries.
- The Loki data source is not configured.

Commands to check:

```bash
docker compose ps
```

```bash
docker compose logs --tail=50 promtail
```

```bash
docker compose logs --tail=50 loki
```

```bash
cat logs/app.log
```

Verify that the Promtail path is:

```text
/var/log/demo/*.log
```

And the Docker volume mapping is:

```yaml
- ./logs:/var/log/demo:ro
```

## Problem 2 — Promtail Cannot Connect to Loki

Check the client configuration:

```yaml
clients:
  - url: http://loki:3100/loki/api/v1/push
```

The hostname must be `loki`, which is the Docker Compose service name.

Do not use `localhost:3100` inside Promtail because that would refer to the Promtail container itself.

## Problem 3 — Loki Data Source Does Not Appear in Grafana

Check the provisioning file:

```text
grafana/provisioning/datasources/loki.yml
```

Verify that the Docker Compose volume is:

```yaml
volumes:
  - ./grafana/provisioning:/etc/grafana/provisioning:ro
```

Check Grafana logs:

```bash
docker compose logs grafana
```

## Problem 4 — JSON Query Returns No Results

Check that the application log file contains valid JSON.

Run:

```bash
cat logs/app.log
```

Each log entry should be a separate valid JSON line.

Check that the query uses the correct field names:

```logql
{job="app-logs"} | json | service="orders" | level="error"
```

JSON field names are case-sensitive.

## Problem 5 — count_over_time Returns No Data

Check:

- Whether the log entries are within the selected time range.
- Whether Promtail successfully shipped them.
- Whether the JSON parser works.
- Whether `level="error"` matches the generated logs.

Remember that the metric query counts entries only within the specified range.

## Problem 6 — Duplicate or Old Log Entries

Promtail uses its positions file:

```text
/tmp/positions.yaml
```

It tracks how far it has read into each log file.

Check Promtail's logs and its positions configuration if old entries appear again after restarting.

---

# 11. Submission Written Questions and Answers

## Question 1: Explain how Promtail tracks its reading position in a log file using positions.yaml.

**Answer:**

Promtail uses a positions file to track how much of each monitored log file has already been read.

The file is configured in `promtail-config.yml`:

```yaml
positions:
  filename: /tmp/positions.yaml
```

Promtail records the reading position for each log file.

For example, if Promtail has already read 500 bytes of a log file, it records that position.

When Promtail restarts, it checks the saved position and continues reading from where it previously stopped.

This helps prevent repeatedly processing old log entries and supports continuous log collection.

## Question 2: Compare Loki and Elasticsearch, explaining why Loki is often paired with Prometheus.

**Answer:**

Grafana Loki and Elasticsearch are both used for centralized log management, but they use different indexing architectures.

Loki primarily indexes metadata labels and stores log lines in compressed chunks. Elasticsearch uses a full-text inverted index across fields and words.

Loki is generally lightweight and cost-effective for label-based log searching and works well with object storage.

Elasticsearch is suitable for complex ad-hoc full-text searches, SIEM systems, and heavy analytics, but typically requires more memory, CPU, and disk resources for full-text indexing.

Loki is often paired with Prometheus because both systems use label-based approaches.

Prometheus stores and queries metrics, while Loki stores and queries logs.

Grafana integrates both systems, allowing engineers to correlate numerical metric changes with detailed application log messages.

For example, if Prometheus shows an increase in application errors, Loki can be used to search the corresponding error messages and investigate the cause.

## Question 3: Explain why high-cardinality fields belong in the log body rather than stream labels.

**Answer:**

High-cardinality fields are values that can have a very large number of unique values.

Examples include:

- `user_id`
- `trace_id`
- `order_id`

Using these fields as Loki stream labels can create a large number of unique label combinations and streams.

This increases indexing overhead, resource consumption, and query complexity.

Instead, these fields should remain inside the structured JSON log body.

Example:

```json
{"level":"error","user_id":"12345","trace_id":"abc123","msg":"request failed"}
```

They can be extracted at query time using the JSON parser:

```logql
{job="app-logs"} | json | user_id="12345"
```

This keeps Loki's label cardinality manageable while preserving the ability to search individual log fields.

---

# 12. Interview Questions and Answers

## Question 1: Why do Kubernetes clusters require centralized logging instead of relying on kubectl logs?

**Answer:**

Kubernetes Pods and containers are ephemeral. They can be deleted, restarted, or recreated during deployments and failures.

The `kubectl logs` command is useful for inspecting logs from individual containers, but it is not a complete long-term centralized logging solution.

Centralized logging collects logs from different Pods, containers, and services into one common system.

Advantages include:

- Access to logs from multiple Pods.
- Historical log retention.
- Easier troubleshooting.
- Searching across multiple services.
- Investigating failures after Pods are removed.
- Better visibility into distributed applications.

Therefore, centralized logging is important for maintaining visibility in Kubernetes environments.

## Question 2: How does Grafana Loki differ architecturally from Elasticsearch (ELK)?

**Answer:**

Grafana Loki primarily indexes metadata labels and stores log lines in compressed chunks.

Elasticsearch uses a full-text inverted index across fields and words.

Loki is generally lightweight and suitable for label-based log searches, especially in Kubernetes and Prometheus environments.

Elasticsearch supports more extensive full-text searches and heavy analytics but usually requires more resources for indexing and storing data.

## Question 3: What is the role of Promtail (or Fluent Bit / Grafana Alloy) in a logging pipeline?

**Answer:**

Promtail, Fluent Bit, and Grafana Alloy act as log collection and forwarding agents.

They read logs from applications, containers, or files.

Their responsibilities include:

- Collecting log entries.
- Attaching metadata.
- Processing log data.
- Forwarding logs to centralized logging backends.

In Day 63, Promtail reads `logs/app.log`, attaches `job` and `env` labels, and sends the log entries to Loki.

## Question 4: Why is structured JSON logging preferred over plain-text logging in production microservices?

**Answer:**

Structured JSON logging provides a consistent format containing named fields and values.

For example:

```json
{"level":"error","service":"orders","msg":"database timeout","latency_ms":1250}
```

Each field can be extracted and filtered independently.

This makes it easier to:

- Search logs by service.
- Filter logs by severity.
- Extract latency values.
- Build log-based metrics.
- Automate troubleshooting.
- Analyze logs across microservices.

Plain-text logging does not provide the same consistent field structure.

Therefore, structured JSON logging is preferred for production microservices.

## Question 5: What is the difference between a Loki stream selector and a line filter?

**Answer:**

A stream selector identifies log streams using metadata labels.

Example:

```logql
{job="app-logs"}
```

This selects the application log stream.

A line filter searches the actual contents of the selected log lines.

Example:

```logql
{job="app-logs"} |= "error"
```

This selects only log lines containing the word `error`.

The main difference is that stream selectors filter by labels, while line filters filter by log content.

## Question 6: How do you convert log lines into metrics in LogQL, for example counting 5xx errors per minute?

**Answer:**

LogQL provides metric functions such as `count_over_time()` and `rate()`.

These functions convert matching log entries into numerical measurements.

For example, to count matching error log entries over one minute:

```logql
sum(
  count_over_time(
    {job="app-logs"} |= "error" [1m]
  )
)
```

This counts error-level log lines over the previous minute.

For HTTP 5xx logs, assuming the application has a structured JSON field named `status`, a query could be:

```logql
sum(
  count_over_time(
    {job="app-logs"} | json | status >= 500 [1m]
  )
)
```

The second example assumes that the application emits a numeric `status` field. The actual field name and format depend on the application's logging schema.

The resulting metric can be displayed as a graph in Grafana.

## Question 7: How do you prevent sensitive data (passwords, tokens, PII) from leaking into centralized logs?

**Answer:**

Sensitive information must be protected before application logs are sent to centralized logging systems.

Important practices include:

1. Never log passwords.
2. Never log API keys or access tokens.
3. Never log JWTs or authentication secrets.
4. Mask or redact personally identifiable information.
5. Avoid logging unnecessary request and response bodies.
6. Apply access controls to centralized logging systems.
7. Define appropriate log retention policies.
8. Review application logging practices regularly.
9. Sanitize sensitive fields before shipping logs.

Centralized logging systems may contain information from many applications, so access control and secure log handling are important.

---

# 13. Cleanup, Cost, and Safety

After completing the lab and saving the project files, stop and remove all local containers.

Navigate to your project directory:

```bash
cd day63-loki-logging
```

Run:

```bash
docker compose down -v
```

This command:

- Stops Loki.
- Stops Promtail.
- Stops Grafana.
- Removes the three containers.
- Removes Compose-managed volumes.

It does not delete your local project files or the `logs/app.log` file.

The assignment runs locally using Docker Compose and requires no AWS resources or cloud charges.

## Security Notes

Never log:

- Passwords.
- API keys.
- JWTs.
- Access tokens.
- Personally identifiable information (PII).
- Authentication secrets.

Sensitive information should be redacted or excluded before logs enter the centralized logging pipeline.

---

# 14. Key Takeaways

After completing Day 63, the important concepts learned are:

1. Centralized logging collects application logs from different sources into one location.
2. Loki is a log aggregation system that primarily indexes metadata labels.
3. Promtail reads log files and ships entries to Loki.
4. Grafana provides the interface for exploring and analyzing logs.
5. Structured JSON logging makes logs easier to parse and filter.
6. LogQL is used to search and analyze Loki logs.
7. Stream selectors identify log streams using labels.
8. Line filters search the actual log content.
9. JSON parsers extract structured fields.
10. `count_over_time()` and `rate()` convert log entries into numerical metrics.
11. Label cardinality must be controlled to avoid creating too many Loki streams.
12. Promtail positions help it continue reading log files after restarting.
13. Live Tail allows engineers to monitor incoming log entries in real time.
14. Loki and Prometheus can be integrated through Grafana to correlate logs and metrics.
15. Sensitive information must never be exposed in centralized logs.

---

# 15. Final Conclusion

Day 63 introduces centralized logging using Grafana Loki, Promtail, and Grafana.

The practical lab demonstrates how to deploy a local logging stack using Docker Compose, collect structured JSON application logs, attach metadata labels, and send logs to Loki.

It also introduces LogQL for stream selection, text filtering, JSON parsing, and metric calculations.

The Live Tail exercise demonstrates how newly generated application logs can be collected and displayed in real time.

Finally, the comparison between Loki and Elasticsearch explains why Loki is often used with Prometheus in containerized and Kubernetes environments.

**The main lesson: Metrics tell us what is happening, while logs help us understand why it is happening. Centralized logging makes application troubleshooting faster, easier, and more reliable.**
