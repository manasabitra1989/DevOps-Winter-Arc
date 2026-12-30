# DAY 90 — GRAND FINALE
# FINAL READINESS, CHEAT SHEET & CAREER LAUNCH PLAN

![DevOps](https://img.shields.io/badge/Track-DevOps-blue?style=flat-square)
![AWS](https://img.shields.io/badge/Cloud-AWS-orange?style=flat-square)
![Kubernetes](https://img.shields.io/badge/Platform-Kubernetes-326CE5?style=flat-square)
![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC?style=flat-square)
![Interview](https://img.shields.io/badge/Focus-Final%20Readiness-success?style=flat-square)
![Day](https://img.shields.io/badge/Progress-90%2F90-brightgreen?style=flat-square)
![Cost](https://img.shields.io/badge/Cloud%20Cost-Zero-brightgreen?style=flat-square)

**Assignment:** 90-Day Mastery Audit, War-Room Reference & Interview Execution.

---

# 1. Objective

Day 90 is the grand finale of the DevOps Winter Arc.

The objective is to consolidate all the knowledge and practical experience gained over the previous 90 days and prepare for real DevOps, Cloud Engineer and SRE interviews.

This final assignment has four major goals:

1. Verify mastery across all six DevOps curriculum pillars.
2. Create a one-page CLI and troubleshooting war-room cheat sheet.
3. Finalize an interview-day execution playbook.
4. Launch a disciplined 30-day job application and mock-interview schedule.

The assignment also includes five final capstone interview questions to test your technical knowledge, communication and architecture understanding.

**Execution mode:** 100% local and offline.

**Cloud requirement:** No AWS resources required.

**Expected outcome:** A complete interview-ready reference kit and a practical 30-day career launch plan.

---

# 2. Project Structure

Create the following directory:

```text
day90-launch-kit/
│
├── README.md
│
├── war-room-cheatsheet.md
│
├── launch-plan.md
│
├── capstone-answers.md
│
├── mastery-audit.md
│
└── archive/
    ├── linux/
    ├── aws/
    ├── terraform/
    ├── docker/
    ├── kubernetes/
    ├── cicd-gitops/
    ├── observability/
    ├── devsecops/
    ├── system-design/
    └── interview-preparation/
```

### File descriptions

| File | Purpose |
|---|---|
| README.md | Complete Day 90 assignment documentation |
| war-room-cheatsheet.md | One-page CLI and troubleshooting reference |
| launch-plan.md | 30-day job application and career tracker |
| capstone-answers.md | Answers to five final interview questions |
| mastery-audit.md | Six-pillar knowledge and readiness assessment |
| archive/ | Organized collection of previous 90-day notes and diagrams |

The PDF specifically requires `war-room-cheatsheet.md` and `launch-plan.md`. The additional two files are recommended to keep your final interview preparation organized.

---

# 3. The 90-Day DevOps Winter Arc Mastery Audit

The first activity is to review all six curriculum pillars.

For each pillar, verify that you can explain:

- The architecture.
- The main components.
- The purpose of the tools.
- The most common failure modes.
- The troubleshooting process.
- A practical project or example.

You should be able to explain these topics without relying completely on notes.

## Pillar 1 — Linux, Git and Containers

### Core tools and concepts

**Linux**

- Process management.
- CPU and load average.
- Memory and swap.
- Disk utilization.
- Inode exhaustion.
- Network troubleshooting.
- Listening ports.
- File permissions.
- Systemd services.

**Git**

- Git clone.
- Git add.
- Git commit.
- Git push.
- Git pull.
- Git branching.
- Git merge.
- Git rebase.
- Git revert.
- Pull requests.

**Docker**

- Images and containers.
- Dockerfile instructions.
- Image layers.
- Build cache.
- Multi-stage builds.
- Non-root containers.
- Volumes.
- Networks.
- Container logs.
- Container resource limits.

### Interview-ready proof

You should be able to:

1. Diagnose a slow Linux node in approximately 60 seconds.
2. Identify CPU and memory pressure.
3. Identify disk-space and inode problems.
4. Identify listening ports and owning processes.
5. Explain Docker image layers and caching.
6. Harden a Dockerfile.
7. Explain why containers should run as non-root where possible.

### Common Linux troubleshooting commands

```bash
uptime

nproc

free -h

df -h

df -i

ss -tulnp

ps aux --sort=-%cpu | head

ps aux --sort=-%mem | head

dmesg -T | grep -i oom | tail

systemctl status <service-name>
```

### Common failure scenarios

| Failure | Investigation |
|---|---|
| High CPU | `top`, `ps`, `uptime` |
| High memory | `free`, `ps`, OOM logs |
| Disk full | `df -h`, `du` |
| Inode exhaustion | `df -i` |
| Port conflict | `ss -tulnp` |
| Service unavailable | `systemctl status`, `journalctl` |
| Container crash | `docker logs`, `docker inspect` |

### Dockerfile hardening example

Weak Dockerfile:

```dockerfile
FROM node:latest

WORKDIR /app

COPY . .

RUN npm install

EXPOSE 3000

CMD npm start
```

Improved example:

```dockerfile
FROM node:20-alpine

WORKDIR /app

COPY package*.json ./

RUN npm ci

COPY --chown=node:node . .

ENV NODE_ENV=production

USER node

EXPOSE 3000

CMD ["npm", "start"]
```

This example assumes the application has a compatible `package-lock.json` and an npm start script. For a production image, consider a multi-stage build and copy only required runtime files.

---

## Pillar 2 — Cloud and Infrastructure as Code

### Core tools and concepts

**AWS**

- VPC.
- Public and private subnets.
- Internet Gateway.
- NAT Gateway.
- Route Tables.
- Security Groups.
- IAM.
- Application Load Balancer.
- RDS.
- EKS.
- VPC Endpoints.
- Multi-AZ architecture.

**Terraform**

- Providers.
- Resources.
- Variables.
- Outputs.
- Modules.
- Data sources.
- State files.
- Remote backends.
- State locking.
- Drift detection.
- Import.
- Moved blocks.
- Lifecycle rules.

### Interview-ready proof

You should be able to:

1. Design a Multi-AZ AWS network.
2. Explain public and private subnets.
3. Explain Security Groups and NACLs.
4. Explain IAM least privilege.
5. Explain how ALB routes application traffic.
6. Explain RDS Multi-AZ availability.
7. Explain EKS architecture.
8. Refactor Terraform resources without unnecessary destruction.
9. Explain remote state locking.
10. Recover from Terraform state problems.

### Common Terraform commands

```bash
terraform init

terraform fmt -check

terraform validate

terraform plan

terraform plan -detailed-exitcode

terraform state list

terraform state show <resource-address>

terraform plan -out=tfplan

terraform apply tfplan
```

### Understanding detailed exit codes

`terraform plan -detailed-exitcode` returns:

| Exit code | Meaning |
|---:|---|
| 0 | Successful plan with no changes |
| 1 | Error |
| 2 | Successful plan with changes |

A code of 2 indicates planned changes, not necessarily unwanted drift. Inspect the plan to determine whether the changes are intentional.

### Terraform state and refactoring

Important concepts:

- Never manually edit Terraform state as a normal workflow.
- Protect remote state with encryption and access control.
- Use a locking mechanism to prevent concurrent state operations.
- Use `moved` blocks when changing resource addresses.
- Use import workflows for existing infrastructure.
- Review plans before applying.
- Keep state isolated by environment and responsibility.

Example moved block:

```hcl
moved {
  from = aws_instance.old_web
  to   = module.web.aws_instance.web
}
```

This tells Terraform that the resource address has changed and helps avoid unnecessary resource replacement when the underlying resource remains the same.

---

## Pillar 3 — Kubernetes and GitOps

### Core tools and concepts

**Kubernetes**

- Control plane.
- API Server.
- etcd.
- Scheduler.
- Controller Manager.
- Kubelet.
- Kube-proxy.
- Container runtime.
- Pods.
- ReplicaSets.
- Deployments.
- StatefulSets.
- DaemonSets.
- Jobs and CronJobs.
- Services.
- Ingress.
- ConfigMaps.
- Secrets.
- Persistent Volumes.
- Persistent Volume Claims.
- Requests and limits.
- Readiness, liveness and startup probes.

**GitOps**

- Git as the desired-state source.
- ArgoCD.
- Pull-based reconciliation.
- Automated sync.
- Self-healing.
- Drift detection.
- Git-based rollback.
- Blue/Green deployment.
- Canary deployment.

### Interview-ready proof

You should be able to:

1. Explain Kubernetes control-plane architecture.
2. Explain how a Pod gets scheduled.
3. Troubleshoot Pending Pods.
4. Troubleshoot CrashLoopBackOff.
5. Diagnose OOMKilled containers.
6. Investigate failed probes.
7. Troubleshoot Service connectivity.
8. Investigate DNS resolution.
9. Explain persistent storage.
10. Explain pull-based GitOps.
11. Explain safe rollback strategies.

### Six common Kubernetes failure states

| Failure state | Possible cause | First investigation |
|---|---|---|
| Pending | Insufficient resources, scheduling constraints, PVC issue | `kubectl describe pod` |
| CrashLoopBackOff | Application crash or bad configuration | `kubectl logs --previous` |
| ImagePullBackOff | Invalid image or registry authentication | Pod events |
| OOMKilled | Container memory exhaustion | Pod description and memory usage |
| Running but NotReady | Readiness probe or application failure | Pod description and logs |
| Service unavailable | Selector, endpoints or networking problem | Service and endpoint checks |

### Kubernetes troubleshooting commands

```bash
kubectl get pods -A

kubectl get nodes -o wide

kubectl get events -A --sort-by=.lastTimestamp

kubectl describe pod <pod-name> -n <namespace>

kubectl logs <pod-name> -n <namespace>

kubectl logs <pod-name> -n <namespace> --previous

kubectl get svc -n <namespace>

kubectl get endpoints <service-name> -n <namespace>

kubectl top pods -A

kubectl top nodes
```

### GitOps rollback

For direct Kubernetes Deployment management:

```bash
kubectl rollout history deployment/<deployment-name> \
  -n <namespace>

kubectl rollout undo deployment/<deployment-name> \
  -n <namespace>
```

For ArgoCD-managed environments, revert the GitOps configuration and allow ArgoCD to reconcile the previous desired state.

Do not rely on manual cluster changes as the lasting rollback mechanism when Git is the source of truth.

---

## Pillar 4 — Observability and SRE

### Core tools and concepts

- Prometheus.
- Grafana.
- Loki.
- Alertmanager.
- OpenTelemetry.
- Metrics.
- Logs.
- Distributed traces.
- Golden Signals.
- SLI.
- SLO.
- SLA.
- Error budgets.
- Burn-rate alerts.

### Interview-ready proof

You should be able to:

1. Explain metrics, logs and traces.
2. Explain Prometheus scraping.
3. Explain Grafana dashboards.
4. Explain Alertmanager.
5. Explain distributed tracing.
6. Correlate a request using `trace_id`.
7. Explain the four Golden Signals.
8. Explain SLO and error budgets.
9. Investigate latency spikes.
10. Build useful production alerts.

### Four Golden Signals

| Signal | Meaning |
|---|---|
| Latency | How long requests take |
| Traffic | How much demand the system receives |
| Errors | How many requests fail |
| Saturation | How constrained the system is |

### Observability investigation example

Suppose application latency increases.

1. Check Prometheus to identify latency and error trends.
2. Check traffic to see whether request volume increased.
3. Inspect resource saturation.
4. Follow distributed traces to identify slow dependencies.
5. Search Loki for matching application errors using the trace ID where available.
6. Correlate events with deployments and infrastructure changes.
7. Mitigate the problem and verify recovery.

### Important distinction

- Metrics show what is happening.
- Traces show where a request is spending time.
- Logs provide detailed event information.

---

## Pillar 5 — DevSecOps and Disaster Recovery

### Core tools and concepts

- Gitleaks.
- Trivy.
- RBAC.
- NetworkPolicies.
- Kyverno.
- Falco.
- HashiCorp Vault.
- Ansible.
- Image signing.
- SBOM.
- Secrets management.
- RTO.
- RPO.
- Backup and restore.
- Disaster recovery runbooks.

### Interview-ready proof

You should be able to:

1. Design a Defense-in-Depth security pipeline.
2. Detect exposed credentials.
3. Scan container images.
4. Explain Kubernetes RBAC.
5. Explain NetworkPolicies.
6. Explain admission policies.
7. Explain runtime security monitoring.
8. Manage secrets safely.
9. Explain RTO and RPO.
10. Explain a timed backup and restore procedure.

### DevSecOps pipeline

```text
Developer Commit
       |
       v
Secret Scanning
       |
       v
Static Code Analysis
       |
       v
Unit Tests
       |
       v
Container Build
       |
       v
Trivy Image Scan
       |
       v
SBOM Generation
       |
       v
Image Signing
       |
       v
Registry
       |
       v
Admission Policy Verification
       |
       v
Deployment
       |
       v
Runtime Monitoring
```

### Useful security commands

Gitleaks:

```bash
gitleaks detect --source=.
```

Trivy:

```bash
trivy image --severity HIGH,CRITICAL <image-name>
```

Kubernetes RBAC:

```bash
kubectl get roles -A

kubectl get rolebindings -A

kubectl get clusterroles

kubectl auth can-i get pods \
  --as=system:serviceaccount:default:app-sa
```

### Disaster recovery concepts

**RTO — Recovery Time Objective**

The maximum targeted time to restore a service after a disruption.

**RPO — Recovery Point Objective**

The maximum targeted amount of data loss measured in time.

Example:

- RTO: 30 minutes.
- RPO: 5 minutes.

This means the recovery target is to restore service within 30 minutes while losing no more than approximately five minutes of data.

A documented recovery plan must be tested to establish whether these objectives can actually be achieved.

---

## Pillar 6 — System Design and STAR

### Core tools and concepts

- Architecture design.
- Requirements gathering.
- Scalability.
- High availability.
- Fault tolerance.
- Security.
- Cost optimization.
- Disaster recovery.
- Observability.
- Trade-off analysis.
- STAR+L behavioral storytelling.

### Interview-ready proof

You should be able to:

1. Lead a 45-minute architecture whiteboard.
2. Clarify functional and non-functional requirements.
3. Explain design decisions.
4. Defend cost, security and complexity trade-offs.
5. Explain failure modes.
6. Present a flagship project in three minutes.
7. Deliver six STAR+L stories.
8. Explain an end-to-end architecture.

### Ten-step system design framework

1. Clarify business requirements.
2. Identify functional requirements.
3. Identify non-functional requirements.
4. Estimate traffic and capacity.
5. Draw the high-level architecture.
6. Explain data flow.
7. Define security boundaries.
8. Design availability and disaster recovery.
9. Explain observability and operations.
10. Discuss trade-offs and future improvements.

### STAR+L framework

| Element | Meaning |
|---|---|
| Situation | What happened? |
| Task | What were you responsible for? |
| Action | What did you personally do? |
| Result | What happened? |
| Lesson | What did you learn? |

Prepare six genuine stories:

1. Production incident.
2. Automation improvement.
3. Technical disagreement.
4. Mistake and guardrail.
5. Security versus speed.
6. Fast learning.

---

# 4. Practical Drill 1 — One-Page War-Room Command Cheat Sheet

**Required file:** `war-room-cheatsheet.md`

The assignment requires a unified CLI and troubleshooting reference that can be reviewed in five minutes before a technical interview.

The following commands are organized by the three groups shown in the PDF.

## 4.1 Linux 60-second triage

```bash
# Load average vs CPU cores
uptime && nproc

# Memory pressure and OOM kills
free -h && dmesg -T | grep -i oom | tail

# Disk space and inode exhaustion
df -h && df -i

# Listening ports and owning PIDs
ss -tulnp
```

### Command explanations

| Command | Purpose |
|---|---|
| `uptime` | Check load average |
| `nproc` | Check available CPU cores |
| `free -h` | Check memory and swap |
| `dmesg -T` | Inspect kernel messages |
| `df -h` | Check disk capacity |
| `df -i` | Check inode availability |
| `ss -tulnp` | Check listening sockets and process ownership |

### Additional useful commands

```bash
# Top CPU consumers
ps aux --sort=-%cpu | head

# Top memory consumers
ps aux --sort=-%mem | head

# Disk usage
du -sh /var/log/* 2>/dev/null | sort -h

# Service status
systemctl status <service-name>

# Service logs
journalctl -u <service-name> -n 100
```

## 4.2 Kubernetes incident triage

```bash
# Recent cluster events
kubectl get events -A \
  --sort-by=.lastTimestamp | tail -n 15

# Inspect Pod scheduling, probes and exit codes
kubectl describe pod <pod> -n <ns>

# Previous container logs
kubectl logs <pod> -n <ns> --previous

# Verify Service endpoints
kubectl get endpoints <svc> -n <ns>
```

### Command explanations

| Command | Purpose |
|---|---|
| `kubectl get events` | Find recent cluster warnings |
| `kubectl describe pod` | Inspect Pod events and container states |
| `kubectl logs --previous` | Inspect the previous crashed container |
| `kubectl get endpoints` | Verify Service backend endpoints |

### Important exit codes

- Exit code 137: SIGKILL; often OOM-related, but verify the termination reason.
- Exit code 143: commonly SIGTERM.
- CrashLoopBackOff: repeated container restarts.
- ImagePullBackOff: image retrieval failure.

For exit code 137, verify `Reason: OOMKilled` in Pod details before concluding memory exhaustion.

## 4.3 Terraform and DevSecOps checks

```bash
# Terraform plan with detailed exit code
terraform plan -detailed-exitcode

# Secret scanning
gitleaks detect --source=.

# Container vulnerability scan
trivy image --severity HIGH,CRITICAL <img>
```

### Terraform detailed exit codes

| Code | Meaning |
|---:|---|
| 0 | No changes |
| 1 | Error |
| 2 | Changes detected |

### Gitleaks

Detects possible exposed credentials and secrets.

### Trivy

Scans container images for vulnerabilities.

Investigate findings and use appropriate security gates. Do not treat a clean scan as proof that an image is completely secure.

## 4.4 Save the cheat sheet

The complete command reference should be stored in:

```text
day90-launch-kit/war-room-cheatsheet.md
```

The goal is to review the commands and their purpose in five minutes before a technical interview.

---

# 5. Practical Drill 2 — Interview-Day Execution Playbook

The assignment emphasizes that technically strong candidates can underperform because of poor pacing and communication.

Follow these four phases.

## 5.1 Before the call

- Review the one-page war-room cheat sheet.
- Review three flagship project diagrams.
- Stop cramming 30 minutes before the interview.
- Test the microphone.
- Test the camera.
- Keep water nearby.
- Confirm the meeting link.
- Close unnecessary browser tabs.
- Keep the resume and relevant notes available.

### Three flagship project diagrams

Prepare three projects you can explain confidently.

Suggested choices:

1. AWS Infrastructure and Terraform project.
2. Kubernetes and GitOps deployment platform.
3. CI/CD and DevSecOps pipeline.

Only describe components you genuinely implemented or clearly label them as design proposals.

## 5.2 During the call

Follow these rules:

**Rule 1 — Clarify requirements**

Before answering architecture questions, clarify:

- Scale.
- Availability.
- Security.
- Budget.
- Constraints.
- Recovery requirements.

**Rule 2 — Use numbered steps**

Structure troubleshooting answers.

Example:

1. Establish impact.
2. Check metrics.
3. Inspect recent changes.
4. Review logs and events.
5. Identify the cause.
6. Mitigate.
7. Verify recovery.

**Rule 3 — Explain trade-offs**

Proactively discuss:

- Cost.
- Security.
- Reliability.
- Complexity.
- Performance.
- Operational overhead.

**Rule 4 — Communicate clearly**

Avoid long, unstructured explanations.

Answer the question directly before expanding with examples.

## 5.3 When stuck

Never freeze or bluff.

Use this phrase:

"I would verify that exact syntax in the documentation, but here is how I isolate the root cause conceptually..."

Then explain:

1. What you understand.
2. What evidence you would collect.
3. What you would verify.
4. How you would proceed safely.

This demonstrates sound engineering judgment without pretending to know something you do not.

## 5.4 After the call

Within 15 minutes:

1. Record difficult questions.
2. Note areas where your answer was incomplete.
3. Record interviewer feedback if available.
4. Identify the missing technical knowledge.
5. Add the topic to your personal tracker.
6. Close the gap before your next interview.

Suggested interview tracker:

| Date | Company | Difficult question | Weak area | Follow-up action |
|---|---|---|---|---|
| | | | | |
| | | | | |
| | | | | |

---

# 6. Practical Drill 3 — 30-Day Post-Arc Career Launch Plan

**Required file:** `launch-plan.md`

The objective is to convert the discipline developed during the 90-day Winter Arc into a consistent job-search routine.

## 6.1 Weekly job application target

Every week:

- Apply to 15–20 targeted DevOps, Cloud or SRE roles.
- Tailor your top three resume bullets to the job description.
- Send five concise referral messages to relevant engineers on LinkedIn.
- Complete one timed mock interview.

Do not send generic applications without checking the job requirements.

## 6.2 Job application process

For each job:

1. Read the job description.
2. Identify the required technologies.
3. Compare requirements with your actual skills.
4. Tailor your resume.
5. Highlight relevant projects.
6. Apply through the official application channel.
7. Record the application.
8. Follow up appropriately.

### Resume tailoring example

Suppose a job description emphasizes:

- AWS.
- Kubernetes.
- Terraform.
- GitHub Actions.
- Prometheus.

Your resume should prioritize genuine projects demonstrating those skills.

Example bullet:

"Built and documented Kubernetes deployment workflows using containerized applications, infrastructure automation and monitoring practices."

Use measured outcomes only when you have evidence.

## 6.3 Referral strategy

Send five concise, professional messages each week.

Example LinkedIn message:

"Hi, I am currently preparing for DevOps/Cloud engineering opportunities and came across your work in platform engineering. I have been building practical projects around AWS, Kubernetes, Terraform and CI/CD. I would appreciate any advice about the skills and experience your team values when hiring DevOps engineers. Thank you for your time."

Keep messages respectful and personalized.

Do not ask every person for an immediate referral.

## 6.4 Weekly mock interview

Complete one timed mock interview every week.

Rotate topics:

| Week | Mock interview focus |
|---|---|
| Week 1 | Linux, Git, Docker and AWS |
| Week 2 | Terraform and Kubernetes |
| Week 3 | CI/CD, GitOps and DevSecOps |
| Week 4 | System design, SRE and behavioral questions |

Record the difficult questions and revise them.

## 6.5 Keep technical skills sharp

The PDF recommends 30 minutes twice per week for a local break-and-fix exercise.

Choose one area each session:

- Kubernetes.
- Terraform.
- Linux.

Example exercises:

**Linux**

- Simulate a disk usage investigation in a temporary directory.
- Investigate a listening port.
- Inspect service logs.
- Diagnose memory utilization.

**Kubernetes**

- Deploy a local test application.
- Break a readiness probe.
- Inspect events and container logs.
- Restore the correct configuration.

**Terraform**

- Use a local or safe test configuration.
- Run `terraform fmt`.
- Run `terraform validate`.
- Review `terraform plan`.
- Practice a resource-address refactor with a `moved` block.

Avoid modifying real production infrastructure for practice.

## 6.6 Portfolio polish

Keep your top three or four GitHub repositories pinned.

Each repository should have:

- Clean README.
- Architecture diagram.
- Setup instructions.
- Commands.
- Validation steps.
- Security notes.
- Cleanup instructions.
- Genuine project evidence.

Check that no credentials or sensitive state files are exposed.

Useful checks:

```bash
gitleaks detect --source=.
```

```bash
find . -maxdepth 4 \
  \( -name "*.tfstate*" \
  -o -name ".env" \
  -o -name "*.pem" \)
```

Investigate findings before publishing.

Never upload private keys, real credentials or production state files.

---

# 7. Five Final Capstone Interview Questions

The Day 90 PDF requires answering five questions aloud with a timer.

These questions combine your technical and behavioral preparation from the previous 89 days.

## Question 1 — Tell me about yourself

**Question:**

Give your 60-second "Tell me about yourself" introduction tailored for a DevOps / Cloud Engineer role.

### Suggested answer

"I am building my career in DevOps and cloud engineering, focusing on Linux, AWS, Docker, Kubernetes, Terraform and CI/CD automation.

Through structured hands-on projects, I have been learning infrastructure provisioning, container orchestration, deployment automation, monitoring and security practices.

I enjoy solving infrastructure problems, improving automation and understanding how reliable production systems are designed and operated.

I am now looking for an opportunity where I can apply these skills, contribute to an engineering team and continue growing in cloud and platform engineering."

Adapt this answer to your actual background.

## Question 2 — Flagship project explanation

**Question:**

Walk through your strongest flagship project end to end in three minutes.

Cover:

- Business goal.
- Architecture.
- Security.
- Monitoring.
- Failure modes.

### Suggested answer structure

**Business goal**

Explain the problem the project solves.

**Architecture**

Explain the components and how they communicate.

**Security**

Explain IAM, authentication, secrets, network security and image scanning where implemented.

**Monitoring**

Explain metrics, logs, traces and alerts.

**Failure modes**

Explain what happens when a Pod crashes, a deployment fails, infrastructure becomes unavailable or a dependency times out.

**Important:** Distinguish actual implementation from architecture that you only designed.

## Question 3 — Production latency spikes 10x

**Question:**

If production latency spikes 10x right after a Friday deployment, walk through your exact first five minutes as the on-call engineer.

### Suggested answer

**Minute 0–1: Establish impact**

- Confirm the alert.
- Check affected services.
- Check request rate, latency and error rate.
- Determine customer impact.

**Minute 1–2: Correlate with deployment**

- Identify the latest deployment.
- Check image and configuration changes.
- Compare current and previous versions.
- Stop further rollout if necessary.

**Minute 2–3: Investigate dependencies**

- Inspect application metrics.
- Check CPU and memory.
- Check database connections and latency.
- Inspect distributed traces.

**Minute 3–4: Review evidence**

- Inspect application logs.
- Check Kubernetes events.
- Look for OOM, failed probes and connection errors.
- Identify the likely failure source.

**Minute 4–5: Mitigate**

- Roll back if evidence supports a release regression.
- Use the approved GitOps or deployment rollback process.
- Verify recovery metrics.
- Communicate the incident status.

Do not claim a cause without evidence.

## Question 4 — Modern zero-trust cloud platform

**Question:**

How do Terraform, GitHub Actions, ArgoCD, Prometheus and Vault fit together in a modern zero-trust cloud platform?

### Suggested answer

**Terraform**

Provisions cloud infrastructure such as VPCs, subnets, IAM roles, EKS clusters and other resources.

**GitHub Actions**

Runs CI pipelines, tests, security checks and image builds.

**ArgoCD**

Uses Git as the source of truth and continuously reconciles Kubernetes workloads to the approved desired state.

**Prometheus**

Collects metrics to monitor infrastructure and application health.

**Vault**

Provides secure secret storage and controlled credential access.

### End-to-end flow

```text
Developer
    |
    v
GitHub
    |
    v
GitHub Actions
    |
    +---- Tests
    |
    +---- Security Scans
    |
    +---- Image Build
    |
    v
Container Registry
    |
    v
GitOps Repository
    |
    v
ArgoCD
    |
    v
Kubernetes
    |
    +---- Vault: Secrets
    |
    +---- Prometheus: Metrics
    |
    v
Monitoring and Operations
```

Zero-trust principles include:

- Least privilege.
- Strong identity.
- Short-lived credentials where possible.
- Continuous verification.
- Network segmentation.
- Secure secret management.
- Audit logging.

## Question 5 — Questions for the hiring manager

**Question:**

What are the top three questions you will ask the hiring manager at the end of your next interview?

Recommended questions:

1. What would make someone successful in this role during the first 90 days?
2. What are the biggest reliability, automation or operational challenges currently facing the platform team?
3. How does the team measure deployment quality, service reliability and engineering improvements?

Choose questions that fit the actual discussion.

---

# 8. Final Completion Checklist

## Mastery audit

- [ ] Reviewed Linux, Git and Containers.
- [ ] Reviewed Cloud and Infrastructure as Code.
- [ ] Reviewed Kubernetes and GitOps.
- [ ] Reviewed Observability and SRE.
- [ ] Reviewed DevSecOps and Disaster Recovery.
- [ ] Reviewed System Design and STAR.
- [ ] Can explain the architecture of each pillar.
- [ ] Can explain the main failure mode of each pillar.

## War-room cheat sheet

- [ ] Created `war-room-cheatsheet.md`.
- [ ] Added Linux 60-second triage commands.
- [ ] Added Kubernetes incident commands.
- [ ] Added Terraform checks.
- [ ] Added Gitleaks scanning.
- [ ] Added Trivy image scanning.
- [ ] Can review the cheat sheet within five minutes.

## Interview playbook

- [ ] Reviewed three flagship project diagrams.
- [ ] Prepared a 60-second introduction.
- [ ] Prepared three-minute project explanation.
- [ ] Tested microphone.
- [ ] Tested camera.
- [ ] Prepared water and a quiet environment.
- [ ] Practised numbered troubleshooting explanations.
- [ ] Practised discussing trade-offs.
- [ ] Prepared a strategy for questions when stuck.
- [ ] Prepared a post-interview question tracker.

## Career launch plan

- [ ] Created `launch-plan.md`.
- [ ] Set weekly target of 15–20 targeted applications.
- [ ] Set weekly target of five referral messages.
- [ ] Scheduled one timed mock interview per week.
- [ ] Scheduled two 30-minute local break-and-fix drills per week.
- [ ] Reviewed top three or four GitHub repositories.
- [ ] Checked repository security.
- [ ] Prepared resume tailoring process.

## Capstone questions

- [ ] Answered all five questions aloud.
- [ ] Practised 60-second self-introduction.
- [ ] Practised three-minute flagship project pitch.
- [ ] Practised five-minute incident response.
- [ ] Explained the zero-trust platform.
- [ ] Prepared three hiring-manager questions.

## Final archive and cleanup

- [ ] Organized previous 90-day notes and diagrams.
- [ ] Verified no sensitive information is exposed.
- [ ] Checked local Docker containers.
- [ ] Checked Kind or Minikube clusters.
- [ ] Checked for stray cloud resources.
- [ ] Acknowledged completion of 90 days of disciplined learning.

---

# 9. Cleanup, Cost and Safety

Day 90 runs 100% offline.

No AWS resources need to be provisioned.

The PDF specifically asks you to verify that no local containers, temporary Kind/Minikube clusters or stray cloud resources remain from earlier labs.

## Check Docker containers

```bash
docker ps -a
```

If you find containers, inspect them before deciding whether to stop or remove them.

Do not remove unrelated containers or volumes.

## Check Kubernetes contexts and nodes

```bash
kubectl config get-contexts

kubectl get nodes
```

If using Kind:

```bash
kind get clusters
```

If using Minikube:

```bash
minikube profile list
```

Only delete a temporary lab cluster when you are certain it is no longer needed.

## Check cloud resources

Although Day 90 itself requires no cloud deployment, review earlier lab environments for resources that may still incur charges.

Check relevant AWS resources and billing through your account if you previously created cloud infrastructure.

Do not delete resources without confirming ownership and dependencies.

---

# 10. Suggested 30-Day Career Tracker

Use this table in `launch-plan.md`.

| Week | Applications | Referral messages | Mock interview | Break-and-fix drills |
|---|---:|---:|---|---|
| Week 1 | 15–20 | 5 | 1 | 2 |
| Week 2 | 15–20 | 5 | 1 | 2 |
| Week 3 | 15–20 | 5 | 1 | 2 |
| Week 4 | 15–20 | 5 | 1 | 2 |
| **Total target** | **60–80** | **20** | **4** | **8** |

Track actual results rather than marking targets complete in advance.

Suggested application tracker:

| Date | Company | Role | Resume tailored | Application status | Follow-up |
|---|---|---|---|---|---|
| | | | | | |
| | | | | | |
| | | | | | |

Suggested interview tracker:

| Date | Company | Round | Difficult question | Weak area | Improvement |
|---|---|---|---|---|---|
| | | | | | |
| | | | | | |

---

# 11. Final Validation Commands

Navigate to the project directory:

```bash
cd ~/DevOps-Winter-Arc/Week10/day90-launch-kit
```

Check files:

```bash
ls -lh
```

Expected:

```text
README.md
war-room-cheatsheet.md
launch-plan.md
capstone-answers.md
mastery-audit.md
archive/
```

Check document lengths:

```bash
wc -l README.md \
  war-room-cheatsheet.md \
  launch-plan.md \
  capstone-answers.md \
  mastery-audit.md
```

Review the war-room reference:

```bash
cat war-room-cheatsheet.md
```

Review the career plan:

```bash
cat launch-plan.md
```

Review capstone answers:

```bash
cat capstone-answers.md
```

Review the mastery audit:

```bash
cat mastery-audit.md
```

If the directory is a Git repository:

```bash
git status
```

Optional commit:

```bash
git add README.md \
  war-room-cheatsheet.md \
  launch-plan.md \
  capstone-answers.md \
  mastery-audit.md

git commit -m "Complete Day 90 DevOps Winter Arc grand finale"
```

---

# 12. Final Learning Outcomes

After completing Day 90, I should be able to:

1. Explain all six DevOps curriculum pillars.
2. Troubleshoot Linux issues quickly.
3. Harden Dockerfiles.
4. Design AWS Multi-AZ architecture.
5. Explain Terraform state and safe refactoring.
6. Troubleshoot Kubernetes failure states.
7. Explain GitOps reconciliation and rollback.
8. Correlate metrics, logs and traces.
9. Design a Defense-in-Depth security pipeline.
10. Explain RTO and RPO.
11. Lead a system design discussion.
12. Present six STAR+L stories.
13. Explain a flagship project confidently.
14. Respond to production incident questions.
15. Maintain a professional GitHub portfolio.
16. Execute a disciplined 30-day job search.
17. Perform regular technical mock interviews.

---

# 13. Final Reflection — 90 Days Completed

Before finishing the Winter Arc, take a few minutes to reflect.

Answer these questions honestly:

1. What was the most difficult topic during the 90 days?
2. Which project are you most confident explaining?
3. Which technical skill improved the most?
4. Which topic still requires additional practice?
5. What would you do differently if you started the Winter Arc again?
6. What is your next career milestone?
7. What is your plan for the next 30 days?

Do not judge your progress only by the number of tools you have used.

Consider whether you can:

- Explain the technology.
- Build with it.
- Troubleshoot it.
- Secure it.
- Monitor it.
- Communicate your decisions.

That is the real measure of engineering readiness.

---

# 14. Final Takeaway

**90 days built. Systems mastered. Go earn the offer.**

The DevOps Winter Arc has covered Linux, Git, Docker, AWS, Terraform, Kubernetes, GitOps, CI/CD, observability, DevSecOps, disaster recovery and system design.

Day 90 brings all these skills together into one final readiness and career-launch exercise.

Your next step is not to collect more tools or endlessly prepare.

Your next step is to demonstrate what you know through interviews, practical projects, technical explanations and consistent applications.

Keep learning, keep practising and keep improving.

---

<div align="center">

# DEVOPS WINTER ARC — DAY 90/90

## GRAND FINALE

**FINAL READINESS, CHEAT SHEET & CAREER LAUNCH PLAN**

*90 days built. Systems mastered. Go earn the offer.*

</div>
