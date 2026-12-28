# Design 1 — Highly Available Global Web Platform

**DevOps Winter Arc — Day 87**

## 1. Objective

Design a production-grade AWS platform for a SaaS application serving 10,000 requests per second with:

- 99.95% availability SLO.
- Strict network isolation.
- Zero-downtime deployments.
- High availability across three Availability Zones.
- Scalable application compute.
- Reliable database and caching architecture.
- Centralized monitoring and alerting.

## 2. Requirements and SLOs

| Requirement | Design |
|---|---|
| Traffic | 10,000 requests/second |
| Availability | 99.95% SLO |
| Compute | Private EKS |
| Availability Zones | Three AZs |
| Load balancing | Application Load Balancer |
| CDN | CloudFront |
| DNS | Route 53 |
| Security | AWS WAF, IAM, NetworkPolicies |
| Database | Multi-AZ RDS PostgreSQL |
| Cache | ElastiCache Redis |
| Static assets | Amazon S3 |
| Deployment | Rolling, Blue/Green or Canary |

A 99.95% monthly availability target allows approximately 21.6 minutes of downtime in a 30-day month.

## 3. High-Level Architecture

```text
                     GLOBAL USERS
                          |
                          v
                    Amazon Route53
                          |
                          v
                    CloudFront CDN
                          |
                       AWS WAF
                          |
                          v
                 Public Application ALB
                       TLS 1.3
                          |
          +---------------+---------------+
          |               |               |
          v               v               v
        AZ-1            AZ-2            AZ-3
      Private EKS     Private EKS     Private EKS
       Worker          Worker          Worker
          |               |               |
          +---------------+---------------+
                          |
                   Kubernetes Services
                          |
             +------------+------------+
             |                         |
             v                         v
       ElastiCache Redis            RDS Proxy
             |                         |
             v                         v
         Read Cache             RDS PostgreSQL
                                       |
                                  Read Replicas

             +-------------------------+
             |
             v
         Amazon S3
       Static Assets

       Secrets Manager
       Application Secrets
```

## 4. High-Level Request Flow

1. Users access the SaaS application.
2. Route 53 resolves the application domain.
3. CloudFront serves cached static content.
4. AWS WAF filters malicious requests.
5. ALB routes requests to healthy application targets.
6. EKS Pods process application requests in private subnets.
7. Redis serves frequently accessed data.
8. RDS PostgreSQL handles persistent relational data.
9. S3 stores static assets and application objects.
10. Secrets Manager supplies application credentials.

## 5. Tool and Technology Choices

| Component | Technology | Purpose |
|---|---|---|
| DNS | Route 53 | DNS resolution and routing |
| CDN | CloudFront | Edge caching |
| Security | AWS WAF | Web attack protection |
| Load balancing | ALB | HTTP/HTTPS traffic distribution |
| Compute | EKS | Container orchestration |
| Pod scaling | HPA | Horizontal Pod scaling |
| Node scaling | Karpenter | Worker node provisioning |
| Cache | ElastiCache Redis | Reduce database reads |
| Database | RDS PostgreSQL | Persistent data |
| Connection pooling | RDS Proxy | Manage database connections |
| Storage | S3 | Object and static asset storage |
| Secrets | Secrets Manager | Credential management |
| Monitoring | Prometheus and Grafana | Metrics and dashboards |

## 6. Scaling Strategy

### Application scaling

Use Kubernetes HPA to scale Pods according to CPU, memory or custom metrics.

### Node scaling

Use Karpenter to provision additional worker nodes when Pods cannot be scheduled due to insufficient capacity.

### Caching

Use CloudFront for static content and Redis for frequently requested application data.

### Database scaling

- Use read replicas for eligible read workloads.
- Use RDS Proxy for connection management.
- Optimize SQL queries and indexes.
- Monitor database CPU, connections and IOPS.

The assignment proposes absorbing 80% or more of read traffic through CloudFront and Redis. Treat this as a performance target to validate through load testing.

## 7. High Availability Strategy

- Deploy stateless compute across three AZs.
- Use a Multi-AZ Application Load Balancer.
- Use Multi-AZ RDS.
- Maintain sufficient replicas across AZs.
- Configure readiness and liveness probes.
- Configure PodDisruptionBudgets.
- Use independent NAT Gateways per AZ where required.
- Configure graceful application shutdown.
- Use health checks and automatic recovery.

### PodDisruptionBudget example

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: web-pdb
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: web
```

This protects against excessive voluntary disruption. It does not prevent all involuntary failures.

## 8. Security Architecture

### Network security

- Public subnets contain internet-facing ALB resources.
- Application worker nodes remain in private subnets.
- Restrict security-group ingress and egress.
- Use NetworkPolicies for Pod-to-Pod restrictions.
- Use VPC Endpoints for eligible AWS service traffic.

### Identity and access

- Use IAM roles for workloads.
- Apply Kubernetes RBAC.
- Use least-privilege permissions.
- Avoid static credentials.

### Data security

- Encrypt RDS and S3.
- Use TLS for application communication.
- Store credentials in Secrets Manager or Vault.
- Rotate sensitive credentials.
- Enable database backups.

## 9. Observability Strategy

Use Prometheus and Grafana.

Monitor:

- HTTP request rate.
- HTTP 5xx errors.
- p95 and p99 latency.
- CPU and memory.
- Pod restarts.
- HPA scaling activity.
- Node health.
- Redis hit ratio.
- Database connections.
- Database latency.
- ALB target health.

Configure alerts for SLO violations, elevated error rates and resource exhaustion.

## 10. Failure Modes and Recovery

| Failure | Recovery |
|---|---|
| Pod crashes | Kubernetes replaces the Pod |
| Worker node fails | Reschedule Pods onto healthy nodes if capacity is available |
| One AZ fails | ALB routes to healthy AZs |
| Redis fails | Use controlled fallback or degraded application mode |
| RDS primary fails | Multi-AZ failover |
| Traffic spike | HPA and Karpenter scale capacity |
| NAT Gateway fails | Other AZs use independent NAT paths |
| Application release fails | Roll back to the previous healthy version |

### Single AZ outage

1. Health checks detect unhealthy targets.
2. ALB stops sending traffic to affected targets.
3. Other AZs continue serving requests.
4. Kubernetes reschedules workloads when possible.
5. Autoscaling adds capacity if necessary.
6. Monitoring confirms service recovery.

## 11. Disaster Recovery Strategy

- Enable automated RDS backups.
- Configure point-in-time recovery.
- Enable S3 versioning.
- Consider cross-region S3 replication.
- Store Terraform infrastructure configuration in version control.
- Maintain application deployment manifests.
- Test restoration procedures.
- Define business RTO and RPO.

Multi-AZ availability protects against AZ failures. It is not a substitute for a regional disaster recovery strategy.

## 12. Cost Optimization

- Use CloudFront caching.
- Use S3 Gateway VPC Endpoint.
- Use appropriate ECR and Secrets Manager VPC Endpoints.
- Right-size Pods and nodes.
- Use Spot capacity for interruption-tolerant workloads.
- Use Savings Plans for predictable baseline compute.
- Configure log retention.
- Reduce unnecessary cross-AZ traffic.
- Monitor NAT Gateway charges.
- Review unused infrastructure.

## 13. Architecture Trade-Offs

### Trade-off 1: ECS vs EKS

ECS is suitable for smaller teams wanting lower operational overhead. EKS is suitable for multi-team Kubernetes environments requiring GitOps and a broad Kubernetes ecosystem.

### Trade-off 2: One NAT Gateway vs NAT per AZ

One NAT Gateway reduces cost but introduces an AZ dependency. NAT per AZ improves availability and isolation but increases cost.

### Trade-off 3: Redis vs Direct Database Reads

Redis reduces database pressure but introduces cache invalidation, consistency and operational complexity.

## 14. Five-Minute Interview Explanation

"For this SaaS platform, the requirements are 10,000 requests per second and 99.95% availability.

I use Route 53 for DNS, CloudFront for edge caching and AWS WAF for security. An Application Load Balancer distributes requests across three Availability Zones.

The application runs on private EKS worker nodes. HPA scales Pods and Karpenter provisions additional nodes. Redis reduces frequently repeated database reads, while Multi-AZ RDS PostgreSQL provides persistent relational storage.

I use private networking, IAM least privilege, encryption, Secrets Manager and NetworkPolicies for security.

Prometheus and Grafana monitor application health, latency, errors and resource consumption.

For failures, I use multi-AZ redundancy, health checks, PodDisruptionBudgets and automated scaling. Finally, I optimize costs using caching, VPC Endpoints, right-sized resources and appropriate retention policies.

The main design principle is to remove single points of failure while balancing availability, security and cost."

---

**Final takeaway:** Design for high availability, isolate workloads and scale according to demand.
