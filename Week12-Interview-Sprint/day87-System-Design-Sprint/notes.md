# Day 87 — System Design Interview Notes

**DevOps Winter Arc — Day 87**

## Objective

Record weak areas, important technical concepts, trade-offs and spoken interview practice from the three system design exercises.

The goal is to improve architecture explanation, failure analysis and decision-making under interview time constraints.

---

# 1. Whiteboard Practice Tracker

| Design | Target duration | Completed | Weak areas |
|---|---:|---|---|
| Design 1 — HA Web Platform | 40 minutes | Pending | |
| Design 2 — GitOps Platform | 40 minutes | Pending | |
| Design 3 — Multi-Region DR | 40 minutes | Pending | |

## Required 40-Minute Structure

| Activity | Time |
|---|---:|
| Clarify requirements | 5 minutes |
| Draw and explain architecture | 20 minutes |
| Defend failure modes, security and cost | 15 minutes |

---

# 2. Ten-Step Whiteboard Checklist

Use this checklist for every architecture.

- [ ] 1. Requirements and SLOs.
- [ ] 2. High-level flow.
- [ ] 3. Tool choices.
- [ ] 4. Scaling.
- [ ] 5. Availability.
- [ ] 6. Security.
- [ ] 7. Observability.
- [ ] 8. Failure modes.
- [ ] 9. Disaster recovery.
- [ ] 10. Cost optimization.

---

# 3. Design 1 — Highly Available Global Web Platform

## Important requirements

- 10,000 requests per second.
- 99.95% availability.
- Three Availability Zones.
- Private EKS.
- CloudFront and AWS WAF.
- ALB.
- Redis.
- Multi-AZ RDS PostgreSQL.
- Zero-downtime deployments.

## Architecture flow to remember

```text
Users
  |
Route53
  |
CloudFront
  |
AWS WAF
  |
ALB
  |
Private EKS
  |
Redis / RDS Proxy
  |
RDS PostgreSQL
  |
S3
```

## Important technical points

| Topic | Key point |
|---|---|
| Route 53 | DNS routing |
| CloudFront | Edge caching |
| AWS WAF | Web attack protection |
| ALB | Layer 7 load balancing |
| EKS | Container orchestration |
| HPA | Pod scaling |
| Karpenter | Node provisioning |
| PDB | Limits voluntary disruptions |
| Redis | Cache frequently accessed data |
| RDS | Relational database |
| RDS Proxy | Connection pooling |
| S3 | Object storage |
| VPC Endpoint | Private AWS service connectivity |

## Failure scenarios to revise

1. Pod crash.
2. Worker node failure.
3. AZ outage.
4. Redis outage.
5. RDS primary failure.
6. Sudden traffic spike.
7. NAT Gateway failure.
8. Bad application deployment.

## Weak areas to revisit

- [ ] HPA vs Karpenter.
- [ ] PodDisruptionBudget.
- [ ] Redis cache invalidation.
- [ ] RDS Proxy.
- [ ] Multi-AZ failover.
- [ ] NAT Gateway per AZ.
- [ ] VPC Endpoints.
- [ ] Zero-downtime deployment.

My notes:

```text
Write difficult concepts and corrected explanations here.
```

---

# 4. Design 2 — Enterprise CI/CD and GitOps Platform

## Important requirements

- 50+ microservices.
- Development, staging and production.
- GitHub Actions.
- Amazon EKS.
- Amazon ECR.
- ArgoCD.
- Kyverno.
- Argo Rollouts.
- Prometheus.
- Automated rollback.

## Architecture flow to remember

```text
Developer PR
     |
GitHub Actions
     |
Unit Tests / Gitleaks / SonarQube
     |
Docker Build
     |
Trivy Scan
     |
SBOM
     |
Cosign Sign
     |
Amazon ECR
     |
GitOps Repository PR
     |
ArgoCD
     |
Amazon EKS
     |
Kyverno Verification
     |
Argo Rollouts
     |
Prometheus SLO Gate
```

## Important technical points

| Topic | Key point |
|---|---|
| Gitleaks | Secret scanning |
| SonarQube | Static analysis |
| Trivy | Vulnerability scanning |
| SBOM | Software component inventory |
| Cosign | Image signing |
| ECR | Container registry |
| OIDC | Short-lived AWS authentication |
| ArgoCD | GitOps reconciliation |
| Kyverno | Admission policies |
| Argo Rollouts | Canary and progressive delivery |
| Prometheus | Metrics |
| Grafana | Dashboards |

## Important security practices

- No long-lived AWS keys in GitHub.
- Use OIDC federation.
- Use immutable image tags and digests.
- Pin third-party GitHub Actions to verified SHAs.
- Use least-privilege IAM.
- Verify signatures before admission.
- Use namespace isolation.
- Use ResourceQuota and LimitRange.
- Apply default-deny NetworkPolicies.

## Failure scenarios to revise

1. Gitleaks detects a secret.
2. SonarQube quality gate fails.
3. Trivy finds a critical CVE.
4. Cosign signing fails.
5. Kyverno rejects an image.
6. Canary rollout fails.
7. ArgoCD becomes unavailable.
8. ECR becomes unavailable.

## Weak areas to revisit

- [ ] GitHub Actions vs Jenkins.
- [ ] OIDC authentication.
- [ ] SBOM and Cosign.
- [ ] Kyverno verification.
- [ ] ArgoCD pull-based GitOps.
- [ ] Canary rollout.
- [ ] Prometheus SLO gates.
- [ ] Multi-team Kubernetes isolation.

My notes:

```text
Write difficult concepts and corrected explanations here.
```

---

# 5. Design 3 — Multi-Region DR and Observability

## Important requirements

- Primary region: us-east-1.
- DR region: us-west-2.
- RTO below 15 minutes.
- RPO below five minutes.
- Warm Standby.
- RDS cross-region replication.
- S3 Cross-Region Replication.
- Velero.
- Terraform.
- ArgoCD.
- OpenTelemetry.

## Architecture flow to remember

```text
PRIMARY REGION
us-east-1
     |
Route53 Active
     |
Active EKS
     |
Multi-AZ RDS
     |
     +----------------------+
     |                      |
     v                      v
S3 Primary             Observability
     |
Cross-Region Replication
     |
     v
DR REGION
us-west-2
     |
Route53 Failover
     |
Warm Standby EKS
     |
Promote RDS Replica
     |
DR S3 Bucket
```

## Important technical points

| Topic | Key point |
|---|---|
| RTO | Maximum acceptable recovery time |
| RPO | Maximum acceptable data-loss window |
| Warm Standby | Reduced but operational DR environment |
| Pilot Light | Minimal running infrastructure |
| Active-Active | Both regions serve traffic |
| RDS Replica | Cross-region database replication |
| S3 CRR | Cross-region object replication |
| Velero | Kubernetes backup and restoration |
| Terraform | Infrastructure provisioning |
| ArgoCD | Application recovery |
| Route 53 | DNS failover |
| OpenTelemetry | Telemetry collection |
| Prometheus | Metrics |
| Loki | Logs |
| Jaeger | Distributed traces |

## Failure scenarios to revise

1. Primary AZ failure.
2. Primary region outage.
3. RDS primary failure.
4. S3 primary-region outage.
5. EKS cluster failure.
6. Monitoring system outage.
7. DNS failover delay.
8. Database replication lag.

## Weak areas to revisit

- [ ] RTO vs RPO.
- [ ] Warm Standby vs Pilot Light.
- [ ] Active-Active disadvantages.
- [ ] Database replica promotion.
- [ ] S3 replication.
- [ ] Velero recovery.
- [ ] Route 53 failover.
- [ ] Replication lag.
- [ ] DR game days.
- [ ] Multi-window burn-rate alerts.

My notes:

```text
Write difficult concepts and corrected explanations here.
```

---

# 6. Ten Spoken Interview Questions

Use a two-minute timer for each answer.

## Question 1

When given an open-ended system design prompt, what are the first five clarifying questions you ask?

**Key answer points:**

1. Users and use cases.
2. Expected and peak traffic.
3. Availability and performance SLOs.
4. Security and compliance requirements.
5. RTO, RPO and budget.

My practice feedback:

```text
```

## Question 2

How do you prevent a traffic spike on one Kubernetes microservice from starving other services?

**Key answer points:**

- Requests and limits.
- ResourceQuota.
- LimitRange.
- HPA.
- Karpenter.
- PriorityClass.
- NetworkPolicies.
- Rate limiting and queues.

My practice feedback:

```text
```

## Question 3

What happens when an entire AWS Availability Zone goes offline?

**Key answer points:**

- ALB health checks.
- Traffic to healthy AZs.
- Kubernetes rescheduling.
- Autoscaling.
- Multi-AZ database failover.
- Sufficient surviving capacity.

My practice feedback:

```text
```

## Question 4

Why is RDS Proxy or PgBouncer required for hundreds of Pods connecting to PostgreSQL?

**Key answer points:**

- Too many connections.
- PostgreSQL connection limits.
- Connection pooling.
- Lower connection overhead.
- Better database stability.

My practice feedback:

```text
```

## Question 5

How do you keep Terraform state, CI/CD runners and ArgoCD resilient during a primary-region outage?

**Key answer points:**

- Remote state backup and recovery.
- Versioning and encryption.
- Reproducible CI runners.
- GitOps repository availability.
- DR infrastructure.
- Tested recovery runbooks.

My practice feedback:

```text
```

## Question 6

Centralized observability vs per-cluster Prometheus with Thanos/Mimir?

**Key answer points:**

- Central visibility.
- Local resilience.
- Remote-write.
- Metrics aggregation.
- Failure isolation.
- Central alerting.

My practice feedback:

```text
```

## Question 7

How do you implement zero-downtime database schema migrations across 50 microservices?

**Key answer points:**

- Expand-and-contract.
- Backward compatibility.
- Add new columns.
- Gradual data migration.
- Application version compatibility.
- Remove old schema later.

My practice feedback:

```text
```

## Question 8

How do you prevent runaway cloud costs on a rapidly growing EKS and observability stack?

**Key answer points:**

- Right-sizing.
- HPA and Karpenter.
- Spot instances where suitable.
- VPC Endpoints.
- Log retention.
- Metric cardinality.
- Cost allocation.
- Budget alerts.

My practice feedback:

```text
```

## Question 9

How would you scale Design 1 down for a five-person startup with a $500/month AWS budget?

**Key answer points:**

- Simplify infrastructure.
- Consider ECS Fargate.
- Avoid unnecessary EKS complexity.
- Small managed database.
- CDN caching.
- Minimal observability.
- Budget alerts.
- Scale only when justified.

My practice feedback:

```text
```

## Question 10

How do you prove RTO below 15 minutes and RPO below five minutes?

**Key answer points:**

- Timed DR exercises.
- Incident detection time.
- Database promotion time.
- Application readiness.
- DNS failover time.
- Replica lag.
- Last recoverable transaction.
- Documented test evidence.

My practice feedback:

```text
```

---

# 7. Important Architecture Trade-Offs

| Decision | Option A | Option B | Key defence |
|---|---|---|---|
| Compute | ECS Fargate | EKS | Operational simplicity vs Kubernetes flexibility |
| DR | Pilot Light | Warm Standby | Lower cost vs faster recovery |
| DR | Warm Standby | Active-Active | Balanced cost vs fastest recovery |
| Database | Vertical scaling | Redis and replicas | Simplicity vs read scaling |
| Networking | Single NAT | NAT per AZ | Lower cost vs AZ resilience |
| Deployment | Rolling | Canary | Simplicity vs controlled exposure |
| Monitoring | Centralized | Per-cluster with remote-write | Unified visibility vs local resilience |

---

# 8. Five-Minute Spoken Walkthrough

Choose one complete architecture.

Recommended sequence:

| Time | Activity |
|---|---|
| 0:00–0:45 | Requirements and SLOs |
| 0:45–1:30 | High-level diagram |
| 1:30–2:30 | Technology choices and scaling |
| 2:30–3:30 | Security and observability |
| 3:30–4:30 | Failure modes and DR |
| 4:30–5:00 | Cost and trade-offs |

## Opening statement

"For this design, I will first clarify the business and non-functional requirements, then present the high-level architecture. I will explain technology choices, scaling, availability, security and observability. Finally, I will defend the design against failure scenarios and discuss disaster recovery and cost optimization."

## Closing statement

"The architecture is designed around removing single points of failure, protecting critical data, scaling according to demand and recovering predictably. Every major technology choice balances availability, operational complexity, security and cost."

---

# 9. Personal Improvement Tracker

| Skill | Initial confidence (1–5) | Final confidence (1–5) |
|---|---:|---:|
| Requirements clarification | | |
| Architecture diagramming | | |
| AWS networking | | |
| Kubernetes scaling | | |
| CI/CD and GitOps | | |
| Security design | | |
| Observability | | |
| Failure analysis | | |
| Disaster recovery | | |
| Cost optimization | | |

---

# 10. Final Day 87 Checklist

- [ ] Completed Design 1.
- [ ] Completed Design 2.
- [ ] Completed Design 3.
- [ ] Used all ten whiteboard steps in each design.
- [ ] Included an ASCII or hand-drawn diagram in every design.
- [ ] Included at least three trade-offs in every design.
- [ ] Practised all ten spoken questions.
- [ ] Recorded weak answers in this file.
- [ ] Completed a five-minute walkthrough without reading notes.
- [ ] Reviewed RTO and RPO.
- [ ] Reviewed all major failure scenarios.
- [ ] Reviewed architecture cost implications.

---

## Final Takeaway

**Clarify requirements. Design for failure. Justify every trade-off.**

A strong DevOps architect does not simply list AWS services or draw boxes.

A strong architect understands the business requirements, chooses appropriate technologies, explains scaling and availability, protects infrastructure, anticipates failure and proves recovery targets through testing.

**DEVOPS WINTER ARC — DAY 87/90**
