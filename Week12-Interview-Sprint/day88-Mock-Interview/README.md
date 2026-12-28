# DAY 88 — FULL MOCK TECHNICAL INTERVIEW & PORTFOLIO AUDIT

## DevOps Winter Arc — Interview Sprint

![DevOps](https://img.shields.io/badge/Track-DevOps-blue?style=flat-square)
![AWS](https://img.shields.io/badge/Cloud-AWS-orange?style=flat-square)
![Kubernetes](https://img.shields.io/badge/Platform-Kubernetes-326CE5?style=flat-square)
![Interview](https://img.shields.io/badge/Focus-Mock%20Interview-success?style=flat-square)
![Duration](https://img.shields.io/badge/Duration-90%20Minutes-purple?style=flat-square)
![Cost](https://img.shields.io/badge/Cloud%20Cost-Zero-brightgreen?style=flat-square)

**Assignment:** 90-Minute End-to-End Simulation, Self-Scoring and GitHub Portfolio Polish.

---

# 1. Objective

Day 88 is a complete senior-level DevOps technical interview simulation combined with a resume and GitHub portfolio audit.

The objective is to simulate a realistic 90-minute technical interview under strict time limits.

The exercise combines:

- Rapid-fire DevOps fundamentals.
- Linux and AWS troubleshooting.
- Kubernetes troubleshooting.
- Terraform and Infrastructure as Code.
- CI/CD and GitOps.
- Production incident response.
- System design and architecture.
- Security and observability.
- Flagship project explanation.
- Resume improvement.
- GitHub repository auditing.
- Interview self-scoring.

The main goal is to demonstrate technical knowledge, structured problem-solving, communication skills and production engineering judgment.

**Execution mode:** Local and offline.

**Cloud requirement:** No AWS resources are required.

**Expected duration:** 90 minutes for the mock interview, followed by portfolio auditing and self-evaluation.

---

# 2. Project Structure

Create the following project directory:

```text
day88-mock-interview/
│
├── README.md
│
├── scorecard.md
│
└── portfolio-audit.md
```

### File descriptions

| File | Purpose |
|---|---|
| README.md | Complete Day 88 assignment guide and reference |
| scorecard.md | Interview scores, weak areas and improvement plan |
| portfolio-audit.md | Resume and GitHub portfolio audit results |

The README contains the assignment instructions, interview preparation material and reference answers. The two supporting files record your actual interview performance and portfolio audit results.

---

# 3. The 90-Minute Full Mock Interview Structure

The interview consists of four timed rounds.

Use a timer for each block and answer questions aloud.

If possible, record your answers using your phone or laptop so you can review:

- Filler words.
- Speaking speed.
- Clarity.
- Confidence.
- Technical accuracy.
- Unnecessary explanations.
- Ability to handle follow-up questions.

## Interview schedule

| Round | Time | Focus Area | Pass Standard |
|---|---:|---|---|
| Round 1 | 15 minutes | Introduction and flagship project pitch | Clear three-minute project walkthrough |
| Round 2 | 20 minutes | Rapid-fire cross-domain Q&A | Direct and accurate answers |
| Round 3 | 25 minutes | Live production incident triage | Calm and structured troubleshooting |
| Round 4 | 30 minutes | Mini system design whiteboard | Clear architecture and trade-off explanation |
| **Total** | **90 minutes** | | |

## Important interview rule

Never pause the timer to search for an answer.

If you get stuck, say:

"I would verify the exact flag in the documentation, but conceptually here is how I approach it."

This demonstrates that you understand the engineering process even when you cannot immediately recall an exact command or option.

---

# 4. Round 1 — Introduction and Flagship Project Pitch

**Duration: 15 minutes**

## 4.1 Objective

Demonstrate your ability to introduce yourself professionally and explain one important DevOps project clearly.

Your project explanation should cover:

1. Business goal.
2. Architecture.
3. Technology selection.
4. Security.
5. Deployment process.
6. Failure modes.
7. Results and lessons learned.

## 4.2 Self-introduction preparation

Use this structure:

- Brief technical introduction.
- Linux and AWS knowledge.
- Docker and Kubernetes experience.
- Terraform and CI/CD knowledge.
- Security and monitoring experience.
- Relevant projects and learning outcomes.

### Example introduction

"I have been developing my skills in DevOps engineering, focusing on Linux administration, AWS infrastructure, Docker, Kubernetes, Terraform and CI/CD automation.

I have worked on practical projects involving infrastructure provisioning, container orchestration, GitOps, monitoring and DevSecOps practices.

My main focus is understanding how production systems are designed, deployed, secured and troubleshot.

I am particularly interested in automation, reliability, infrastructure management and building secure delivery pipelines."

Adjust the introduction according to your actual experience. Clearly distinguish training projects, personal labs and professional experience.

## 4.3 Flagship project pitch

Prepare one project that you can explain in approximately three minutes.

Recommended explanation structure:

| Stage | What to explain |
|---|---|
| Business problem | What problem did the project solve? |
| Architecture | What components were used? |
| Technology | Why were those tools selected? |
| Security | What controls were implemented? |
| Deployment | How was the application delivered? |
| Failure handling | How were deployment and infrastructure failures handled? |
| Results | What was achieved or measured? |

## 4.4 Follow-up questions

Practise these questions:

1. Why did you select these technologies?
2. What was the most difficult technical problem?
3. How did you troubleshoot failures?
4. What security controls did you implement?
5. How would you improve the architecture?
6. What would happen if a deployment failed?
7. How would you scale the project?
8. What would you change before using the project in production?

**Pass standard:** Deliver a clear three-minute walkthrough covering business goal, architecture, security and failure modes.

---

# 5. Round 2 — Rapid-Fire Cross-Domain Q&A

**Duration: 20 minutes**

Answer all ten questions aloud.

**Maximum time per question: 90 seconds.**

The questions cover:

- Linux.
- AWS.
- Kubernetes.
- Terraform.
- CI/CD.
- Monitoring.
- DevSecOps.
- GitOps.
- Infrastructure troubleshooting.

## Question 1 — Trace code from GitHub to Amazon EKS

**Question:**

A developer pushes code to GitHub. Trace every single step until a user's HTTPS request reaches the new container in Amazon EKS.

### Answer

1. Developer pushes code to GitHub.
2. GitHub Actions triggers the CI workflow.
3. Pipeline checks out the source code.
4. Unit tests and linting execute.
5. Gitleaks and SonarQube perform security and code-quality checks.
6. Docker builds the container image.
7. Trivy scans the image.
8. An SBOM is generated.
9. Cosign signs the image.
10. GitHub Actions authenticates to AWS through OIDC.
11. The image is pushed to Amazon ECR.
12. CI updates the GitOps repository with the image digest.
13. ArgoCD detects the approved change.
14. ArgoCD deploys the updated workload to EKS.
15. Kyverno validates the configured admission policies.
16. Kubernetes schedules the Pod on a suitable node.
17. Readiness probes confirm application availability.
18. A user's HTTPS request passes through DNS, optional CloudFront and WAF, and the Application Load Balancer.
19. The Kubernetes Service routes traffic to a healthy application Pod.

### Key concepts

- CI/CD.
- Immutable container images.
- OIDC.
- Amazon ECR.
- GitOps.
- ArgoCD.
- Kubernetes Services.
- Ingress or ALB integration.
- Image verification.

**Interview takeaway:** Build once, verify the artifact and promote the same image digest through environments.

---

## Question 2 — NetworkPolicies, Security Groups and IAM/IRSA

**Question:**

How do Kubernetes NetworkPolicies, AWS Security Groups and IAM/IRSA each protect different layers of an EKS workload?

### Answer

These mechanisms operate at different security layers.

**Kubernetes NetworkPolicies**

- Control allowed Pod ingress and egress traffic.
- Restrict Pod-to-Pod communication.
- Require a CNI that supports and enforces NetworkPolicies.

**AWS Security Groups**

- Control network traffic at AWS network-interface boundaries.
- Define allowed inbound and outbound traffic.
- Are stateful.

**IAM and IRSA**

- IAM controls permissions to AWS APIs and resources.
- IRSA associates a Kubernetes ServiceAccount with an IAM role through OIDC federation.
- Provides workload-specific AWS permissions.

### Key takeaway

NetworkPolicies control Kubernetes network communication, Security Groups protect AWS network interfaces and IAM controls AWS API authorization.

---

## Question 3 — Terraform apply fails halfway

**Question:**

A Terraform apply fails halfway through creating a VPC and EKS cluster. What happens to the state file, and how do you recover safely?

### Answer

Terraform tracks resources in its state file.

If an apply fails:

- Some infrastructure resources may already have been created.
- Terraform generally records successfully completed resource operations in state when it can.
- The overall apply can fail even though some infrastructure remains.
- The state and real infrastructure must be inspected before another apply.

### Recovery process

1. Inspect Terraform output and error messages.
2. Check the remote backend and lock status.
3. Inspect the existing Terraform state.
4. Run `terraform plan`.
5. Compare state with actual infrastructure.
6. Correct the original failure.
7. Import resources only if they exist but are missing from state.
8. Run another plan.
9. Apply only after reviewing the proposed changes.

Useful commands:

```bash
terraform init

terraform state list

terraform plan

terraform state show <resource-address>

terraform apply
```

If state is missing or corrupted, investigate versioned backend recovery and restore a suitable state version carefully.

### Key takeaway

Never delete, manually edit or replace Terraform state as the first troubleshooting step.

---

## Question 4 — Linux disk space problem

**Question:**

Your Linux node has 40% free disk space in `df -h`, yet containers fail to write logs. What two things do you check next?

### Answer

First, check inode exhaustion.

```bash
df -i
```

A filesystem can have free disk blocks but no available inodes.

Second, inspect mount status, permissions and storage restrictions.

```bash
findmnt

mount

ls -ld /var/log
```

Other checks include:

- Read-only filesystem.
- Directory permissions.
- Filesystem quotas.
- Container storage limits.
- Container runtime errors.
- Deleted but still-open files.

### Key takeaway

Free disk capacity does not guarantee that the filesystem can create new files.

---

## Question 5 — Trivy and Kyverno pass but Falco alerts

**Question:**

Why can a Pod pass all Trivy and Kyverno checks at deploy time yet still trigger a Falco alert in production?

### Answer

The tools operate at different security stages.

**Trivy**

- Scans container images.
- Detects known vulnerabilities.
- Scans dependencies and supported configuration files.

**Kyverno**

- Enforces Kubernetes admission and policy rules.
- Can verify image signatures and workload configuration.

**Falco**

- Monitors runtime behavior.
- Detects suspicious processes, file access and system activity.
- Can identify behavior that only appears after the application starts.

A workload may pass build-time and admission-time checks but later execute suspicious or unexpected activity.

### Key takeaway

Image scanning and admission control do not replace runtime security monitoring.

---

## Question 6 — Prometheus, Loki and OpenTelemetry traces

**Question:**

Compare Prometheus metrics, Loki logs and OpenTelemetry traces. Which one do you open first during a 504 timeout outage?

### Answer

**Prometheus**

- Collects and queries metrics.
- Helps identify error rates, latency and resource saturation.

**Loki**

- Aggregates logs.
- Helps inspect application and infrastructure events.

**OpenTelemetry traces**

- Represent requests across distributed services.
- Help identify slow downstream dependencies and request paths.
- Can export traces to a backend such as Jaeger or another compatible tracing platform.

### Recommended investigation order

1. Start with Prometheus to identify the scope and timing of the outage.
2. Inspect distributed traces to locate slow services or dependencies.
3. Review Loki logs to understand the underlying errors.

### Key takeaway

Metrics show what is wrong, traces show where and logs help explain why.

---

## Question 7 — Three rollback methods

**Question:**

What is the difference between a Blue/Green rollback, a GitOps `git revert` and a Kubernetes `kubectl rollout undo`?

### Answer

**Blue/Green rollback**

Traffic is switched back to the previous healthy environment.

**GitOps git revert**

A new Git commit reverses a previous configuration change.

ArgoCD then reconciles the cluster to the reverted desired state.

**kubectl rollout undo**

Reverts a Kubernetes Deployment to an earlier rollout revision.

Example:

```bash
kubectl rollout undo deployment/checkout \
  -n production
```

### Important distinction

In GitOps-managed clusters, manually changing the Deployment may be overwritten by ArgoCD reconciliation. Correct the Git desired state as well.

### Key takeaway

Use the rollback method appropriate to the deployment architecture and preserve the GitOps source of truth.

---

## Question 8 — Rotate leaked database credentials

**Question:**

How do you rotate a leaked database password in production with minimal downtime using HashiCorp Vault or AWS Secrets Manager?

### Answer

1. Treat the credential as compromised.
2. Investigate potential unauthorized access.
3. Create a replacement credential using the supported database rotation process.
4. Update Vault or Secrets Manager.
5. Refresh application workloads using a controlled strategy.
6. Verify database connectivity.
7. Revoke the old credential.
8. Review audit logs.
9. Investigate how the secret was exposed.

### Important considerations

- Secret-store updates do not automatically guarantee that running Pods refresh credentials.
- Applications may need to restart or reload credentials.
- Connection pools must be handled carefully.
- Database support for multiple simultaneous credentials should be considered.

### Key takeaway

Rotate, propagate, verify and revoke. Do not simply change a password and assume all workloads have updated.

---

## Question 9 — AWS bill doubled after launching EKS

**Question:**

Your AWS bill doubled after launching a new EKS cluster. Name the top three line items you audit first.

### Answer

**1. EC2 compute**

Check:

- Worker node instance sizes.
- Number of nodes.
- Unused node capacity.
- Over-provisioned workloads.

**2. NAT Gateway**

Check:

- NAT Gateway hourly charges.
- Data processing charges.
- Unnecessary internet egress.
- Missing suitable VPC Endpoints.

**3. Storage and networking**

Check:

- EBS volumes.
- Load Balancers.
- Cross-AZ data transfer.
- Unused persistent volumes.

Also inspect:

- EKS cluster charges.
- CloudWatch log ingestion.
- Observability infrastructure.
- ECR storage.
- Unused resources.

Use AWS Cost Explorer and cost allocation tags to confirm the actual source of the increase.

### Key takeaway

Investigate real billing data instead of guessing which service is expensive.

---

## Question 10 — Onboard a junior engineer

**Question:**

If you had to onboard a junior engineer to your DevOps platform in one week, which three runbooks or documents would you hand them first?

### Answer

**1. Architecture and access guide**

- Platform architecture.
- Environment details.
- Network architecture.
- Access procedures.
- IAM and security standards.

**2. Deployment and rollback runbook**

- CI/CD workflow.
- Release process.
- GitOps deployment.
- Validation.
- Rollback procedures.

**3. Production incident troubleshooting runbook**

- Monitoring dashboards.
- Alert handling.
- Common failure scenarios.
- Troubleshooting commands.
- Escalation procedures.

### Key takeaway

A junior engineer should first understand the platform, learn how to deploy safely and know how to respond to incidents.

---

# 6. Round 3 — Live Production Incident Triage

**Duration: 25 minutes**

## 6.1 Incident scenario

The assignment provides this production incident:

"Immediately after a Friday afternoon release, checkout error rates jump to 18% (HTTP 502/504), Kubernetes Pods are restarting with Exit Code 137, and RDS CPU hits 95%. Walk me through your first 10 minutes as the on-call DevOps engineer."

This scenario tests production troubleshooting, incident management and decision-making.

## 6.2 Understand the symptoms

| Symptom | Possible meaning |
|---|---|
| HTTP 502 | Invalid upstream response or connection failure |
| HTTP 504 | Upstream timeout |
| Exit Code 137 | Process received SIGKILL |
| RDS CPU 95% | High database resource utilization |
| Issue immediately after release | Possible deployment regression |

Exit Code 137 is commonly associated with OOM termination, but the exact termination reason must be verified.

## 6.3 First 10 minutes troubleshooting sequence

### Minute 0–1: Incident declaration

- Acknowledge the incident.
- Confirm customer impact.
- Identify affected service.
- Notify the incident response channel.
- Assign an incident lead.

### Minute 1–2: Golden Signals

Check:

- Request rate.
- Error rate.
- Latency.
- Saturation.

Compare metrics before and after the release.

### Minute 2–3: Recent deployment changes

Investigate:

- Deployment revision.
- Release timestamp.
- Image digest.
- Configuration changes.
- Database migrations.
- Feature flags.

### Minute 3–5: Kubernetes investigation

Check:

- Pod restarts.
- OOMKilled status.
- Memory limits.
- Memory requests.
- Node pressure.
- Readiness and liveness probes.
- Container logs.

### Minute 5–7: Application and database investigation

Check:

- Application logs.
- RDS CPU.
- Database connections.
- Query latency.
- Slow queries.
- Lock waits.
- Connection pool saturation.

### Minute 7–8: Mitigation

- Stop further rollout if appropriate.
- Roll back the release if evidence supports it.
- Disable a problematic feature if safe.
- Protect database capacity.
- Reduce unnecessary traffic if required.

### Minute 8–10: Recovery verification

- Confirm error rate decreases.
- Verify Pod stability.
- Check RDS CPU and connections.
- Validate checkout transactions.
- Communicate recovery status.

## 6.4 Kubernetes troubleshooting commands

Check Pods:

```bash
kubectl get pods -n production -o wide
```

Inspect a Pod:

```bash
kubectl describe pod <pod-name> -n production
```

Check previous container logs:

```bash
kubectl logs <pod-name> \
  -n production \
  --previous
```

Check events:

```bash
kubectl get events -n production \
  --sort-by='.lastTimestamp'
```

Check resource utilization:

```bash
kubectl top pods -n production

kubectl top nodes
```

Check Deployment rollout history:

```bash
kubectl rollout history deployment/checkout \
  -n production
```

Check rollout status:

```bash
kubectl rollout status deployment/checkout \
  -n production
```

## 6.5 Understanding Exit Code 137

Exit Code 137 commonly means the process was terminated by SIGKILL.

A frequent Kubernetes cause is an out-of-memory kill.

Verify the actual termination reason:

```bash
kubectl describe pod <pod-name> -n production
```

Look for:

```text
Reason: OOMKilled
Exit Code: 137
```

If confirmed, investigate:

- Memory limits.
- Memory requests.
- Actual memory consumption.
- Application memory leaks.
- Traffic increase.
- Cache size.
- Node memory pressure.

Do not blindly increase memory limits without understanding why memory consumption increased.

## 6.6 RDS investigation

Inspect:

- CPU utilization.
- Database connections.
- Freeable memory.
- Read/write IOPS.
- Query latency.
- Disk queue depth.
- Lock waits.
- Slow queries.

Potential causes:

- Inefficient SQL queries.
- Excessive connections.
- Connection pool misconfiguration.
- Database locks.
- New application queries.
- Increased traffic.

Possible mitigations include correcting application behavior, reducing unnecessary queries, using connection pooling and safely rolling back the problematic release.

## 6.7 Rollback

For a Deployment managed directly through kubectl:

```bash
kubectl rollout undo deployment/checkout \
  -n production
```

Check:

```bash
kubectl rollout status deployment/checkout \
  -n production
```

For GitOps-managed applications, revert the faulty GitOps change and allow ArgoCD to reconcile the previous desired state.

Check database migration compatibility before rolling back application code.

## 6.8 Incident interview answer

"I would first declare the incident and establish customer impact. I would check the Golden Signals, particularly the checkout error rate, latency, request volume and resource saturation.

Because the issue started immediately after a release, I would identify the deployment revision and compare it with the previous healthy version.

Next, I would inspect Kubernetes Pods, restart counts, events and previous logs. Exit Code 137 indicates SIGKILL and may indicate OOM, so I would verify whether the termination reason is OOMKilled and inspect memory usage and limits.

In parallel, I would investigate RDS CPU, connections, query latency and slow queries to identify whether the release increased database pressure.

If evidence links the problem to the new release, I would stop further rollout and restore the last known-good version through the appropriate deployment or GitOps rollback process.

Finally, I would verify application health, database recovery and successful checkout transactions, preserve evidence and conduct root-cause analysis."

---

# 7. Round 4 — Mini System Design Whiteboard

**Duration: 30 minutes**

## 7.1 Assignment prompt

"Design a secure, multi-environment AWS + Kubernetes delivery platform for 15 microservices with zero-downtime rollouts, centralized logging/metrics, and an RTO under 30 minutes."

## 7.2 Clarify requirements

Ask:

1. How many users and requests per second?
2. Which environments are required?
3. What are the availability and latency SLOs?
4. Does the 30-minute RTO cover a cluster, AZ or regional failure?
5. What is the required RPO?
6. Are there compliance or data residency requirements?
7. What is the infrastructure budget?

### Working assumptions

| Requirement | Design |
|---|---|
| Microservices | 15 |
| Environments | Dev, staging, production |
| Compute | Amazon EKS |
| CI/CD | GitHub Actions |
| Registry | Amazon ECR |
| GitOps | ArgoCD |
| Deployment | Canary or Blue/Green |
| Metrics | Prometheus |
| Dashboards | Grafana |
| Logs | Loki or another centralized logging platform |
| Security | IAM, RBAC, NetworkPolicies, image verification |
| RTO | Under 30 minutes |

## 7.3 High-level architecture

```text
                 DEVELOPERS
                      |
                      v
               GitHub Repository
                      |
                      v
                GitHub Actions
                      |
          +-----------+-----------+
          |           |           |
          v           v           v
        Tests     Gitleaks    SonarQube
          |           |           |
          +-----------+-----------+
                      |
                      v
                 Docker Build
                      |
                      v
                  Trivy Scan
                      |
                      v
                 SBOM + Cosign
                      |
                      v
                  Amazon ECR
                      |
                      v
               GitOps Repository
                      |
                      v
                    ArgoCD
                      |
           +----------+----------+
           |          |          |
           v          v          v
          DEV      STAGING      PROD
           |          |          |
           +----------+----------+
                      |
                   Amazon EKS
                      |
                    Kyverno
                      |
                 Argo Rollouts
                      |
              Canary / Blue-Green
                      |
                      v
                Application Pods
                      |
                      v
             Prometheus + Grafana
                      |
               Centralized Logs
```

## 7.4 Technology choices

| Layer | Technology | Purpose |
|---|---|---|
| Source control | GitHub | Code and version control |
| CI/CD | GitHub Actions | Automated builds and tests |
| Secret scanning | Gitleaks | Credential detection |
| Code analysis | SonarQube | Static analysis |
| Image scanning | Trivy | Vulnerability detection |
| Registry | Amazon ECR | Container image storage |
| Image signing | Cosign | Artifact integrity |
| GitOps | ArgoCD | Desired-state reconciliation |
| Compute | Amazon EKS | Kubernetes orchestration |
| Admission | Kyverno | Policy enforcement |
| Progressive delivery | Argo Rollouts | Canary and Blue/Green |
| Metrics | Prometheus | Metrics collection |
| Dashboards | Grafana | Visualization |
| Logging | Loki | Centralized logs |

## 7.5 Multi-environment configuration

Suggested GitOps repository:

```text
gitops-repository/
│
├── base/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── configmap.yaml
│
└── overlays/
    ├── dev/
    ├── staging/
    └── production/
```

Promote the same verified image digest through all environments.

Use environment-specific configurations and secrets.

Production promotion should require the appropriate approval.

## 7.6 Zero-downtime deployment

Use Canary deployment:

```text
Current Version: 100%
          |
          v
New Version: 5%
          |
      Health Checks
          |
          v
New Version: 25%
          |
      Metric Checks
          |
          v
New Version: 50%
          |
      Metric Checks
          |
          v
New Version: 100%
```

Monitor:

- HTTP 5xx error rate.
- p95 latency.
- Pod readiness.
- Pod restarts.
- Resource saturation.
- Application availability.

Abort the rollout when configured health conditions fail.

Blue/Green is another option: maintain the old healthy environment and switch traffic only after the new version passes validation.

## 7.7 Centralized observability

Use:

- Prometheus for metrics.
- Grafana for dashboards.
- Loki for centralized logs.
- OpenTelemetry for telemetry collection and distributed traces where required.

Important monitoring areas:

- Application availability.
- Request rate.
- HTTP 5xx errors.
- p95 and p99 latency.
- CPU and memory.
- Pod restarts.
- Deployment status.
- Database health.
- Node health.

## 7.8 Security

- Use IAM least privilege.
- Use OIDC for GitHub Actions authentication.
- Apply Kubernetes RBAC.
- Use NetworkPolicies.
- Keep worker nodes private.
- Use Secrets Manager or Vault.
- Scan images with Trivy.
- Sign images with Cosign.
- Verify signatures through Kyverno.
- Restrict container privileges.
- Encrypt sensitive data.
- Protect CI/CD secrets.

## 7.9 Disaster recovery and RTO

The target RTO is under 30 minutes.

Use:

- Terraform for infrastructure provisioning.
- Recoverable EKS infrastructure.
- Protected container images.
- Version-controlled GitOps configuration.
- Database backup and recovery.
- Application deployment automation.
- Documented recovery procedures.

### Recovery sequence

```text
Failure Detection
       |
       v
Incident Declaration
       |
       v
Activate DR Runbook
       |
       v
Restore Infrastructure
       |
       v
Restore Application
       |
       v
Verify Database
       |
       v
Health Checks
       |
       v
Restore Traffic
       |
       v
Confirm Recovery
```

The RTO is a target that must be validated through timed recovery exercises.

## 7.10 Cost optimization

- Right-size EKS nodes.
- Use Spot capacity for suitable workloads.
- Use economical VPC Endpoints.
- Configure log retention.
- Control metric cardinality.
- Cache CI dependencies.
- Configure ECR lifecycle policies.
- Scale workloads based on demand.
- Avoid unnecessary infrastructure duplication.

## 7.11 Interview-ready explanation

"I would design a multi-environment AWS delivery platform for 15 microservices using GitHub Actions, ECR, EKS and ArgoCD.

Developers push code to GitHub, triggering CI tests, secret scanning and static analysis. Docker builds an immutable image, Trivy scans it, an SBOM is generated and Cosign signs the artifact.

The image is pushed to ECR using short-lived OIDC-based AWS credentials. The pipeline updates the GitOps repository, and ArgoCD deploys approved changes into development, staging and production.

I would use Argo Rollouts for Canary or Blue/Green deployments, with Prometheus health checks to detect failures and stop unhealthy releases.

For security, I would use IAM, Kubernetes RBAC, NetworkPolicies, Secrets Manager and Kyverno image verification.

For observability, Prometheus, Grafana and centralized logging provide visibility across all 15 services.

For an RTO under 30 minutes, I would maintain infrastructure-as-code, recoverable application configuration, protected artifacts and a tested database and cluster recovery runbook. Finally, I would verify the RTO through timed disaster recovery exercises."

---

# 8. Resume and GitHub Portfolio Audit

Hiring managers and senior engineers often inspect your resume and pinned GitHub repositories before or during interviews.

This section verifies that your portfolio demonstrates practical engineering skills.

## 8.1 Gitleaks security check

Run the following command from your portfolio repository directory:

```bash
docker run --rm \
  -v "$(pwd):/repo" \
  zricethezav/gitleaks:latest \
  detect --source=/repo
```

This scans the mounted repository directory for potential secrets.

Investigate any findings.

If a real credential is exposed:

1. Revoke or rotate it.
2. Investigate possible misuse.
3. Remove it from the repository.
4. Check Git history.
5. Follow the appropriate history-cleanup process if required.

Deleting the current file does not remove a credential from previous Git commits.

## 8.2 Search for sensitive files

Run:

```bash
find . -maxdepth 4 \
  \( -name "*.tfstate*" \
  -o -name ".env" \
  -o -name "*.pem" \)
```

Look for:

- Terraform state files.
- Environment files.
- Private keys.
- Sensitive configuration.
- Credentials.

Do not publish real secrets or sensitive Terraform state.

A state file may contain sensitive values even when Terraform marks an output as sensitive.

Do not delete active Terraform state files blindly. Verify whether they are required and store them securely.

## 8.3 Verify README quality

Check the repository README:

```bash
ls -la README.md
```

Every pinned repository should have:

- Clear project objective.
- Architecture diagram.
- Technology explanations.
- Setup instructions.
- Execution commands.
- Validation steps.
- Security considerations.
- Cleanup instructions.

## 8.4 GitHub pinned repositories

Select only your best three or four repositories.

Suggested project categories:

1. AWS CI/CD Pipeline.
2. EKS GitOps Platform.
3. Terraform Module Library.
4. Observability/DevSecOps Stack.

Choose repositories that are:

- Complete.
- Well documented.
- Free from secrets.
- Easy to understand.
- Supported by genuine evidence.
- Ready for technical explanation.

Do not pin incomplete projects simply to increase the number of repositories.

## 8.5 Resume bullet formula

Use:

**Action + Tool + Measurable Impact**

### Weak example

"Used Terraform and Kubernetes."

### Stronger example

"Automated multi-AZ AWS EKS and VPC provisioning using reusable Terraform modules, improving infrastructure consistency and reducing manual provisioning effort."

### Example 2

"Implemented GitHub Actions CI workflows with Docker image scanning and GitOps-based deployment automation to improve release consistency and deployment traceability."

### Example 3

"Designed Kubernetes observability using Prometheus and Grafana to monitor application availability, latency and resource utilization."

Use measurable numbers only when you have actual evidence to support them.

---

# 9. Mock Interview Self-Scoring Rubric

Immediately after the 90-minute simulation, complete `scorecard.md`.

Score yourself honestly from 1 to 5.

| Score | Meaning |
|---:|---|
| 1 | Weak |
| 2 | Developing |
| 3 | Average |
| 4 | Strong |
| 5 | Hire-ready |

## 9.1 Technical Depth

**What a 5/5 looks like:**

Explains why tools work, including:

- OIDC.
- Kubernetes etcd.
- Terraform state locking.
- eBPF.

**Red flag to fix:**

Buzzword-dropping without understanding failure modes.

## 9.2 Troubleshooting Order

**What a 5/5 looks like:**

Checks:

- Golden Signals.
- Recent deployments.
- Logs.
- Events.
- Evidence before guessing.

**Red flag to fix:**

Randomly restarting Pods or editing production without evidence.

## 9.3 Trade-Off Awareness

**What a 5/5 looks like:**

Proactively considers:

- Cost.
- Complexity.
- Security.
- Deployment velocity.
- Availability.

**Red flag to fix:**

Over-engineering a simple application with unnecessary Active-Active multi-region infrastructure.

## 9.4 Communication

**What a 5/5 looks like:**

- Structured explanations.
- Clear answers.
- Calm communication.
- Concise responses.
- Confidence during follow-up questions.

**Red flag to fix:**

Rambling beyond three minutes or freezing when challenged.

## 9.5 Score interpretation

Maximum score: 20.

| Total | Interpretation |
|---:|---|
| 17–20 | Strong interview readiness |
| 13–16 | Good foundation; improve weak areas |
| 9–12 | More structured practice required |
| 4–8 | Revisit fundamentals and repeat the mock |

These are self-practice benchmarks, not a guarantee of an employer hiring decision.

---

# 10. Submission Requirements

The Day 88 assignment requires the following deliverables.

## 10.1 Complete the 90-minute simulation

Complete all four rounds out loud under the specified time limits.

Record your answers if possible.

## 10.2 Complete scorecard.md

Include:

- Scores from 1–5 across all four evaluation dimensions.
- Total score.
- Top three weak areas.
- Two difficult follow-up questions.
- Three-bullet answers to each difficult question.
- Improvement plan for Day 89.

## 10.3 Complete portfolio-audit.md

Confirm:

- Resume bullet upgrades.
- Gitleaks hygiene check.
- Terraform state-file hygiene check.
- Sensitive-file review.
- README verification.
- Architecture diagram verification.
- Cleanup instruction verification.
- Top three or four pinned repositories.

## 10.4 Record two difficult follow-up questions

Choose two questions from Round 2 or Round 3 that you struggled to answer.

For each question, write a concise three-bullet answer.

Example:

```markdown
## Difficult Question 1

Question:
How does Terraform recover after a partially failed apply?

Answer:
- Inspect state and real infrastructure.
- Run terraform plan and investigate drift.
- Fix the root cause and apply safely.
```

## 10.5 Identify three weak areas for Day 89

Example:

1. Kubernetes production troubleshooting.
2. Terraform state recovery.
3. AWS networking and IAM.

Use your actual performance to choose these areas.

---

# 11. Project Validation Commands

Navigate to the Day 88 directory:

```bash
cd ~/DevOps-Winter-Arc/Week10/day88-mock-interview
```

Check files:

```bash
ls -lh
```

Expected structure:

```text
README.md
scorecard.md
portfolio-audit.md
```

Check line counts:

```bash
wc -l README.md scorecard.md portfolio-audit.md
```

Review scorecard:

```bash
cat scorecard.md
```

Review portfolio audit:

```bash
cat portfolio-audit.md
```

Check Git status if the directory is a Git repository:

```bash
git status
```

Optional commit:

```bash
git add README.md scorecard.md portfolio-audit.md

git commit -m "Complete Day 88 mock interview and portfolio audit"
```

---

# 12. Final Day 88 Checklist

## Project setup

- [ ] Created `day88-mock-interview`.
- [ ] Created `README.md`.
- [ ] Created `scorecard.md`.
- [ ] Created `portfolio-audit.md`.

## Round 1 — Introduction and flagship project

- [ ] Prepared self-introduction.
- [ ] Selected a flagship project.
- [ ] Completed three-minute project walkthrough.
- [ ] Covered business goal.
- [ ] Explained architecture.
- [ ] Explained security.
- [ ] Explained failure modes.
- [ ] Practised follow-up questions.

## Round 2 — Rapid-fire Q&A

- [ ] Answered all ten questions.
- [ ] Stayed within 90 seconds per answer.
- [ ] Covered Linux.
- [ ] Covered AWS.
- [ ] Covered Kubernetes.
- [ ] Covered Terraform.
- [ ] Covered CI/CD.
- [ ] Covered DevSecOps.
- [ ] Covered monitoring.

## Round 3 — Production incident

- [ ] Explained first ten minutes of incident response.
- [ ] Checked Golden Signals.
- [ ] Investigated recent deployment.
- [ ] Explained HTTP 502 and 504.
- [ ] Investigated Exit Code 137.
- [ ] Checked Kubernetes events and logs.
- [ ] Investigated RDS CPU and connections.
- [ ] Explained safe rollback.
- [ ] Explained recovery verification.

## Round 4 — System design

- [ ] Clarified requirements.
- [ ] Drew architecture.
- [ ] Explained technology choices.
- [ ] Explained security.
- [ ] Explained zero-downtime rollouts.
- [ ] Explained observability.
- [ ] Explained disaster recovery.
- [ ] Explained RTO under 30 minutes.
- [ ] Defended cost and trade-offs.

## Portfolio audit

- [ ] Ran Gitleaks.
- [ ] Checked Terraform state files.
- [ ] Checked `.env` files.
- [ ] Checked private key files.
- [ ] Reviewed GitHub READMEs.
- [ ] Verified architecture diagrams.
- [ ] Verified cleanup instructions.
- [ ] Improved resume bullets.
- [ ] Selected top three or four repositories.

## Final submission

- [ ] Completed the 90-minute simulation.
- [ ] Completed `scorecard.md`.
- [ ] Completed `portfolio-audit.md`.
- [ ] Recorded actual scores.
- [ ] Identified top three weak areas.
- [ ] Wrote two difficult follow-up questions.
- [ ] Prepared three-bullet answers.
- [ ] Prepared the Day 89 improvement plan.

---

# 13. Cost and Safety

Day 88 is a local interview simulation and portfolio audit.

**No AWS resources are required.**

Do not create:

- EKS clusters.
- EC2 instances.
- RDS databases.
- Load Balancers.
- NAT Gateways.
- Production cloud environments.

All interview exercises can be completed through spoken answers, local commands and documentation.

### Security reminders

- Never upload private SSH keys.
- Never publish AWS access keys.
- Never expose database passwords.
- Never commit production `.env` files.
- Never publish real client information.
- Never upload confidential infrastructure information.
- Rotate credentials if they are exposed.
- Protect Terraform state files.

---

# 14. Final Learning Outcomes

After completing Day 88, I should be able to:

1. Introduce myself professionally in a technical interview.
2. Explain a flagship DevOps project confidently.
3. Trace a complete CI/CD deployment to EKS.
4. Explain Kubernetes and AWS security layers.
5. Troubleshoot Terraform state problems.
6. Diagnose Linux disk and filesystem problems.
7. Explain image scanning versus runtime security.
8. Investigate monitoring and observability incidents.
9. Explain GitOps and Kubernetes rollback mechanisms.
10. Rotate production secrets safely.
11. Investigate AWS cost increases.
12. Troubleshoot Kubernetes and RDS production incidents.
13. Design a secure multi-environment delivery platform.
14. Explain RTO and disaster recovery.
15. Audit GitHub repositories.
16. Improve technical resume bullets.
17. Identify personal interview weaknesses.
18. Communicate clearly under interview pressure.

---

# 15. Final Takeaway

**Simulate the pressure. Audit every gap. Walk in prepared.**

Day 88 is not about memorizing hundreds of commands or listing every DevOps tool.

It is about proving that you can:

- Understand a production problem.
- Investigate it systematically.
- Make safe engineering decisions.
- Explain architecture.
- Defend technical choices.
- Communicate with confidence.
- Demonstrate your work through a professional portfolio.

A strong DevOps engineer knows the tools.

A strong DevOps professional understands when to use them, why they work, how they fail and how to recover safely.

---

<div align="center">

**DEVOPS WINTER ARC — DAY 88/90**

**FULL MOCK TECHNICAL INTERVIEW & PORTFOLIO AUDIT**

*Simulate the pressure. Audit every gap. Walk in prepared.*

</div>
