# Day 66 — SLIs, SLOs, Error Budgets & Burn-Rate Alerting

## Assignment: Reliability Targets, Recording Rules & SRE Alerting

---

# 1. Introduction

Day 66 focuses on Service Level Indicators (SLIs), Service Level Objectives (SLOs), Service Level Agreements (SLAs), Error Budgets, and Burn-Rate Alerting.

In previous assignments, we learned how to monitor infrastructure, collect metrics, visualize dashboards, manage alerts, and trace requests across distributed services.

However, monitoring whether a service is running is not enough.

A service may be running but still provide a poor user experience because of:

- High response latency.
- Failed HTTP requests.
- Slow database queries.
- Payment failures.
- Frequent application errors.
- Poor service availability.

For example, an e-commerce API may be running successfully, but 10% of its customer requests might be failing.

Traditional monitoring can show that the server is UP, but reliability engineering asks a more important question:

**Is the service meeting the reliability expectations of its users?**

This is where SLIs, SLOs, and Error Budgets become important.

Day 66 introduces the concept of measuring service reliability against defined targets and automatically alerting when reliability deteriorates.

## Objectives

In this assignment, we will:

- Understand SLI, SLO, and SLA.
- Understand Error Budgets and Burn Rates.
- Learn how reliability targets are calculated.
- Understand Prometheus Recording Rules.
- Learn Multi-Window, Multi-Burn-Rate Alerting.
- Configure Prometheus SLI recording rules.
- Calculate HTTP error ratios and availability.
- Configure a burn-rate alert.
- Generate healthy HTTP requests.
- Simulate HTTP errors.
- Observe the alert lifecycle.
- Perform a recovery test.
- Understand how SRE teams balance reliability and feature development.

The practical lab uses a local Docker Compose stack.

**No AWS resources or cloud charges are required.**

---

# 2. Understanding Site Reliability Engineering (SRE)

## 2.1 What Is SRE?

Site Reliability Engineering (SRE) is an engineering discipline that applies software engineering principles to infrastructure and operations.

The main objective is to build reliable, scalable, and maintainable systems.

SRE teams focus on:

- Service availability.
- Application reliability.
- Performance.
- Incident management.
- Monitoring and alerting.
- Automation.
- Capacity planning.
- Reducing operational work.

Instead of simply trying to keep systems running, SRE focuses on measuring and improving service reliability.

## 2.2 Why Is Reliability Important?

Consider an e-commerce website.

Customers expect to:

- Open the website.
- Search for products.
- Add products to their cart.
- Complete payments.
- Receive order confirmations.

If the website is unavailable or frequently returns errors, customers may leave and purchase from competitors.

Reliability directly affects:

- Customer satisfaction.
- Revenue.
- Business reputation.
- Customer retention.
- Operational costs.

SRE provides a structured way to measure and manage reliability.

---

# 3. SLI — Service Level Indicator

## 3.1 What Is an SLI?

SLI stands for Service Level Indicator.

An SLI is a quantitative measurement of service quality.

It tells us how well a service is performing from the user's perspective.

In simple words:

**SLI answers: How good is the service currently performing?**

Examples of SLIs include:

- HTTP request success percentage.
- API response latency.
- Successful payment percentage.
- Database query success rate.
- Percentage of requests completed within 300 milliseconds.
- Service availability.

## 3.2 Example of an Availability SLI

Imagine an e-commerce API receives 1,000 HTTP requests.

Out of these:

- 990 requests return successful responses.
- 10 requests fail.

The availability SLI is:

\[
SLI = \frac{Successful\ Requests}{Total\ Requests}
\]

\[
SLI = \frac{990}{1000}
\]

\[
SLI = 0.99 = 99\%
\]

Therefore, the service availability SLI is 99%.

## 3.3 Latency SLI Example

SLIs do not only measure availability.

They can also measure performance.

Suppose an API receives 1,000 requests, and 950 complete within 300 milliseconds.

Then:

\[
SLI = \frac{950}{1000}\times100
\]

\[
SLI = 95\%
\]

This means 95% of requests meet the 300-millisecond latency requirement.

## 3.4 Types of SLIs

| SLI Type | What It Measures | Example |
|---|---|---|
| Availability | Successful request percentage | 99.9% successful requests |
| Latency | Request response time | 95% under 300 ms |
| Error Rate | Percentage of failed requests | Less than 1% errors |
| Throughput | Number of requests processed | 1,000 requests per second |
| Durability | Data successfully retained | Successful data storage percentage |

For Day 66, we will focus on HTTP availability.

The PDF defines successful requests as HTTP 2xx responses.

---

# 4. SLO — Service Level Objective

## 4.1 What Is an SLO?

SLO stands for Service Level Objective.

An SLO is an internal reliability target defined for an SLI over a specific measurement period.

In simple words:

**SLO answers: How reliable should the service be?**

Example:

A company defines an SLO of:

```text
99.9% API availability over 30 days
```

This means the service should successfully handle at least 99.9% of eligible requests during the rolling 30-day measurement window.

## 4.2 SLO Examples

| Service | SLO |
|---|---|
| Internal dashboard | 99.0% availability |
| Customer-facing website | 99.9% availability |
| E-commerce checkout | 99.95% availability |
| Payment processing platform | 99.99% availability |

Different services can have different reliability requirements.

A payment platform may require a higher reliability target than an internal development dashboard because payment failures directly affect customers and revenue.

## 4.3 Why Are SLOs Important?

SLOs provide measurable reliability goals.

They help teams:

- Understand expected service quality.
- Measure actual performance.
- Identify reliability problems.
- Make release decisions.
- Prioritize reliability improvements.
- Balance product development and system stability.

Without an SLO, teams may have no clear agreement about what level of reliability is acceptable.

---

# 5. SLA — Service Level Agreement

## 5.1 What Is an SLA?

SLA stands for Service Level Agreement.

An SLA is an external agreement between a service provider and a customer.

It defines the service quality the provider commits to delivering.

It may include:

- Availability commitments.
- Support response times.
- Service performance requirements.
- Compensation or service credits for breaches.

Example:

A cloud provider promises customers 99.5% monthly availability.

If the provider fails to meet the agreement, customers may become eligible for service credits.

## 5.2 Difference Between SLI, SLO, and SLA

| Concept | Full Form | Meaning |
|---|---|---|
| SLI | Service Level Indicator | What we measure |
| SLO | Service Level Objective | Our internal reliability target |
| SLA | Service Level Agreement | External contractual commitment |

### Easy Way to Remember

- SLI = Measurement.
- SLO = Target.
- SLA = Contract.

## 5.3 E-Commerce API Example

Consider an online shopping application.

**SLI:**

The percentage of successful API requests.

Example:

99.8% of eligible HTTP requests return successful 2xx responses.

**SLO:**

The engineering team's internal reliability target.

Example:

Maintain 99.9% successful API requests over a rolling 30-day period.

**SLA:**

The external customer commitment.

Example:

The company promises customers 99.5% monthly availability and provides service credits if it fails to meet the agreement.

The internal SLO is stricter than the external SLA, providing a safety margin.

---

# 6. Error Budget

## 6.1 What Is an Error Budget?

An Error Budget is the amount of unreliability a service is allowed before violating its SLO.

It represents the acceptable amount of failure within the measurement period.

The formula is:

\[
Error\ Budget = 100\% - SLO
\]

For example, if the SLO is 99%:

\[
Error\ Budget = 100\%-99\%
\]

\[
Error\ Budget = 1\%
\]

This means the service is allowed to have up to 1% unsuccessful eligible requests during the measurement period.

## 6.2 Error Budget Examples

| SLO | Error Budget |
|---|---:|
| 99.0% | 1.0% |
| 99.5% | 0.5% |
| 99.9% | 0.1% |
| 99.95% | 0.05% |
| 99.99% | 0.01% |

The higher the SLO, the smaller the error budget.

## 6.3 Error Budget and Feature Development

One of the most important SRE concepts is balancing reliability and development speed.

There are two competing priorities:

**Product Development Team**

Wants to:

- Release new features.
- Deploy updates frequently.
- Experiment with new functionality.
- Improve the product.

**Operations and Reliability Team**

Wants to:

- Maintain availability.
- Prevent incidents.
- Reduce failures.
- Improve system stability.

Error Budgets help resolve this conflict.

### When the Error Budget Is Healthy

If the service is meeting its reliability target and has sufficient error budget:

- Teams can continue releasing features.
- Engineers can experiment.
- Normal deployment activity can continue.
- Reliability should still be monitored.

### When the Error Budget Is Being Consumed Quickly

If the service starts experiencing frequent failures:

- Investigate the root cause.
- Review recent deployments.
- Improve testing.
- Monitor error rates.
- Reduce unnecessary release risk.

### When the Error Budget Is Exhausted

If the error budget is exhausted:

- Prioritize reliability improvements.
- Reduce or pause risky feature releases.
- Investigate recurring incidents.
- Improve deployment safeguards.
- Fix performance and availability problems.
- Resume normal release velocity when reliability improves.

The goal is not to permanently stop development.

The goal is to restore reliability before introducing additional risk.

---

# 7. Burn Rate

## 7.1 What Is Burn Rate?

Burn Rate measures how quickly a service consumes its error budget compared with the rate allowed by the SLO.

In simple words:

**Burn Rate answers: How quickly are we using up our allowed failures?**

A high burn rate means the service is consuming its error budget too quickly.

## 7.2 Understanding Burn Rate

For a 30-day SLO window:

- Burn rate = 1 means the error budget would be exhausted in 30 days if the rate continued.
- Burn rate = 14.4 means the budget would be exhausted in approximately 50 hours if the rate continued.

Calculation:

\[
Time\ to\ Exhaust\ Budget = \frac{SLO\ Window}{Burn\ Rate}
\]

For a 30-day window and a burn rate of 14.4:

\[
\frac{30}{14.4}=2.0833\ days
\]

Approximately 50 hours.

## 7.3 Why Is Burn Rate Useful?

A static error percentage only tells us how many requests are failing.

Burn rate connects that error ratio to the SLO and its allowed error budget.

It helps teams understand whether the current failure rate is consuming the budget at an acceptable or dangerous speed.

Examples:

- A low burn rate may indicate normal reliability behavior.
- A high burn rate may indicate a rapidly developing incident.
- A sustained high burn rate may cause an SLO breach.

---

# 8. Multi-Window, Multi-Burn-Rate Alerting

## 8.1 What Is Multi-Window, Multi-Burn-Rate Alerting?

Multi-Window, Multi-Burn-Rate alerting uses multiple time windows and burn-rate thresholds to detect both sudden outages and gradual degradation.

Instead of evaluating reliability through only one time window, it uses multiple windows.

For example:

- A short window detects sudden failures.
- A longer window confirms that the problem is sustained.

## 8.2 Why Use Multiple Windows?

Suppose an API suddenly begins returning a large number of HTTP 500 errors.

A short time window can detect the rapid increase.

However, a very short spike might recover quickly.

A longer window helps distinguish a temporary issue from a sustained reliability problem.

Using multiple windows helps reduce unnecessary alerts while still detecting serious incidents quickly.

## 8.3 Difference Between Single-Window and Multi-Window Alerting

| Single-Window Alerting | Multi-Window Alerting |
|---|---|
| Uses one measurement window | Uses multiple measurement windows |
| Simpler to configure | More advanced |
| Can be sensitive to temporary changes | Can help confirm sustained degradation |
| Useful for introductory labs | Common in production SRE alerting |

**Important:** The Day 66 practical PDF uses a simplified five-minute error-ratio calculation and a single burn-rate alert. Multi-window, multi-burn-rate alerting is a concept to understand, not an additional configuration task in this lab.

---

# 9. Prometheus Recording Rules

## 9.1 What Are Recording Rules?

Prometheus Recording Rules allow frequently used or expensive PromQL expressions to be calculated in advance and stored as new time-series metrics.

Instead of repeatedly executing a complex query, Prometheus evaluates it at configured intervals and stores the result.

Example:

```promql
job:http_error_ratio:rate5m
```

This recorded metric represents the HTTP error ratio over five minutes.

Dashboards and alerts can reuse it.

## 9.2 Why Are Recording Rules Useful?

Benefits include:

- Faster dashboard queries.
- Reduced repeated computation.
- Reusable calculations.
- Easier alert configuration.
- Better performance for frequently used queries.

## 9.3 Recording Rules in Day 66

The assignment defines two recording rules:

**Error Ratio:**

```promql
job:http_error_ratio:rate5m
```

**Availability SLI:**

```promql
job:http_availability_sli:rate5m
```

The first calculates the error ratio.

The second calculates the availability percentage as a ratio.

---

# 10. Understanding the Day 66 SLI Calculations

The practical assignment measures HTTP availability using Prometheus's own HTTP server metrics.

The metric used is:

```promql
prometheus_http_requests_total
```

It is a counter that tracks HTTP requests handled by Prometheus.

It includes response-code labels, which allow us to distinguish successful and unsuccessful requests.

## 10.1 HTTP Error Ratio

The assignment uses:

```promql
sum(rate(prometheus_http_requests_total{code!~"2.."}[5m]))
/
sum(rate(prometheus_http_requests_total[5m]))
```

Let's understand the expression.

### prometheus_http_requests_total

The counter that tracks HTTP requests.

### {code!~"2.."}

Selects requests whose response-code label does not match the 2xx pattern.

Examples of 2xx responses:

- 200 OK.
- 201 Created.
- 204 No Content.

Examples of non-2xx responses:

- 400 Bad Request.
- 404 Not Found.
- 500 Internal Server Error.

### rate(...[5m])

Calculates the average per-second increase of the counter over the last five minutes.

Using `rate()` is important because counters continuously increase.

### sum(...)

Adds the matching time series together.

### Division

The numerator is the rate of non-2xx requests.

The denominator is the rate of all requests.

The result is the error ratio.

Example:

If the result is:

```text
0.05
```

Then:

\[
0.05\times100=5\%
\]

The error ratio is 5%.

## 10.2 Availability SLI

The assignment uses:

```promql
1 - job:http_error_ratio:rate5m
```

This calculates the successful request ratio.

Formula:

\[
Availability = 1 - Error\ Ratio
\]

Example:

If the error ratio is 0.01:

\[
Availability = 1-0.01
\]

\[
Availability = 0.99
\]

Therefore, the availability SLI is 99%.

Remember that Prometheus returns the ratio between 0 and 1, not necessarily a value between 0 and 100.

---

# 11. Day 66 Practical Lab — Prometheus SLI Recording & Burn-Rate Alerting

## 11.1 Prerequisites

Required tools:

- Docker.
- Docker Compose.
- Terminal.
- Web browser.

The assignment uses:

| Component | Docker Image |
|---|---|
| Prometheus | `prom/prometheus:v2.54.1` |

The lab runs locally.

No AWS resources are required.

---

# 12. Create the Project Directory

Open your terminal.

Run:

```bash
mkdir -p day66-slo-burn-rate
cd day66-slo-burn-rate
```

Create the three required configuration files:

```bash
touch prometheus.yml
touch slo-rules.yml
touch docker-compose.yml
```

The project structure should be:

```text
day66-slo-burn-rate/
│
├── prometheus.yml
│
├── slo-rules.yml
│
└── docker-compose.yml
```

---

# 13. Configure slo-rules.yml

Open:

```bash
nano slo-rules.yml
```

Paste the complete configuration:

```yaml
groups:
  - name: slo-recording-rules
    rules:
      # Error ratio over a 5-minute window
      - record: job:http_error_ratio:rate5m
        expr: |
          sum(rate(prometheus_http_requests_total{code!~"2.."}[5m]))
          /
          sum(rate(prometheus_http_requests_total[5m]))

      # Availability SLI
      - record: job:http_availability_sli:rate5m
        expr: 1 - job:http_error_ratio:rate5m

  - name: slo-burn-rate-alerts
    rules:
      # Target SLO = 99%, Error Budget = 1%
      - alert: HighErrorBudgetBurnRate
        expr: job:http_error_ratio:rate5m > (5 * 0.01)
        for: 30s
        labels:
          severity: critical
          slo: "99-percent"
        annotations:
          summary: "Fast error budget burn detected"
          description: "Error ratio is {{ $value | humanizePercentage }}, exceeding 5x burn rate for a 99% SLO."
```

Save the file.

Nano shortcuts:

- `Ctrl + O` to save.
- Press Enter.
- `Ctrl + X` to exit.

## 13.1 Explanation of the Configuration

### groups

```yaml
groups:
  - name: slo-recording-rules
```

Creates a group of related Prometheus recording rules.

The group name is `slo-recording-rules`.

### First Recording Rule — Error Ratio

```yaml
- record: job:http_error_ratio:rate5m
```

Creates a new recorded metric called:

```text
job:http_error_ratio:rate5m
```

Its expression is:

```promql
sum(rate(prometheus_http_requests_total{code!~"2.."}[5m]))
/
sum(rate(prometheus_http_requests_total[5m]))
```

This calculates the proportion of HTTP requests that do not return 2xx responses over the five-minute window.

### Second Recording Rule — Availability SLI

```yaml
- record: job:http_availability_sli:rate5m
```

Creates the availability SLI metric.

Its expression:

```promql
1 - job:http_error_ratio:rate5m
```

Subtracts the error ratio from 1.

### Alert Group

```yaml
- name: slo-burn-rate-alerts
```

Defines a separate group for alerting rules.

### Alert Name

```yaml
- alert: HighErrorBudgetBurnRate
```

Defines the alert name.

### Alert Expression

```promql
job:http_error_ratio:rate5m > (5 * 0.01)
```

The target SLO is 99%.

Therefore:

\[
Error\ Budget=100\%-99\%=1\%
\]

The alert threshold is five times the error budget:

\[
5\times0.01=0.05
\]

The alert fires when the error ratio exceeds 0.05, or 5%.

### for

```yaml
for: 30s
```

The expression must remain true for 30 seconds before the alert becomes Firing.

This prevents short-lived fluctuations from immediately triggering an alert.

### labels

```yaml
labels:
  severity: critical
  slo: "99-percent"
```

Adds metadata to the alert.

The severity identifies the alert's importance.

The `slo` label identifies the SLO target.

### annotations

```yaml
annotations:
  summary: "Fast error budget burn detected"
```

Provides a short description.

The description:

```yaml
description: "Error ratio is {{ $value | humanizePercentage }}, exceeding 5x burn rate for a 99% SLO."
```

Uses `$value` to display the evaluated error ratio.

The `humanizePercentage` function formats the value as a readable percentage.

---

# 14. Configure prometheus.yml

Open:

```bash
nano prometheus.yml
```

Paste:

```yaml
global:
  scrape_interval: 10s
  evaluation_interval: 10s

rule_files:
  - "/etc/prometheus/slo-rules.yml"

scrape_configs:
  - job_name: "prometheus"
    static_configs:
      - targets: ["localhost:9090"]
```

Save the file.

## 14.1 Explanation

### Global Configuration

```yaml
global:
  scrape_interval: 10s
  evaluation_interval: 10s
```

The scrape interval defines how often Prometheus collects metrics.

Here, Prometheus scrapes every 10 seconds.

The evaluation interval defines how frequently Prometheus evaluates recording and alerting rules.

Here, rules are evaluated every 10 seconds.

### Rule Files

```yaml
rule_files:
  - "/etc/prometheus/slo-rules.yml"
```

Tells Prometheus to load the SLI recording rules and burn-rate alert from the specified file.

### Scrape Configuration

```yaml
scrape_configs:
  - job_name: "prometheus"
    static_configs:
      - targets: ["localhost:9090"]
```

Prometheus monitors its own HTTP server.

The target is `localhost:9090` from inside the Prometheus container.

This allows Prometheus to collect its built-in HTTP request metrics.

---

# 15. Configure docker-compose.yml

Open:

```bash
nano docker-compose.yml
```

Paste:

```yaml
services:
  prometheus:
    image: prom/prometheus:v2.54.1
    container_name: day66-prometheus-slo
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro
      - ./slo-rules.yml:/etc/prometheus/slo-rules.yml:ro
```

Save the file.

## 15.1 Explanation

### Service

```yaml
services:
  prometheus:
```

Defines the Prometheus service.

### Image

```yaml
image: prom/prometheus:v2.54.1
```

Uses Prometheus version 2.54.1.

### Container Name

```yaml
container_name: day66-prometheus-slo
```

Gives the container a fixed, recognizable name.

### Port Mapping

```yaml
ports:
  - "9090:9090"
```

Maps host port 9090 to container port 9090.

This makes the Prometheus UI accessible through:

```text
http://localhost:9090
```

### Volumes

```yaml
volumes:
  - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro
  - ./slo-rules.yml:/etc/prometheus/slo-rules.yml:ro
```

Mounts the local configuration files inside the container.

The `:ro` suffix means the files are read-only inside the container.

---

# 16. Validate the Configuration

Before starting Prometheus, check the files:

```bash
ls -l
```

Expected files:

```text
prometheus.yml
slo-rules.yml
docker-compose.yml
```

Validate the Docker Compose configuration:

```bash
docker compose config
```

If the configuration is valid, Docker Compose displays the resolved configuration.

If there are errors, check:

- YAML indentation.
- Missing colons.
- Incorrect file names.
- Incorrect volume paths.
- Incorrect spacing.

YAML is indentation-sensitive. Use spaces rather than tabs.

---

# 17. Start Prometheus

Run:

```bash
docker compose up -d
```

This starts Prometheus in detached mode.

Check the container:

```bash
docker compose ps
```

Expected container:

```text
day66-prometheus-slo
```

It should show a running state.

Check logs:

```bash
docker compose logs --tail=50 prometheus
```

If the container is not running, inspect the logs for configuration errors.

Open Prometheus:

```text
http://localhost:9090
```

---

# 18. Generate Healthy HTTP Traffic

The PDF requires generating 30 successful HTTP 200 requests.

Run:

```bash
for i in $(seq 1 30); do
  curl -s -o /dev/null http://localhost:9090/-/healthy
done
```

## 18.1 Explanation

| Command | Purpose |
|---|---|
| `for i in $(seq 1 30)` | Runs the loop 30 times |
| `curl` | Sends an HTTP request |
| `-s` | Runs curl silently |
| `-o /dev/null` | Discards the response body |
| `/-/healthy` | Prometheus health endpoint |

These requests should return successful HTTP responses.

## 18.2 Verify the HTTP Metric

Open:

```text
http://localhost:9090/graph
```

Enter:

```promql
prometheus_http_requests_total
```

Click Execute.

You should see the HTTP request counter and its response-code labels.

This metric is the foundation of the Day 66 SLI calculation.

## 18.3 Check the Recording Rules

In the Prometheus Graph query field, enter:

```promql
job:http_availability_sli:rate5m
```

Click Execute.

Then query:

```promql
job:http_error_ratio:rate5m
```

Click Execute.

Record the values before generating errors.

The initial values depend on the requests already received by Prometheus, including health checks and UI activity.

The five-minute window also needs time to accumulate sufficient samples.

---

# 19. Simulate HTTP Errors

The next task is to generate 10 failing HTTP 404 requests.

Run:

```bash
for i in $(seq 1 10); do
  curl -s -o /dev/null http://localhost:9090/missing-endpoint
done
```

## 19.1 Explanation

The URL:

```text
http://localhost:9090/missing-endpoint
```

does not represent an existing Prometheus endpoint.

Prometheus therefore returns HTTP 404.

The command sends this request 10 times.

These requests increase the non-2xx request counter.

## 19.2 What Happens to the SLI?

The error-ratio recording rule calculates:

\[
Error\ Ratio =
\frac{Non\text{-}2xx\ Request\ Rate}{Total\ Request\ Rate}
\]

As the number of unsuccessful requests increases, the error ratio should increase.

The availability SLI is:

\[
Availability=1-Error\ Ratio
\]

Therefore:

- Error ratio increases.
- Availability decreases.

Example:

If the error ratio becomes 0.10:

\[
Availability=1-0.10=0.90
\]

The availability SLI is 90%.

The exact result in your lab depends on the other HTTP requests handled during the five-minute window.

---

# 20. Verify Recording Rules in Prometheus UI

Open:

```text
http://localhost:9090/rules
```

You should see two rule groups:

1. `slo-recording-rules`
2. `slo-burn-rate-alerts`

Expand both groups.

Confirm that the following recording rules are loaded:

```text
job:http_error_ratio:rate5m
```

```text
job:http_availability_sli:rate5m
```

Confirm that the alert rule is loaded:

```text
HighErrorBudgetBurnRate
```

There should be no syntax errors.

If a rule group is missing, check:

```bash
docker compose logs prometheus
```

Common causes include:

- Incorrect indentation.
- Incorrect rule filename.
- Incorrect volume mapping.
- Prometheus configuration errors.

---

# 21. Inspect the SLI Values in Prometheus Graph

Open:

```text
http://localhost:9090/graph
```

Enter the first query:

```promql
job:http_availability_sli:rate5m
```

Click Execute.

This displays the availability SLI.

Now enter:

```promql
job:http_error_ratio:rate5m
```

Click Execute.

This displays the error ratio.

## 21.1 Understand the Results

| Recorded Value | Meaning |
|---:|---|
| 0.99 | 99% availability |
| 0.95 | 95% availability |
| 0.90 | 90% availability |
| 0.05 | 5% error ratio |
| 0.01 | 1% error ratio |

Compare the values before and after the simulated error spike.

Expected general behavior:

| Stage | Error Ratio | Availability |
|---|---|---|
| After healthy traffic | Relatively low | Relatively high |
| After 404 requests | Increases | Decreases |
| After recovery traffic | Decreases over time | Increases over time |

The values are ratios between 0 and 1.

They are not automatically displayed as percentages.

---

# 22. Observe the Burn-Rate Alert

Open:

```text
http://localhost:9090/alerts
```

Find:

```text
HighErrorBudgetBurnRate
```

The alert uses:

```promql
job:http_error_ratio:rate5m > (5 * 0.01)
```

The target SLO is 99%.

Therefore:

\[
Error\ Budget=1\%=0.01
\]

The threshold is:

\[
5\times0.01=0.05
\]

This means the alert condition becomes true when the error ratio exceeds 5%.

The alert also has:

```yaml
for: 30s
```

Therefore, the condition must remain true for 30 seconds before the alert becomes Firing.

## 22.1 Alert Lifecycle

### Inactive

The error ratio is not above the 5% threshold.

The alert condition is false.

### Pending

The error ratio becomes greater than 5%.

Prometheus begins the 30-second waiting period.

### Firing

The condition remains true for the complete 30-second duration.

Prometheus changes the alert to Firing.

The expected lifecycle is:

```text
Inactive → Pending → Firing
```

## 22.2 Important Practical Note

The assignment generates 30 healthy requests followed by 10 failing requests.

However, the alert is based on the observed five-minute rate, not simply the ratio of 10 divided by 40 requests.

Other Prometheus HTTP requests also contribute to the metric.

Therefore, 10 failing requests do not guarantee that the observed error ratio will exceed 5% in every run.

If the alert does not fire:

1. Check the error-ratio query.
2. Confirm that the error ratio is above 0.05.
3. Allow time for the five-minute window to update.
4. Confirm that the alert rule is loaded.
5. Check the Prometheus logs.

Do not assume that the alert configuration is incorrect just because the alert has not fired.

---

# 23. Recovery Test

The PDF requires generating 60 healthy requests after the error spike.

Run:

```bash
for i in $(seq 1 60); do
  curl -s -o /dev/null http://localhost:9090/-/healthy
done
```

This generates additional successful HTTP requests.

Open:

```text
http://localhost:9090/graph
```

Query:

```promql
job:http_error_ratio:rate5m
```

Then query:

```promql
job:http_availability_sli:rate5m
```

## 23.1 Expected Recovery Behavior

As successful requests increase and older errors move outside the five-minute window:

- The error ratio should decrease.
- The availability SLI should improve.
- The burn-rate alert should eventually resolve.

Open:

```text
http://localhost:9090/alerts
```

Observe the alert state.

It should return to Inactive once the alert expression is no longer true.

## 23.2 Why Does Recovery Take Time?

The recording rule uses a five-minute rate window.

The previous error requests continue influencing the calculation until they move outside that window.

Prometheus also evaluates the rule at its configured interval.

Therefore, recovery is not necessarily immediate after sending healthy requests.

---

# 24. SLO Reference Table — Allowed Downtime Over 30 Days

The Day 66 PDF includes the following reference table.

| Target SLO | Error Budget | Allowed Downtime in 30 Days | Typical Use Case |
|---|---:|---:|---|
| 99.0% | 1.0% | 7 hours 12 minutes | Internal tools and staging |
| 99.9% | 0.1% | 43 minutes 12 seconds | Customer-facing websites and APIs |
| 99.95% | 0.05% | 21 minutes 36 seconds | E-commerce checkout and authentication |
| 99.99% | 0.01% | 4 minutes 19 seconds | Payment platforms and critical multi-region systems |

## 24.1 How Is Allowed Downtime Calculated?

For a 30-day period:

\[
30\times24\times60=43,200\ minutes
\]

Allowed downtime is:

\[
Allowed\ Downtime=Total\ Minutes\times Error\ Budget
\]

For a 99.9% SLO:

\[
Error\ Budget=100\%-99.9\%=0.1\%
\]

\[
Allowed\ Downtime=43,200\times0.001
\]

\[
=43.2\ minutes
\]

Therefore, a 99.9% SLO allows approximately 43 minutes and 12 seconds of downtime over 30 days.

---

# 25. Written Assignment Questions and Answers

The assignment contains three written questions in its Submission Checklist. The answers are included here without reproducing the checklist itself.

## Question 1: Calculate the allowed monthly downtime in minutes for a 99.5% SLO over 30 days.

**Answer:**

First, calculate the total minutes in 30 days:

\[
30\times24\times60=43,200
\]

Calculate the error budget:

\[
100\%-99.5\%=0.5\%
\]

Convert the percentage to a decimal:

\[
0.5\%=0.005
\]

Calculate allowed downtime:

\[
43,200\times0.005=216
\]

**Final Answer: 216 minutes**, which equals 3 hours and 36 minutes.

## Question 2: Explain the difference between SLI, SLO, and SLA with one concrete example for an e-commerce API.

**Answer:**

Consider an e-commerce API used by customers to browse products, add items to carts, and place orders.

**SLI — Service Level Indicator**

An SLI measures actual service performance.

Example:

99.8% of eligible API requests return successful HTTP 2xx responses.

**SLO — Service Level Objective**

An SLO defines the internal reliability target.

Example:

The engineering team aims to maintain 99.9% successful API requests over a rolling 30-day period.

**SLA — Service Level Agreement**

An SLA is an external agreement with customers.

Example:

The company promises customers 99.5% monthly API availability and provides service credits if it fails to meet the commitment.

In summary:

- SLI measures actual performance.
- SLO defines the internal reliability target.
- SLA defines the external contractual commitment.

## Question 3: What is an Error Budget, and what should a team do when the Error Budget is exhausted?

**Answer:**

An Error Budget represents the allowable amount of unreliability under an SLO.

Formula:

\[
Error\ Budget=100\%-SLO
\]

For a 99.9% SLO:

\[
Error\ Budget=100\%-99.9\%=0.1\%
\]

The Error Budget balances product development and reliability.

When the budget is healthy, teams can continue releasing features while monitoring service reliability.

When the budget is being consumed too quickly, teams should investigate incidents and reduce deployment risk.

When the budget is exhausted, the team should:

1. Prioritize reliability improvements.
2. Investigate root causes.
3. Reduce or pause risky releases.
4. Improve automated testing.
5. Strengthen deployment safeguards.
6. Fix recurring errors and performance problems.
7. Resume normal release activity when reliability improves.

The goal is to restore service reliability rather than permanently stop product development.

---

# 26. Interview Questions and Answers

## Question 1: What is the difference between an SLI, an SLO, and an SLA?

**Answer:**

An SLI is a quantitative measurement of service quality, such as successful request percentage or API latency.

An SLO is an internal reliability target defined for an SLI over a specific period.

An SLA is an external legal or business agreement between a service provider and a customer. It may include financial or service-credit consequences if the agreed target is not met.

Example:

- SLI: 99.8% of API requests succeed.
- SLO: Target 99.9% successful requests over 30 days.
- SLA: Promise customers 99.5% monthly availability with service credits for a breach.

## Question 2: Why should an internal SLO always be stricter than an external SLA?

**Answer:**

An internal SLO should generally be stricter than an external SLA because it creates a safety margin.

For example:

- External SLA: 99.5% availability.
- Internal SLO: 99.9% availability.

The stricter internal target encourages engineering teams to detect and resolve reliability problems before the external contractual commitment is breached.

It helps reduce the risk of customer impact and financial penalties.

The actual difference should be selected based on business requirements and operational capability.

## Question 3: What is an Error Budget, and how does it resolve conflict between product velocity and reliability?

**Answer:**

An Error Budget is the allowable amount of unreliability under an SLO.

It creates a measurable balance between releasing features and maintaining service reliability.

When the budget is healthy, product teams can continue developing and deploying features.

When the budget is being consumed quickly, engineering teams should investigate incidents and reduce risky releases.

When the budget is exhausted, reliability work should become the priority until the service recovers.

This creates a shared decision-making framework for development and operations teams.

## Question 4: Why is 100% reliability usually not a practical engineering goal?

**Answer:**

Achieving 100% reliability is extremely difficult and expensive.

Every additional nine generally requires more infrastructure, redundancy, testing, monitoring, and operational effort.

For example:

- 99.9% availability allows approximately 43 minutes and 12 seconds of downtime over 30 days.
- 99.99% availability allows approximately 4 minutes and 19 seconds.

The cost of achieving higher reliability may exceed the business benefit for many services.

Therefore, teams should choose reliability targets based on user expectations, business impact, and engineering costs.

## Question 5: What is a burn-rate alert, and why is it better than alerting on a static error percentage alone?

**Answer:**

A Burn-Rate Alert measures how quickly a service consumes its Error Budget relative to its SLO.

A static error percentage only indicates how many requests are failing.

A burn-rate alert relates that error ratio to the allowed error budget and SLO period.

For example, a high burn rate indicates that the service could exhaust its monthly error budget much sooner than expected.

It provides a better understanding of reliability risk and helps teams identify incidents that could cause an SLO breach.

## Question 6: What are Prometheus Recording Rules, and why are they used for SLI/SLO calculations?

**Answer:**

Prometheus Recording Rules precompute frequently used or expensive PromQL expressions and store their results as new time-series metrics.

For example:

```promql
job:http_error_ratio:rate5m
```

This stores the five-minute HTTP error ratio.

Dashboards and alerts can reuse the recorded metric instead of repeatedly executing the original complex query.

Benefits include:

- Faster dashboard queries.
- Reduced repeated computation.
- Reusable SLI calculations.
- Easier alert configuration.
- Better performance for frequently used expressions.

## Question 7: If a service has a 99.9% availability SLO over 30 days, roughly how many minutes of downtime are allowed?

**Answer:**

Total minutes in 30 days:

\[
30\times24\times60=43,200
\]

Error Budget:

\[
100\%-99.9\%=0.1\%
\]

Convert to decimal:

\[
0.1\%=0.001
\]

Calculate downtime:

\[
43,200\times0.001=43.2
\]

**Final Answer: 43.2 minutes**, or approximately 43 minutes and 12 seconds.

---

# 27. Troubleshooting Common Problems

## Problem 1: Prometheus Container Is Not Running

Check:

```bash
docker compose ps
```

Inspect logs:

```bash
docker compose logs prometheus
```

Possible causes:

- Invalid YAML configuration.
- Incorrect volume paths.
- Port 9090 already in use.
- Invalid Prometheus configuration.

## Problem 2: Recording Rules Are Missing

Open:

```text
http://localhost:9090/rules
```

If the rule groups are missing, check:

```bash
docker compose logs prometheus
```

Confirm that the rule file is mounted correctly:

```yaml
- ./slo-rules.yml:/etc/prometheus/slo-rules.yml:ro
```

Confirm that the main configuration includes:

```yaml
rule_files:
  - "/etc/prometheus/slo-rules.yml"
```

## Problem 3: Prometheus Graph Shows No Data

Check whether the target is UP:

```text
http://localhost:9090/targets
```

Query:

```promql
up
```

The Prometheus target should return 1.

Then query:

```promql
prometheus_http_requests_total
```

If the base metric exists but the recording rule does not return data, inspect the recording rule and allow enough time for the five-minute rate window to collect samples.

## Problem 4: Error Ratio Does Not Increase

Check:

```promql
prometheus_http_requests_total
```

Look for the response-code labels.

Confirm that the 404 requests were generated successfully.

Run:

```bash
for i in $(seq 1 10); do
  curl -s -o /dev/null http://localhost:9090/missing-endpoint
done
```

Then wait for Prometheus to scrape and evaluate the updated metrics.

## Problem 5: Burn-Rate Alert Does Not Fire

Check:

```promql
job:http_error_ratio:rate5m
```

The value must exceed:

```text
0.05
```

Also check:

- The alert rule is loaded.
- The error ratio remains above 5%.
- The 30-second `for` duration has elapsed.
- Prometheus is evaluating rules successfully.

Remember that the five-minute rate window and other Prometheus HTTP requests influence the result.

---

# 28. Cleanup, Cost, and Safety

After completing the assignment, stop and remove the local container.

Navigate to the project directory:

```bash
cd day66-slo-burn-rate
```

Run:

```bash
docker compose down -v
```

This command:

- Stops Prometheus.
- Removes the Prometheus container.
- Removes Compose-managed volumes and networks.

It does not delete the three local YAML configuration files.

Your project files remain:

```text
day66-slo-burn-rate/
├── prometheus.yml
├── slo-rules.yml
└── docker-compose.yml
```

## Cost

The entire assignment runs locally.

It requires:

- No AWS resources.
- No cloud infrastructure.
- No paid monitoring service.
- No external notification integration.

There are no AWS cloud charges from this lab.

## Production Considerations

The assignment recommends combining SLO dashboards with:

- Alertmanager routing from Day 64.
- Loki log correlation from Day 63.

Together, these provide a more complete monitoring platform.

In production, an SLO should measure the actual customer-facing service rather than relying only on Prometheus's own HTTP server metrics.

Teams should also define eligible requests, measurement windows, and error conditions carefully.

---

# 29. Key Takeaways

After completing Day 66, the important concepts learned are:

1. SLI measures actual service quality.
2. SLO defines the internal reliability target.
3. SLA defines an external contractual commitment.
4. Error Budget represents allowable unreliability.
5. Burn Rate measures how quickly the error budget is consumed.
6. Recording Rules precompute frequently used PromQL expressions.
7. Availability SLI can be calculated as one minus the error ratio.
8. HTTP error ratios can be calculated using response-code labels.
9. Prometheus can monitor its own HTTP request metrics.
10. Burn-rate alerts can detect rapid reliability degradation.
11. The `for` clause prevents an alert from firing immediately.
12. Multi-window alerting helps detect both sudden outages and gradual degradation.
13. Error Budgets help balance product development and reliability.
14. A 99.9% SLO over 30 days allows approximately 43.2 minutes of downtime.
15. Reliability targets should be selected according to business requirements and operational costs.

---

# 30. Final Conclusion

Day 66 introduces reliability engineering using SLIs, SLOs, Error Budgets, and Burn-Rate Alerting.

The practical lab creates a local Prometheus environment that measures HTTP request availability using built-in Prometheus metrics.

Recording Rules calculate the five-minute HTTP error ratio and availability SLI.

A burn-rate alert detects when the error ratio exceeds five times the 1% error budget associated with the 99% SLO.

By generating healthy requests and then simulated 404 errors, the assignment demonstrates how service reliability changes and how Prometheus detects rapid error-budget consumption.

The recovery test demonstrates how the error ratio decreases and availability improves as healthy traffic increases and older errors leave the five-minute window.

The most important lesson is that reliability should be measured against clear objectives rather than judged only by whether a service is running.

**Define the target. Protect the budget. Ship with confidence.**
