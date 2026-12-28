# Design 3 — Multi-Region Disaster Recovery and Observability

**DevOps Winter Arc — Day 87**

## 1. Objective

Design a multi-region disaster recovery and centralized observability architecture for a mission-critical fintech API.

Required targets:

- RTO below 15 minutes.
- RPO below 5 minutes.
- Primary region: `us-east-1`.
- DR region: `us-west-2`.
- Warm Standby disaster recovery.
- Cross-region database replication.
- S3 Cross-Region Replication.
- Kubernetes backup and recovery.
- Centralized metrics, logs and traces.

## 2. Requirements and SLOs

| Requirement | Design |
|---|---|
| Application | Fintech API |
| Primary region | us-east-1 |
| DR region | us-west-2 |
| RTO | Less than 15 minutes |
| RPO | Less than 5 minutes |
| DR strategy | Warm Standby |
| Kubernetes | EKS |
| Database | RDS PostgreSQL |
| Replication | Cross-Region Read Replica |
| Object storage | S3 CRR |
| Kubernetes backup | Velero |
| Infrastructure | Terraform |
| Deployment | ArgoCD |
| Telemetry | OpenTelemetry |
| Metrics | Prometheus |
| Logs | Loki |
| Traces | Jaeger |

### Important definitions

**RTO — Recovery Time Objective**

Maximum acceptable time to restore service after a disaster.

**RPO — Recovery Point Objective**

Maximum acceptable amount of data loss measured in time.

## 3. High-Level Architecture

```text
                 PRIMARY REGION
                    us-east-1
                        |
                        v
                   Route 53 DNS
                   Active Record
                        |
                        v
                     EKS Active
                        |
                        v
                 Multi-AZ RDS Primary
                        |
             +----------+----------+
             |                     |
             v                     v
          S3 Primary          Observability
             |                     |
             v                     v
       Cross-Region           OTel Collector
        Replication                |
             |                     v
             |              Central Monitoring
             |
             v
                 DR REGION
                  us-west-2
                      |
                      v
              Route 53 Failover
                      |
                      v
               Warm Standby EKS
                      |
                Scale Out Compute
                      |
                      v
             Promoted RDS Replica
                      |
                      v
                 DR S3 Bucket
```

## 4. Primary Region Architecture

Primary region: `us-east-1`.

Components:

- Active EKS cluster.
- Multi-AZ RDS PostgreSQL.
- Primary S3 bucket.
- Route 53 active DNS record.
- OpenTelemetry collectors.
- Terraform-managed infrastructure.
- ArgoCD-managed application deployments.

The primary region handles production traffic.

## 5. DR Region Architecture

DR region: `us-west-2`.

Components:

- Pre-provisioned EKS cluster.
- Smaller standby compute capacity.
- Cross-region RDS replica.
- Replicated S3 bucket.
- Terraform configuration.
- ArgoCD deployment configuration.
- Monitoring and failover procedures.

The DR environment remains ready for activation.

## 6. Disaster Recovery Strategy

### Why Warm Standby?

Warm Standby maintains a reduced but operational copy of the production infrastructure in another region.

Advantages:

- Faster recovery than a fully unprovisioned environment.
- Lower cost than Active-Active.
- Pre-provisioned infrastructure.
- Database replication already operating.
- Application configuration available for deployment.

### Comparison

| Strategy | Recovery | Cost | Complexity |
|---|---|---|---|
| Backup and Restore | Slow | Low | Moderate |
| Pilot Light | Moderate | Lower | Moderate |
| Warm Standby | Fast | Medium | Moderate |
| Active-Active | Very fast | High | High |

Warm Standby is appropriate when the business needs recovery within a short time but cannot justify maintaining two fully active production regions.

## 7. Database Replication and Failover

Primary database:

```text
RDS PostgreSQL
us-east-1
```

DR database:

```text
Cross-Region Read Replica
us-west-2
```

Normal operation:

```text
Application
     |
     v
Primary RDS
     |
     v
Asynchronous Replication
     |
     v
DR Read Replica
```

### Failover procedure

1. Confirm primary-region failure.
2. Check the last successful replicated transaction.
3. Check replica lag.
4. Promote the DR replica.
5. Update application database configuration.
6. Verify database connectivity.
7. Validate read and write operations.
8. Route traffic to the DR region.

### Important considerations

- Asynchronous replication can lose recent transactions.
- RPO depends on actual replication lag.
- Database promotion changes the recovery workflow.
- Application connection strings must be updated.
- Validate transaction consistency before accepting traffic.

The RPO below five minutes must be proven by monitoring and DR tests, not assumed.

## 8. S3 Cross-Region Replication

Primary bucket:

```text
company-primary-data
```

DR bucket:

```text
company-dr-data
```

Architecture:

```text
Primary S3 Bucket
       |
       v
Cross-Region Replication
       |
       v
DR S3 Bucket
       |
       v
Object Lock / Retention
```

Benefits:

- Regional object redundancy.
- Improved recovery options.
- Protection against certain regional failures.

Enable versioning on the buckets and configure replication permissions.

Object Lock can protect retained object versions from deletion or modification according to its retention configuration.

Replication is not a replacement for backup. Consider deletion propagation, object versions and recovery from corruption.

## 9. Kubernetes Backup and Recovery

Use Velero to back up supported Kubernetes resources and persistent volumes.

Use Terraform to recreate infrastructure and ArgoCD to restore application configuration.

### DR recovery flow

```text
Disaster Detected
       |
       v
Confirm Primary Failure
       |
       v
Activate DR Runbook
       |
       v
Scale DR EKS
       |
       v
Restore Required Kubernetes Data
       |
       v
Promote DR Database
       |
       v
Validate Application
       |
       v
Route 53 Failover
       |
       v
Monitor Recovery
```

Important:

- Kubernetes backups do not automatically back up all external data.
- Database replication must be designed separately.
- Persistent-volume backup consistency must be validated.
- Store Velero backup data in a protected location.
- Test restoration procedures regularly.

## 10. DNS Failover

Route 53 health checks and failover routing can direct traffic to the DR region when the primary endpoint is unhealthy.

Example:

```text
Users
  |
  v
Route 53
  |
  +-------------------+
  |                   |
  v                   v
Primary Region       DR Region
us-east-1            us-west-2
  |                   |
Active EKS          Warm Standby
```

Failover must be coordinated with database promotion and application readiness. DNS health checks alone do not guarantee that the DR application is ready to accept traffic.

DNS caching and TTLs can also affect recovery time.

## 11. Observability Architecture

Use OpenTelemetry Collector for telemetry collection and export.

| Tool | Responsibility |
|---|---|
| OpenTelemetry Collector | Collects, processes and exports telemetry |
| Prometheus | Metrics collection and alerting |
| Loki | Log aggregation |
| Jaeger | Distributed tracing |
| Grafana | Dashboards and visualization |

### Observability flow

```text
Application
    |
    v
OpenTelemetry Collector
    |
    +------------------+
    |         |        |
    v         v        v
Prometheus  Loki    Jaeger
    |         |        |
    +---------+--------+
              |
              v
           Grafana
              |
              v
         Alerts / SLOs
```

Monitor:

- API availability.
- HTTP 5xx rate.
- p95/p99 latency.
- Database replication lag.
- Pod restarts.
- EKS node health.
- S3 replication status.
- Application errors.
- RTO and RPO performance.

## 12. Multi-Window Burn-Rate Alerts

Burn-rate alerts indicate how quickly a service is consuming its error budget.

Use multiple time windows to identify sustained degradation while reducing false alarms from brief spikes.

Example error-rate query:

```promql
sum(rate(http_requests_total{
  status=~"5.."
}[5m]))
/
sum(rate(http_requests_total[5m]))
```

Define alert thresholds according to the application's availability SLO and error budget.

## 13. Failure Modes and Recovery

| Failure | Recovery |
|---|---|
| Primary AZ fails | Multi-AZ architecture continues serving |
| Primary region fails | Activate warm standby |
| Primary RDS unavailable | Promote DR replica |
| Primary S3 unavailable | Use replicated DR bucket |
| EKS cluster unavailable | Recreate or restore using Terraform and Velero |
| ArgoCD unavailable | Restore controller and reconcile Git state |
| DNS failover delayed | Check health checks, records and TTL behavior |
| Replication lag increases | Alert and assess RPO exposure |
| Central monitoring unavailable | Use independent monitoring and alert paths |

## 14. DR Game Day and Testing

Run controlled disaster recovery exercises quarterly.

Steps:

1. Select an isolated test environment.
2. Simulate primary-region unavailability.
3. Start the DR runbook.
4. Record incident detection time.
5. Record database promotion time.
6. Record EKS scaling time.
7. Record application readiness time.
8. Record DNS failover time.
9. Validate data consistency.
10. Calculate actual RTO and RPO.
11. Document failures.
12. Improve the runbook.

### RTO calculation

```text
RTO = Time service becomes operational
      - Time disaster recovery begins
```

### RPO calculation

```text
RPO = Disaster time
      - Timestamp of latest recoverable data
```

The architecture must demonstrate the targets through actual tests.

## 15. Security Architecture

- Encrypt data at rest and in transit.
- Use IAM least privilege.
- Protect database credentials.
- Use private networking.
- Secure cross-region replication roles.
- Protect Terraform state.
- Restrict DR activation permissions.
- Secure backup storage.
- Use immutable retention where appropriate.
- Audit failover operations.
- Validate recovery access.

## 16. Cost Optimization

- Use Warm Standby rather than Active-Active.
- Keep DR compute at reduced capacity.
- Scale up during recovery.
- Right-size database instances.
- Configure S3 lifecycle policies.
- Set log retention.
- Control cross-region transfer.
- Reduce unnecessary telemetry.
- Review unused resources.
- Test recovery without leaving temporary infrastructure running.

## 17. Architecture Trade-Offs

### Trade-off 1: Pilot Light vs Warm Standby

Pilot Light is cheaper but requires more work during recovery. Warm Standby costs more but reduces recovery time.

### Trade-off 2: Warm Standby vs Active-Active

Active-Active provides faster recovery and continuous regional service but increases cost and data consistency complexity.

### Trade-off 3: Centralized vs Per-Cluster Monitoring

Centralized monitoring simplifies global visibility but can create dependencies. Per-cluster Prometheus with Thanos or Mimir remote-write offers local resilience and centralized aggregation.

## 18. Five-Minute Interview Explanation

"For this fintech API, the business requires an RTO below 15 minutes and an RPO below five minutes.

I choose a Warm Standby disaster recovery strategy with us-east-1 as the primary region and us-west-2 as the DR region.

The primary region runs an active EKS cluster and Multi-AZ RDS PostgreSQL. A cross-region read replica continuously receives asynchronous database replication. S3 Cross-Region Replication copies objects to a protected DR bucket.

The DR region has pre-provisioned EKS infrastructure, Terraform configuration and ArgoCD deployment manifests.

During a regional failure, the recovery team confirms the incident, promotes the database replica, scales the DR EKS environment, validates application health and performs Route 53 failover.

OpenTelemetry collects telemetry, while Prometheus, Loki and Jaeger provide metrics, logs and distributed traces.

I select Warm Standby because it balances recovery time and cost. Finally, quarterly DR game days measure actual RTO and RPO and identify recovery gaps."

---

**Final takeaway:** Replicate critical data, automate recovery and prove RTO/RPO through regular DR exercises.
