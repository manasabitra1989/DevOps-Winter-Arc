# Day 62 — Grafana Dashboards & Visualization

## Assignment: Turning Metrics into Actionable Dashboards

---

# 1. Introduction

Day 62 focuses on Grafana Dashboards and Visualization. The objective is to extend the local Prometheus monitoring stack created in Day 61 by integrating Grafana.

In Day 61, Prometheus was configured to collect and store system metrics from Node Exporter. In Day 62, Grafana is introduced to visualize those metrics through dashboards and panels.

The main objective is to:

- Extend the local Prometheus stack with Grafana.
- Automatically configure Prometheus as a Grafana data source using YAML.
- Create a multi-panel system health dashboard.
- Configure dashboard template variables for dynamic filtering.
- Configure visualization units and thresholds.
- Export the dashboard as JSON for version control.
- Understand dashboard design methodologies such as RED and USE.

This lab runs locally using Docker Compose. No AWS resources or cloud charges are required.

## 2. Architecture of the Monitoring Stack

The Day 62 monitoring architecture contains three main components:

### 2.1 Node Exporter

Node Exporter collects hardware and operating-system metrics from the machine.

Examples include:

- CPU usage and CPU time.
- Total system memory.
- Available memory.
- Disk-related metrics.
- System-level statistics.

Node Exporter exposes these metrics through its HTTP metrics endpoint, usually on port `9100`.

### 2.2 Prometheus

Prometheus is an open-source monitoring and time-series database.

Its responsibilities include:

- Scraping metrics from Node Exporter.
- Collecting its own application metrics.
- Storing metrics as time-series data.
- Allowing users to query metrics through PromQL.
- Providing metric data to Grafana.

Prometheus uses a pull-based monitoring approach. It periodically requests metrics from configured targets.

### 2.3 Grafana

Grafana is an open-source visualization and monitoring platform.

Its responsibilities include:

- Connecting to data sources such as Prometheus.
- Querying metrics using PromQL.
- Displaying metrics through dashboards and panels.
- Providing different visualization types.
- Supporting variables and dynamic filtering.
- Configuring thresholds to identify abnormal conditions.

Grafana does not replace Prometheus as the time-series database. Prometheus stores the metrics, while Grafana queries and visualizes them.

### 2.4 Overall Architecture

The monitoring data flow is:

1. Node Exporter collects system metrics.
2. Prometheus scrapes metrics from Node Exporter.
3. Prometheus stores the collected time-series data.
4. Grafana connects to Prometheus.
5. Grafana executes PromQL queries.
6. Grafana displays the results through dashboards and panels.

---

# 3. Important Concepts to Learn

## 3.1 Grafana Architecture

Grafana uses several important components to create monitoring dashboards.

### Data Sources

A data source is the system from which Grafana retrieves information.

Examples include:

- Prometheus
- InfluxDB
- Elasticsearch
- PostgreSQL

In Day 62, Prometheus is configured as the default Grafana data source.

### Dashboards

A dashboard is a collection of visualizations arranged on a single screen.

It allows engineers to monitor multiple metrics from one place.

For example, a system health dashboard can display CPU usage, memory availability, target status, and Prometheus request metrics.

### Panels

A panel is an individual visualization inside a dashboard.

Each panel has its own:

- Query
- Visualization type
- Title
- Units
- Thresholds
- Display settings

For example, the CPU Usage panel uses a PromQL query to calculate CPU utilization and displays the result as a time-series graph.

### Queries

Queries retrieve the required metrics from a data source.

Grafana uses PromQL when Prometheus is selected as the data source.

Example:

```promql
up
```

This query retrieves the scrape status of Prometheus targets.

### Transformations

Transformations allow Grafana to modify or organize query results before displaying them.

Examples include:

- Filtering fields.
- Renaming fields.
- Joining data.
- Organizing columns.
- Calculating additional values.

Transformations are useful when raw query results need to be adjusted for a dashboard.

## 3.2 Provisioning as Code

Provisioning as code means defining Grafana configuration through files rather than configuring everything manually through the user interface.

Grafana supports provisioning of data sources and dashboards.

For example, a Prometheus data source can be defined using YAML.

Advantages include:

1. **Consistency:** The same configuration can be used across multiple environments.
2. **Reproducibility:** Configuration can be recreated after a server or cluster rebuild.
3. **Version control:** Configuration files can be stored in Git.
4. **Automation:** Grafana can load configuration automatically when it starts.
5. **Reduced manual errors:** Engineers do not need to repeat the same manual configuration.
6. **GitOps compatibility:** Monitoring configuration can be managed alongside infrastructure and application configuration.

In Day 62, Prometheus is automatically configured as the default Grafana data source using a YAML provisioning file.

The dashboard is exported as JSON so that its configuration can also be stored in Git.

## 3.3 Choosing the Right Visualization

Grafana supports different visualization types. Choosing the correct one makes monitoring easier.

### Time Series

A Time Series panel displays how a metric changes over time.

Examples:

- CPU usage over time.
- Memory utilization over time.
- Network traffic over time.
- Request rate over time.

It is useful for identifying trends, sudden increases, and unusual behavior.

### Stat

A Stat panel displays a single important value.

Examples:

- Target status.
- Total requests.
- Current CPU utilization.
- Number of running services.

In Day 62, the Target Status panel uses a Stat visualization to display UP or DOWN.

### Gauge

A Gauge panel displays a numerical value within a defined range.

Examples:

- Available memory percentage.
- CPU utilization percentage.
- Disk usage percentage.

It is useful when an engineer needs to understand how close a metric is to a critical threshold.

### Bar Gauge

A Bar Gauge displays values using horizontal or vertical bars.

It is useful for comparing multiple values, such as memory usage across different servers.

### Table

A Table panel displays query results in rows and columns.

It is useful for displaying detailed information such as:

- Instance names.
- Target statuses.
- CPU values.
- Memory values.
- Application information.

## 3.4 Dashboard Template Variables

Template variables make Grafana dashboards dynamic.

Instead of creating separate dashboards for different servers, engineers can create one dashboard and use variables to filter its panels.

For example:

```text
$instance
```

The `$instance` variable allows the user to select a specific Prometheus instance from a dropdown.

The assignment uses the following query:

```promql
label_values(up, instance)
```

Explanation:

- `up` is a Prometheus metric that represents target scrape status.
- `instance` is a label identifying a monitored target.
- `label_values()` retrieves available values for the selected label.

The resulting dropdown can contain instances such as:

```text
localhost:9090
node-exporter:9100
```

The exact values depend on the Prometheus target configuration.

When a user selects an instance, panels using `$instance` filter their queries to that instance.

Another commonly used variable is:

```text
$job
```

It can be used to filter monitoring data by Prometheus job.

Variables are particularly useful in environments with multiple servers, services, containers, or Kubernetes Pods.

## 3.5 Thresholds, Units, and Legends

These settings make dashboard information easier to understand.

### Units

Units define how Grafana displays numerical values.

Examples:

- CPU usage: Percent (0-100).
- Memory: Bytes or Percent (0-100).
- Network traffic: Bytes per second.
- Request rate: Requests per second.

Without appropriate units, a numerical value may be difficult to interpret.

### Thresholds

Thresholds define important boundaries for a metric.

For example, the Day 62 memory panel uses:

- Normal: Above 25%.
- Warning: At or below 25%.
- Critical: At or below 10%.

Thresholds help engineers identify problems without manually interpreting every value.

### Legends

Legends identify the individual series displayed in a graph.

For example, a CPU graph can display separate series for different instances.

Clear legends make dashboards easier to read, especially when multiple metrics are displayed together.

## 3.6 Dashboard Design Methodologies

Two important dashboard design methodologies are RED and USE.

### RED Method

RED stands for:

- Rate
- Errors
- Duration

It is mainly used for monitoring microservices, APIs, and ingress systems.

**Rate:** Number of requests handled per second.

**Errors:** Number of failed requests per second.

**Duration:** Time required to complete requests, commonly measured using latency percentiles such as p95 and p99.

Example:

For an API service:

- Rate: 500 requests per second.
- Errors: 10 failed requests per second.
- Duration: 95% of requests complete within 200 milliseconds.

RED helps engineers understand whether a service is performing well for its users.

### USE Method

USE stands for:

- Utilization
- Saturation
- Errors

It is mainly used for monitoring infrastructure resources such as nodes, CPUs, memory, and disks.

**Utilization:** Percentage of a resource currently being used.

**Saturation:** Amount of work waiting because a resource is busy or overloaded.

**Errors:** Number of hardware or operating-system errors.

Example:

For a server:

- Utilization: CPU usage is 80%.
- Saturation: The CPU run queue is growing.
- Errors: Disk read errors are occurring.

USE helps engineers identify whether infrastructure resources are overloaded or experiencing problems.

### Difference Between RED and USE

| RED | USE |
|---|---|
| Rate | Utilization |
| Errors | Saturation |
| Duration | Errors |
| Focuses on services and APIs | Focuses on infrastructure resources |
| Helps understand service performance | Helps understand resource health |

**Important:** RED focuses on service performance, while USE focuses on infrastructure resource health.

---

# 4. Practical Lab — Auto-Provisioned Prometheus and Grafana Stack

## 4.1 Prerequisites

The following tools are required:

- Docker
- Docker Compose
- Prometheus
- Node Exporter
- Grafana

The Day 62 lab reuses the Prometheus configuration from Day 61.

## 4.2 Create the Project Directory

Create a separate folder for Day 62:

```bash
mkdir -p day62-grafana-dashboards/grafana/provisioning/datasources
cd day62-grafana-dashboards
```

The required directory structure is:

```text
day62-grafana-dashboards/
├── docker-compose.yml
├── prometheus.yml
└── grafana/
    └── provisioning/
        └── datasources/
            └── prometheus.yml
```

The folder contains:

- `docker-compose.yml`: Defines all three containers.
- `prometheus.yml`: Defines Prometheus scrape configuration.
- `grafana/provisioning/datasources/prometheus.yml`: Automatically configures Prometheus as a Grafana data source.

## 4.3 Create prometheus.yml

Create the Prometheus configuration file:

```bash
nano prometheus.yml
```

Add the following configuration:

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: "prometheus"
    static_configs:
      - targets: ["localhost:9090"]

  - job_name: "node-exporter"
    static_configs:
      - targets: ["node-exporter:9100"]
```

Save the file.

### Explanation

**global:**

Defines default Prometheus configuration.

**scrape_interval: 15s**

Prometheus collects metrics every 15 seconds.

**evaluation_interval: 15s**

Prometheus evaluates configured rules every 15 seconds.

**scrape_configs:**

Defines the targets from which Prometheus collects metrics.

**job_name: prometheus**

Identifies the Prometheus monitoring job.

**localhost:9090**

Prometheus scrapes its own metrics endpoint.

**job_name: node-exporter**

Identifies the Node Exporter monitoring job.

**node-exporter:9100**

Prometheus scrapes Node Exporter using its Docker Compose service name.

## 4.4 Configure Grafana Data Source Provisioning

Create the data source configuration:

```bash
nano grafana/provisioning/datasources/prometheus.yml
```

Add:

```yaml
apiVersion: 1

datasources:
  - name: Prometheus
    type: prometheus
    access: proxy
    url: http://prometheus:9090
    isDefault: true
    editable: false
```

### Explanation

| Configuration | Purpose |
|---|---|
| `apiVersion: 1` | Defines the provisioning configuration format. |
| `name: Prometheus` | Sets the data source name. |
| `type: prometheus` | Defines the data source type. |
| `access: proxy` | Grafana's server connects to Prometheus. |
| `url` | Defines the Prometheus service endpoint. |
| `isDefault: true` | Makes Prometheus the default data source. |
| `editable: false` | Prevents editing this provisioned data source through the UI. |

The URL is:

```text
http://prometheus:9090
```

The service name `prometheus` is used because Grafana and Prometheus run in the same Docker Compose network.

Using `localhost:9090` inside Grafana would refer to the Grafana container itself, not the Prometheus container.

## 4.5 Create docker-compose.yml

Create the Docker Compose configuration:

```bash
nano docker-compose.yml
```

Add:

```yaml
services:
  prometheus:
    image: prom/prometheus:v2.54.1
    container_name: day62-prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro

  node-exporter:
    image: prom/node-exporter:v1.8.2
    container_name: day62-node-exporter
    ports:
      - "9100:9100"

  grafana:
    image: grafana/grafana:11.2.2
    container_name: day62-grafana
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_USER=admin
      - GF_SECURITY_ADMIN_PASSWORD=admin
    volumes:
      - ./grafana/provisioning:/etc/grafana/provisioning:ro
```

### Explanation

**services:**

Defines the containers that Docker Compose should run.

**prometheus:**

Runs the Prometheus monitoring server.

**node-exporter:**

Runs Node Exporter to expose system-level metrics.

**grafana:**

Runs the Grafana visualization platform.

**image:**

Specifies the Docker image and version.

**container_name:**

Defines a readable container name.

**ports:**

Maps container ports to host machine ports.

The port mappings are:

| Service | Host port | Container port |
|---|---:|---:|
| Prometheus | 9090 | 9090 |
| Node Exporter | 9100 | 9100 |
| Grafana | 3000 | 3000 |

**volumes:**

Mounts configuration files from the local machine into the containers.

**environment:**

Defines Grafana administrator credentials for the local lab.

The lab uses:

```text
Username: admin
Password: admin
```

These default credentials are only for a disposable local lab. Never use default passwords in production or commit real credentials and API tokens to Git.

## 4.6 Start the Monitoring Stack

Run:

```bash
docker compose up -d
```

The `-d` option runs containers in detached mode.

Check the containers:

```bash
docker compose ps
```

Check logs:

```bash
docker compose logs --tail=50
```

Check individual service logs:

```bash
docker compose logs prometheus
docker compose logs node-exporter
docker compose logs grafana
```

All three services should be running.

## 4.7 Access the Applications

Open the following URLs:

| Application | URL |
|---|---|
| Prometheus | http://localhost:9090 |
| Node Exporter | http://localhost:9100/metrics |
| Grafana | http://localhost:3000 |

Log in to Grafana using:

```text
Username: admin
Password: admin
```

If Grafana requests a password change, set a new local lab password.

## 4.8 Verify the Prometheus Data Source

In Grafana:

1. Open Connections.
2. Select Data sources.
3. Find the Prometheus data source.
4. Verify that it is already provisioned.
5. Verify that it is marked as the default data source.
6. Open it and use Save & Test if available.

The configured URL should be:

```text
http://prometheus:9090
```

The data source is automatically created because the provisioning YAML file is mounted into Grafana.

---

# 5. Build and Export the System Health Dashboard

## 5.1 Create a New Dashboard

In Grafana:

1. Open Dashboards.
2. Click New.
3. Select New dashboard.
4. Click Add visualization if required.
5. Select Prometheus as the data source.
6. Create and save the dashboard.

Dashboard title:

```text
Local Node Health (Day 62)
```

The dashboard will contain four panels:

1. Target Status
2. CPU Usage %
3. Available Memory
4. Prometheus Scrape Rate

## 5.2 Create the Instance Template Variable

The assignment requires a dashboard variable named:

```text
instance
```

This variable allows the dashboard to filter metrics by instance.

### Configuration

1. Open Dashboard settings.
2. Select Variables.
3. Click Add variable.
4. Select Query as the variable type.
5. Configure the following values:

| Setting | Value |
|---|---|
| Name | `instance` |
| Type | Query |
| Data source | Prometheus |
| Query type | Classic query |
| Query | `label_values(up, instance)` |
| Refresh | On Dashboard Load |

Query:

```promql
label_values(up, instance)
```

Run the query and verify the preview of values.

Possible results:

```text
localhost:9090
node-exporter:9100
```

Click Apply and save the dashboard.

### How the Variable Works

The variable retrieves the available instance labels from Prometheus.

When a user selects an instance from the dropdown, Grafana substitutes `$instance` in the queries of the panels that use that variable.

For example:

```promql
up{instance="$instance"}
```

If the selected instance is `node-exporter:9100`, Grafana evaluates the query for that instance.

---

# 6. Create the Four Dashboard Panels

## Panel 1 — Target Status

### Objective

Display whether the selected Prometheus target is UP or DOWN.

### Visualization

Stat panel.

### PromQL Query

```promql
up{instance="$instance"}
```

### Panel Title

```text
Target Status
```

### Value Mappings

Configure the following value mappings:

| Value | Display text | Color |
|---|---|---|
| 1 | UP | Green |
| 0 | DOWN | Red |

### Explanation

The `up` metric is automatically generated by Prometheus for each scrape target.

- `1` means the target was successfully scraped.
- `0` means the scrape failed.

The instance filter ensures that the panel displays the status of the selected target.

A Stat visualization is appropriate because the panel needs to show one important current status.

## Panel 2 — CPU Usage %

### Objective

Display CPU utilization over time.

### Visualization

Time Series panel.

### PromQL Query

```promql
100 - (avg by (instance)
  (rate(node_cpu_seconds_total{mode="idle", instance="$instance"}[1m])) * 100)
```

### Panel Title

```text
CPU Usage %
```

### Unit

```text
Percent (0-100)
```

### Axis Range

```text
Minimum: 0
Maximum: 100
```

### Explanation of the Query

**node_cpu_seconds_total**

This is a Prometheus counter provided by Node Exporter. It measures the amount of CPU time spent in different CPU modes.

**mode="idle"**

Selects CPU time spent in the idle state.

**rate(...[1m])**

Calculates the average per-second increase of the counter over the previous one minute.

**avg by (instance)**

Groups the result by instance.

**Multiply by 100**

Converts the idle proportion into a percentage.

**100 - idle percentage**

Calculates CPU usage percentage.

Example:

If CPU idle time is 70%, then:

```text
CPU Usage = 100 - 70
          = 30%
```

The result is a CPU usage percentage displayed as a time-series graph.

The Time Series visualization is appropriate because CPU usage changes continuously over time.

## Panel 3 — Available Memory

### Objective

Display the percentage of available system memory.

### Visualization

Gauge panel.

### PromQL Query

```promql
node_memory_MemAvailable_bytes{instance="$instance"} /
node_memory_MemTotal_bytes{instance="$instance"} * 100
```

### Panel Title

```text
Available Memory
```

### Unit

```text
Percent (0-100)
```

### Gauge Range

```text
Minimum: 0
Maximum: 100
```

### Thresholds

| Threshold | Value | Meaning |
|---|---:|---|
| Normal | Above 25% | Sufficient available memory |
| Warning | 25% | Low available memory |
| Critical | 10% | Very low available memory |

Configure the Gauge threshold steps so that lower available-memory values indicate warning and critical conditions.

### Explanation of the Query

**node_memory_MemAvailable_bytes**

Reports the amount of memory available for new applications without swapping.

**node_memory_MemTotal_bytes**

Reports the total system memory.

The calculation is:

```text
Available Memory Percentage =
(MemAvailable / MemTotal) × 100
```

Example:

If the system has 8 GB of total memory and 4 GB of available memory:

```text
(4 / 8) × 100 = 50%
```

The Gauge panel displays 50%.

The Gauge visualization is appropriate because it shows a value within a defined range and makes thresholds easy to understand.

## Panel 4 — Prometheus Scrape Rate

### Objective

Display the rate of requests handled by the Prometheus HTTP metrics endpoint.

### Visualization

Time Series panel.

### PromQL Query

```promql
rate(promhttp_metric_handler_requests_total[5m])
```

### Panel Title

```text
Prometheus Scrape Rate
```

### Explanation of the Query

**promhttp_metric_handler_requests_total**

This is a counter that tracks requests handled by the Prometheus HTTP metrics handler.

**[5m]**

Selects the previous five minutes of samples.

**rate()**

Calculates the average per-second increase of the counter.

The result represents the average request rate over the selected time window.

This metric can be low or temporarily empty when there have been very few requests. A low value alone does not mean Prometheus is broken.

The Time Series visualization is appropriate because it shows how the request rate changes over time.

---

# 7. Save and Test the Dashboard

After creating all four panels:

1. Click Apply on each panel.
2. Return to the dashboard.
3. Arrange the panels as required.
4. Save the dashboard.
5. Confirm the dashboard title is:

```text
Local Node Health (Day 62)
```

Check that all four panels display their expected data.

## 7.1 Test the Instance Variable

At the top of the dashboard:

1. Find the instance dropdown.
2. Select `node-exporter:9100`.
3. Observe the panels that use `$instance`.
4. Select another available instance if required.
5. Confirm that the filtered panels update.

The first three panel queries explicitly use `$instance`.

The fourth panel uses the assignment's specified query without an instance filter.

### Troubleshooting Variable Filtering

If a query works with a hardcoded instance but not with `$instance`, check:

- Whether the variable is named exactly `instance`.
- Whether the variable query is `label_values(up, instance)`.
- Whether the selected dropdown value matches the metric's instance label.
- Whether the variable has an unnecessary Regex transformation.
- Whether the dashboard has been saved after applying the variable.

For example, if the hardcoded query works with:

```promql
instance="node-exporter:9100"
```

but the variable query does not, verify the actual value selected in the Grafana dropdown.

For multi-value or All-enabled variables, regex interpolation can be used:

```promql
instance=~"${instance:regex}"
```

For the assignment's normal single-value configuration, use the specified query with:

```promql
instance="$instance"
```

---

# 8. Export the Dashboard as JSON

The assignment requires exporting the dashboard as a JSON file for version control.

### Steps

1. Open the saved dashboard.
2. Open Dashboard settings.
3. Select JSON Model.
4. Copy or download the dashboard JSON, depending on the available Grafana interface.
5. Save the exported file in the main Day 62 project directory.

Required filename:

```text
dashboard-node-health.json
```

Final project structure:

```text
day62-grafana-dashboards/
├── docker-compose.yml
├── prometheus.yml
├── dashboard-node-health.json
└── grafana/
    └── provisioning/
        └── datasources/
            └── prometheus.yml
```

### Why Export the Dashboard?

The JSON file stores the dashboard definition, including:

- Dashboard title.
- Panel configurations.
- Prometheus queries.
- Visualization types.
- Dashboard variables.
- Panel display settings.

It can be stored in Git and reused when rebuilding the monitoring environment.

This is an important part of infrastructure and monitoring configuration management.

---

# 9. Written Assignment Questions and Answers

## Question 1: Why should data sources and dashboards be provisioned as code rather than configured manually?

**Answer:**

Provisioning as code means defining Grafana data sources and dashboards through configuration files such as YAML and JSON instead of creating everything manually through the Grafana user interface.

It provides several advantages:

1. **Consistency:** The same configuration can be deployed across development, testing, and production environments.
2. **Reproducibility:** Dashboards and data sources can be recreated after a server or cluster rebuild.
3. **Version Control:** Configuration files can be stored in Git, allowing engineers to track changes and restore previous versions.
4. **Automation:** Grafana can automatically load data sources and dashboards when it starts.
5. **Reduced Human Error:** It avoids repetitive manual configuration and inconsistent settings.
6. **GitOps Compatibility:** Monitoring configuration can be managed alongside application and infrastructure configuration.

In Day 62, Prometheus is automatically configured as the default Grafana data source through a YAML provisioning file, while the dashboard is exported as JSON.

## Question 2: Explain the difference between RED and USE methods with one example for each.

**Answer:**

### RED Method

RED stands for Rate, Errors, and Duration.

It is primarily used to monitor services, APIs, microservices, and ingress systems.

Example:

For an API service, we monitor:

- Rate: 500 requests per second.
- Errors: 10 failed requests per second.
- Duration: 95% of requests complete within 200 milliseconds.

This helps determine whether the service is performing well for its users.

### USE Method

USE stands for Utilization, Saturation, and Errors.

It is primarily used to monitor infrastructure resources such as CPUs, memory, disks, and nodes.

Example:

For a server, we monitor:

- Utilization: CPU usage is 80%.
- Saturation: The number of processes waiting for CPU time is increasing.
- Errors: Disk read errors are occurring.

This helps identify whether infrastructure resources are overloaded or experiencing problems.

**Conclusion:** RED focuses on service performance, while USE focuses on infrastructure resource health.

---

# 10. Interview Questions and Answers

## Question 1: How does Grafana interact with Prometheus? Does Grafana store its own time-series metrics?

**Answer:**

Grafana connects to Prometheus as a data source and sends PromQL queries to retrieve metrics.

Prometheus collects and stores time-series metrics, while Grafana retrieves those metrics and visualizes them through dashboards and panels.

Grafana does not act as the Prometheus time-series database. It is primarily used for querying, visualizing, and monitoring data from connected data sources.

## Question 2: What is the difference between the RED method and the USE method for dashboard design?

**Answer:**

The RED method stands for Rate, Errors, and Duration. It focuses on monitoring application services, APIs, and microservices.

The USE method stands for Utilization, Saturation, and Errors. It focuses on monitoring infrastructure resources such as CPU, memory, disks, and nodes.

RED helps engineers understand service performance, while USE helps engineers identify resource utilization and infrastructure bottlenecks.

## Question 3: Why is dashboard and data source provisioning as code important in Kubernetes and GitOps environments?

**Answer:**

Provisioning as code allows monitoring configurations to be defined through files and managed through version control.

In Kubernetes and GitOps environments, infrastructure and application configurations are frequently recreated or redeployed.

If dashboards and data sources are configured manually, engineers may need to recreate them after rebuilding an environment.

Provisioning as code makes monitoring configuration:

- Repeatable.
- Automated.
- Version-controlled.
- Consistent across environments.
- Easier to maintain.

It also allows monitoring configurations to be managed alongside other infrastructure resources.

## Question 4: How do Grafana template variables work, and why are they essential for multi-cluster or multi-service dashboards?

**Answer:**

Grafana template variables are dynamic values that can be used inside dashboard queries.

For example:

```promql
label_values(up, instance)
```

This query retrieves the available instance labels from Prometheus.

The variable can be used inside a panel query:

```promql
up{instance="$instance"}
```

When a user selects an instance from the dashboard dropdown, Grafana substitutes the variable with the selected value.

Template variables are useful because engineers can create one reusable dashboard instead of creating separate dashboards for every server, service, or Kubernetes Pod.

They make dashboards easier to manage in environments with multiple instances or services.

## Question 5: When would you use a Time Series panel versus a Stat or Gauge panel?

**Answer:**

The visualization depends on the information that needs to be monitored.

**Time Series Panel:**

Used to display how metrics change over time.

Example: CPU usage over the previous 15 minutes.

**Stat Panel:**

Used to display one important numerical or status value.

Example: Showing whether a Prometheus target is UP or DOWN.

**Gauge Panel:**

Used to display a value within a defined range.

Example: Displaying available memory percentage with warning and critical thresholds.

The correct visualization makes dashboards easier to understand and helps engineers identify problems faster.

## Question 6: How do you prevent slow Grafana dashboards when querying high-volume Prometheus metrics?

**Answer:**

Grafana dashboard performance can be improved by optimizing PromQL queries and reducing unnecessary data processing.

Important techniques include:

1. Use efficient PromQL queries.
2. Avoid unnecessarily large time ranges.
3. Filter metrics using appropriate labels.
4. Avoid queries that return excessive high-cardinality data.
5. Reduce unnecessary panels and repeated expensive queries.
6. Use recording rules for frequently calculated expressions.
7. Use suitable dashboard refresh intervals.

These techniques reduce the amount of data that needs to be processed and improve dashboard response time.

## Question 7: What is the role of recording rules in Prometheus when powering frequently viewed Grafana dashboards?

**Answer:**

Recording rules allow Prometheus to periodically evaluate frequently used PromQL expressions and store their results as new time-series metrics.

Instead of repeatedly calculating an expensive query whenever Grafana refreshes a dashboard, Grafana can query the precomputed metric.

Advantages include:

- Faster dashboard queries.
- Reduced repeated computation.
- Better performance for frequently viewed dashboards.
- Reuse of calculated metrics across multiple dashboards.

Recording rules are especially useful when dashboards contain complex or frequently executed PromQL expressions.

---

# 11. Cleanup, Cost, and Safety

After completing the lab and saving the required project files, stop and remove the containers.

Run:

```bash
docker compose down -v
```

This command:

- Stops the running containers.
- Removes the containers.
- Removes Compose-managed volumes.

It does not delete the local YAML and JSON project files.

The Day 62 lab runs locally using Docker Compose and does not require AWS resources or create AWS cloud charges.

### Security Notes

The lab uses:

```text
Username: admin
Password: admin
```

These credentials are strictly for disposable local labs.

Never:

- Use default passwords in production.
- Commit real Grafana credentials to Git.
- Commit API tokens or other secrets to Git.
- Expose an unsecured Grafana instance to the public internet.

Use secure credentials and appropriate access controls in real environments.

---

# 12. Key Takeaways

After completing Day 62, the important concepts learned are:

1. Grafana is used to visualize monitoring data from data sources such as Prometheus.
2. Prometheus collects and stores time-series metrics.
3. Node Exporter exposes system-level metrics.
4. Grafana data sources can be provisioned automatically using YAML.
5. Dashboards contain panels that visualize monitoring metrics.
6. Time Series, Stat, Gauge, Bar Gauge, and Table panels serve different monitoring purposes.
7. PromQL is used to retrieve and calculate Prometheus metrics.
8. Template variables make dashboards dynamic and reusable.
9. Thresholds and units make abnormal conditions easier to identify.
10. RED is used for monitoring service performance.
11. USE is used for monitoring infrastructure resources.
12. Dashboard JSON can be exported and stored in Git for version control.
13. Provisioning as code makes monitoring configurations repeatable and suitable for automation.

## Final Conclusion

Day 62 extends the Prometheus monitoring stack by integrating Grafana for visualization.

The lab demonstrates how to automatically provision Prometheus as a Grafana data source, create a system health dashboard with four panels, use template variables for dynamic filtering, configure thresholds, and export the dashboard as JSON.

It also introduces important observability practices such as RED and USE dashboard design methodologies.

**The main lesson:** Collecting metrics is only one part of monitoring. Visualizing those metrics clearly and making them actionable helps engineers diagnose problems faster and maintain healthier systems.
