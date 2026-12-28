# Design 2 — Enterprise CI/CD and GitOps Platform

**DevOps Winter Arc — Day 87**

## 1. Objective

Design a standardized, secure delivery platform for 50+ microservices deployed to Amazon EKS across development, staging and production.

Requirements:

- Automated CI/CD.
- Secure software supply chain.
- GitOps deployment.
- Automated rollback.
- Image signing and verification.
- Multi-team isolation.
- Centralized observability.

## 2. Requirements

| Requirement | Design |
|---|---|
| Microservices | 50+ |
| Environments | Dev, staging, production |
| Source control | GitHub |
| CI/CD | GitHub Actions |
| Container build | Docker |
| Registry | Amazon ECR |
| Compute | Amazon EKS |
| GitOps | ArgoCD |
| Security scanning | Gitleaks, SonarQube, Trivy |
| SBOM | SPDX or CycloneDX |
| Image signing | Cosign |
| Admission control | Kyverno |
| Progressive delivery | Argo Rollouts |
| Monitoring | Prometheus and Grafana |
| AWS authentication | OIDC |

## 3. High-Level Architecture

```text
                  DEVELOPERS
                       |
                       v
                GitHub Repository
                       |
                  Pull Request
                       |
                       v
                GitHub Actions
                       |
          +------------+------------+
          |            |            |
          v            v            v
       Unit Tests   Gitleaks    SonarQube
          |            |            |
          +------------+------------+
                       |
                       v
                  Docker Build
                  Git SHA Tag
                       |
                       v
                   Trivy Scan
                       |
                       v
                  SBOM Generate
                       |
                       v
                  Cosign Sign
                       |
                       v
                   Amazon ECR
                       |
                       v
               GitOps Repository PR
                       |
                       v
                    ArgoCD
                       |
             +---------+---------+
             |         |         |
             v         v         v
            DEV     STAGING     PROD
             |         |         |
             +---------+---------+
                       |
                   Amazon EKS
                       |
                 Kyverno Policy
                       |
                 Argo Rollouts
                       |
                Canary Deployment
                       |
                Prometheus SLO
                       |
                +------+------+
                |             |
                v             v
              Healthy       Failure
                |             |
                v             v
             Continue      Abort/Rollback
```

## 4. High-Level Delivery Flow

1. Developer creates a pull request.
2. GitHub Actions triggers the CI pipeline.
3. Unit tests and linting run.
4. Gitleaks scans for exposed secrets.
5. SonarQube performs static analysis.
6. Docker builds an immutable image.
7. Trivy scans the image.
8. SBOM is generated.
9. Cosign signs the image.
10. GitHub Actions authenticates to AWS using OIDC.
11. The verified image is pushed to ECR.
12. CI creates a pull request to the GitOps repository.
13. ArgoCD detects approved changes.
14. ArgoCD deploys to EKS.
15. Kyverno verifies image signatures.
16. Argo Rollouts performs Canary deployment.
17. Prometheus evaluates rollout metrics.
18. The rollout continues or is aborted.

## 5. Tool and Technology Choices

| Tool | Responsibility |
|---|---|
| GitHub | Source code and pull requests |
| GitHub Actions | CI/CD automation |
| Gitleaks | Secret detection |
| SonarQube | Static code analysis |
| Docker | Container image build |
| Trivy | Vulnerability scanning |
| SBOM | Software component inventory |
| Cosign | Container image signing |
| Amazon ECR | Image registry |
| AWS OIDC | Short-lived AWS authentication |
| Amazon EKS | Kubernetes platform |
| ArgoCD | GitOps deployment |
| Helm | Application packaging |
| Kustomize | Environment configuration |
| Kyverno | Admission policies |
| Argo Rollouts | Progressive delivery |
| Prometheus | Metrics |
| Grafana | Dashboards |

## 6. CI/CD Security Architecture

### Secret detection

Gitleaks scans source code for accidentally committed credentials.

### Static analysis

SonarQube checks:

- Bugs.
- Vulnerabilities.
- Code smells.
- Quality gate conditions.

### Vulnerability scanning

Trivy scans:

- Container images.
- Operating-system packages.
- Application dependencies.
- IaC configurations.

### SBOM generation

SBOM records the software components and dependencies included in the image.

### Image signing

Cosign signs the built image so its identity and integrity can be verified.

### Image admission

Kyverno verifies the configured signature before Kubernetes allows the workload to run.

## 7. AWS OIDC Authentication

GitHub Actions should not store long-lived AWS access keys.

Authentication flow:

```text
GitHub Actions
      |
      v
OIDC Identity Token
      |
      v
AWS STS
      |
      v
IAM Role Trust Policy
      |
      v
Temporary Credentials
      |
      v
Amazon ECR
```

Benefits:

- No static AWS access keys.
- Temporary credentials.
- Better auditability.
- Repository identity restrictions.
- Reduced credential leakage risk.

Use narrowly scoped IAM permissions and restrict the OIDC trust policy to the intended repository and workflow identity.

## 8. Kubernetes Multi-Team Isolation

For 50+ microservices, create clear namespace and ownership boundaries.

```text
                  EKS CLUSTER
                       |
          +------------+------------+
          |            |            |
          v            v            v
        Team A       Team B       Team C
       Namespace    Namespace    Namespace
          |            |            |
       Services     Services     Services
          |            |            |
         RBAC         RBAC         RBAC
      Quota        Quota        Quota
      Network      Network      Network
      Policy       Policy       Policy
```

Use:

- Namespace per team or application boundary.
- Role and RoleBinding.
- ResourceQuota.
- LimitRange.
- Default-deny NetworkPolicies.
- Explicit network allow rules.
- ServiceAccounts.
- Pod Security Admission.
- Resource requests and limits.

Namespaces alone do not provide complete security isolation. Combine them with RBAC, network controls and admission policies.

## 9. Scaling Strategy

### CI/CD scaling

- Use ephemeral runners.
- Cache dependencies.
- Cache Docker layers.
- Run independent jobs in parallel.
- Use reusable workflow templates.
- Limit unnecessary image rebuilds.

### EKS scaling

- HPA scales application Pods.
- Karpenter provisions nodes.
- ResourceQuota prevents team resource exhaustion.
- Requests and limits protect cluster capacity.
- Cluster capacity is planned for deployment surges.

## 10. High Availability Strategy

- Run EKS across multiple AZs.
- Maintain multiple replicas for critical workloads.
- Use highly available registry and Git repository access.
- Use redundant ArgoCD components where appropriate.
- Configure Prometheus monitoring and alerting.
- Use GitOps repositories as the desired-state source.
- Maintain a tested rollback process.

Existing application Pods can continue running during an ArgoCD outage, but new reconciliation and deployments may be delayed.

## 11. Progressive Delivery Strategy

### Canary deployment

```text
Version 1: 100%
       |
       v
Version 2: 5%
       |
   Check metrics
       |
       v
Version 2: 25%
       |
   Check metrics
       |
       v
Version 2: 50%
       |
   Check metrics
       |
       v
Version 2: 100%
```

Prometheus monitors error rate, latency and other rollout health metrics.

Example error-rate query:

```promql
sum(rate(http_requests_total{
  status=~"5.."
}[5m]))
/
sum(rate(http_requests_total[5m]))
```

If the configured health threshold is breached, Argo Rollouts can abort the Canary.

## 12. Observability Strategy

Monitor:

- CI job success and duration.
- Deployment frequency.
- Failed deployment rate.
- Rollback frequency.
- Pod restarts.
- CPU and memory.
- HTTP 5xx errors.
- p95 and p99 latency.
- Canary health.
- ArgoCD synchronization status.
- Registry and image scanning results.

Use Prometheus and Grafana for metrics and dashboards, with centralized logs and traces where required.

## 13. Failure Modes and Recovery

| Failure | Recovery |
|---|---|
| Gitleaks detects secret | Block pipeline and rotate exposed credential |
| SonarQube gate fails | Fix code-quality/security issues |
| Trivy finds critical CVE | Remediate dependency or use approved time-bound exception |
| Cosign signing fails | Stop artifact promotion |
| Kyverno rejects image | Verify image digest and signature identity |
| Canary error rate increases | Abort rollout and restore previous healthy version |
| ArgoCD unavailable | Existing workloads continue; restore controller |
| ECR unavailable | Use registry recovery and ensure running workloads have required images |
| GitOps PR rejected | Review deployment configuration and policy checks |

## 14. Disaster Recovery Strategy

- Back up GitOps configuration.
- Protect source repositories.
- Maintain infrastructure-as-code definitions.
- Maintain EKS backup and restoration procedures.
- Replicate critical container artifacts where needed.
- Preserve image digests and signatures.
- Maintain ArgoCD recovery procedures.
- Test deployment restoration in a secondary environment.

## 15. Cost Optimization

- Reuse standardized CI workflows.
- Cache dependencies and Docker layers.
- Use ephemeral runners.
- Right-size EKS worker nodes.
- Use Spot capacity for suitable workloads.
- Configure ECR lifecycle policies.
- Control log retention.
- Reduce Prometheus metric cardinality.
- Avoid unnecessary image rebuilds.
- Consolidate platform services where isolation permits.

## 16. Architecture Trade-Offs

### Trade-off 1: GitHub Actions vs Jenkins

GitHub Actions has native GitHub integration and less infrastructure maintenance. Jenkins provides extensive customization but requires more operational management.

### Trade-off 2: Shared EKS vs Separate EKS Clusters

A shared cluster reduces cost but requires strong multi-team isolation. Separate clusters offer stronger isolation but increase management and infrastructure cost.

### Trade-off 3: Canary vs Rolling Deployment

Canary reduces the risk of releasing a faulty version but requires metrics, traffic control and rollout management. Rolling deployment is simpler but provides less controlled exposure.

## 17. Five-Minute Interview Explanation

"For this architecture, I am designing a standardized delivery platform for more than 50 microservices across development, staging and production.

Developers create pull requests in GitHub, and GitHub Actions runs unit tests, Gitleaks and SonarQube. Docker builds an image tagged with the Git commit SHA. Trivy scans the image, an SBOM is generated and Cosign signs the artifact.

GitHub Actions uses OIDC to authenticate to AWS without long-lived access keys and pushes the verified image to ECR.

The pipeline then creates a pull request in the GitOps repository. ArgoCD detects approved changes and reconciles EKS. Kyverno verifies image signatures before admission, while Argo Rollouts performs Canary deployment.

Prometheus evaluates rollout health and automatically aborts unhealthy releases.

For team isolation, I use namespaces, RBAC, ResourceQuota and NetworkPolicies. I optimize costs through reusable pipelines, caching and right-sized Kubernetes capacity.

The objective is secure, repeatable and observable application delivery with controlled rollbacks."

---

**Final takeaway:** Build once, verify the artifact, deploy through GitOps and monitor every release.
