# DAY 87 — SYSTEM DESIGN SPRINT

## DevOps Winter Arc — Architecture & Technical Interview Preparation

![System Design](https://img.shields.io/badge/Focus-System%20Design-blue?style=flat-square)
![AWS](https://img.shields.io/badge/Cloud-AWS-orange?style=flat-square)
![Kubernetes](https://img.shields.io/badge/Platform-Kubernetes-326CE5?style=flat-square)
![DevOps](https://img.shields.io/badge/Track-DevOps-success?style=flat-square)
![Cost](https://img.shields.io/badge/Cloud%20Cost-Zero-brightgreen?style=flat-square)

---

## 1. Overview

Day 87 focuses on mastering production-grade DevOps system design and architecture interviews.

The assignment requires designing three different enterprise-level systems, explaining technology choices, identifying failure scenarios, defending architectural trade-offs and practising structured technical interview responses.

Unlike infrastructure deployment assignments, Day 87 is primarily an architecture and communication exercise.

All work can be completed locally using Markdown, diagrams and spoken interview practice.

**No AWS resources or cloud deployments are required.**

## 2. Objective

The primary objective is to develop the ability to independently design, explain and defend complex production architectures.

The assignment covers three major architecture domains:

1. Highly Available Global Web Platform.
2. Enterprise CI/CD and GitOps Platform for 50+ microservices.
3. Multi-Region Disaster Recovery and Observability.

By completing Day 87, I should be able to:

- Clarify business and technical requirements.
- Translate requirements into architecture.
- Design highly available AWS infrastructure.
- Explain Kubernetes scaling and availability.
- Design secure CI/CD and GitOps workflows.
- Explain software supply-chain security.
- Design multi-region disaster recovery.
- Define and defend RTO and RPO.
- Identify single points of failure.
- Explain technology selection and trade-offs.
- Optimize cloud infrastructure costs.
- Communicate architecture confidently in technical interviews.

## 3. Assignment Deliverables

The assignment is divided into four supporting documents.

| File | Purpose |
|---|---|
| `design1-ha-web.md` | Architecture documentation for a highly available global web platform |
| `design2-gitops-platform.md` | Architecture documentation for enterprise CI/CD and GitOps |
| `design3-multi-region-dr.md` | Multi-region disaster recovery and observability architecture |
| `notes.md` | Interview questions, weak areas and personal revision notes |

This README acts as the main project guide and submission index. The detailed architecture designs and interview notes are maintained separately.

## 4. Project Structure

```text
day87-system-design-sprint/
│
├── README.md
│
├── design1-ha-web.md
│
├── design2-gitops-platform.md
│
├── design3-multi-region-dr.md
│
└── notes.md
```

### File responsibilities

**README.md**

Main project introduction, learning objectives, execution methodology and submission checklist.

**design1-ha-web.md**

Complete architecture documentation for Design 1.

**design2-gitops-platform.md**

Complete architecture documentation for Design 2.

**design3-multi-region-dr.md**

Complete architecture documentation for Design 3.

**notes.md**

Personal interview practice and improvement tracker.

## 5. System Design Methodology

All three architectures follow a consistent ten-step whiteboard methodology.

The objective is to demonstrate structured engineering thinking rather than simply listing technologies.

### Ten-step approach

1. Requirements and SLOs.
2. High-level architecture and request flow.
3. Technology selection and justification.
4. Scaling strategy.
5. High availability.
6. Security architecture.
7. Observability.
8. Failure modes and recovery.
9. Disaster recovery.
10. Cost optimization.

### Why this approach matters

Interviewers want to understand:

- Whether requirements are clarified before design begins.
- Whether architecture choices match the business problem.
- Whether failure scenarios are considered.
- Whether security is included from the beginning.
- Whether cost and operational complexity are understood.
- Whether the candidate can explain trade-offs clearly.

## 6. Time Management

Each architecture must be practised using a 40-minute design session.

| Activity | Time |
|---|---:|
| Clarify requirements | 5 minutes |
| Draw and explain architecture | 20 minutes |
| Defend failure modes, security and cost | 15 minutes |
| **Total** | **40 minutes** |

Complete all three architecture sessions independently.

Do not spend the entire session drawing boxes. Explain why each component exists and what happens when it fails.

## 7. Core Technical Domains Covered

Day 87 combines knowledge from several DevOps and cloud engineering domains.

### 7.1 AWS Architecture

- Amazon VPC.
- Public and private subnets.
- Availability Zones.
- Route 53.
- CloudFront.
- AWS WAF.
- Application Load Balancer.
- Amazon EKS.
- Amazon RDS.
- Amazon S3.
- ElastiCache.
- IAM.
- VPC Endpoints.
- AWS disaster recovery.

### 7.2 Kubernetes Architecture

- Pods and Deployments.
- Services and Ingress.
- Horizontal Pod Autoscaler.
- Karpenter.
- PodDisruptionBudgets.
- ResourceQuota.
- LimitRange.
- Kubernetes RBAC.
- NetworkPolicies.
- Multi-team namespace isolation.
- Progressive delivery.

### 7.3 CI/CD and GitOps

- GitHub Actions.
- Jenkins.
- Docker.
- Amazon ECR.
- ArgoCD.
- Helm.
- Kustomize.
- Argo Rollouts.
- OIDC authentication.
- Automated rollback.

### 7.4 DevSecOps

- Gitleaks.
- SonarQube.
- Trivy.
- Software Bill of Materials.
- Cosign.
- Kyverno.
- Least-privilege IAM.
- Supply-chain security.

### 7.5 Disaster Recovery

- Multi-AZ architecture.
- Multi-region architecture.
- RTO and RPO.
- Warm Standby.
- Pilot Light.
- Active-Active.
- Database replication.
- S3 Cross-Region Replication.
- Velero.
- Terraform.
- DNS failover.
- DR game days.

### 7.6 Observability

- Prometheus.
- Grafana.
- Loki.
- Jaeger.
- OpenTelemetry.
- Metrics, logs and traces.
- SLOs.
- Error budgets.
- Multi-window burn-rate alerts.

## 8. Architecture Documentation Standards

Every architecture document should be clear, structured and interview-ready.

Follow these documentation practices:

- Start with business and technical requirements.
- Include a readable architecture diagram.
- Explain the request or deployment flow.
- Justify major technology choices.
- Explain scaling and high availability.
- Include security and observability.
- Document failure scenarios.
- Explain disaster recovery.
- Include cost considerations.
- Discuss architectural trade-offs.
- Finish with a spoken interview explanation.

Use simple ASCII diagrams where possible so that the architecture remains readable directly in the terminal and GitHub.

## 9. Interview Preparation Strategy

The assignment includes ten high-yield system design questions.

Practise each answer aloud using a two-minute timer.

### Recommended answer structure

**Step 1 — State the problem**

Explain the requirement or challenge.

**Step 2 — Explain the design**

Describe the technologies and architecture.

**Step 3 — Explain the trade-off**

Discuss why the chosen solution is appropriate and what disadvantages it introduces.

**Step 4 — Explain failure handling**

Describe how the architecture responds when components fail.

**Step 5 — Conclude**

Summarize the business and operational benefits.

### Interview communication rules

- Avoid listing tools without explaining their purpose.
- Start with requirements before drawing architecture.
- State assumptions clearly.
- Explain single points of failure.
- Use actual metrics where available.
- Distinguish availability from disaster recovery.
- Never claim an RTO or RPO is achieved without testing.
- Explain why a simpler architecture might be better.
- Be honest about limitations.

## 10. Five-Minute Architecture Walkthrough

Choose one of the three designs and explain it without reading the document.

Recommended structure:

| Time | Explanation |
|---|---|
| 0:00–0:45 | Business requirements and SLOs |
| 0:45–1:30 | High-level architecture |
| 1:30–2:30 | Technology choices and scaling |
| 2:30–3:30 | Security and observability |
| 3:30–4:30 | Failure handling and DR |
| 4:30–5:00 | Cost and trade-offs |

### Opening statement

"For this design, I will first clarify the business and non-functional requirements. Then I will present the high-level architecture, explain the technology choices and discuss scaling, availability, security and observability. Finally, I will defend the architecture against failure scenarios and discuss cost and disaster recovery."

### Closing statement

"The architecture balances availability, security, scalability, operational complexity and cost. Its reliability depends not only on redundant infrastructure but also on tested recovery procedures and continuous monitoring."

## 11. Important Engineering Principles

### Design for failure

Assume that Pods, nodes, Availability Zones, databases and external dependencies can fail.

### Remove single points of failure

Identify critical dependencies and introduce appropriate redundancy.

### Use least privilege

Give users, workloads and automation only the permissions they require.

### Automate repeatable operations

Use CI/CD, GitOps and Infrastructure as Code to reduce manual errors.

### Monitor business outcomes

Track availability, latency, error rates and SLOs rather than relying only on infrastructure metrics.

### Prove disaster recovery

A recovery architecture is not proven until recovery procedures have been tested and measured.

### Optimize costs without compromising critical requirements

Use right-sizing, caching, lifecycle policies and appropriate service selection.

## 12. Local Execution and Validation

Navigate to the project directory:

```bash
cd ~/DevOps-Winter-Arc/Week10/day87-system-design-sprint
```

Check the project files:

```bash
ls -lh
```

Verify the expected structure:

```bash
find . -maxdepth 1 -type f -print | sort
```

Check that the four supporting documents contain content:

```bash
wc -l \
  design1-ha-web.md \
  design2-gitops-platform.md \
  design3-multi-region-dr.md \
  notes.md
```

Review the main README:

```bash
cat README.md
```

Review an individual architecture:

```bash
less design1-ha-web.md
```

Review all Markdown files in a Git repository:

```bash
git status
```

If this project is not yet a Git repository, initialize it:

```bash
git init
git add README.md \
  design1-ha-web.md \
  design2-gitops-platform.md \
  design3-multi-region-dr.md \
  notes.md

git commit -m "Complete Day 87 system design sprint"
```

## 13. Final Submission Checklist

### Project setup

- [ ] Created the Day 87 project directory.
- [ ] Created the main `README.md`.
- [ ] Created all three architecture documents.
- [ ] Created `notes.md`.
- [ ] Checked all filenames.
- [ ] Verified that the documents contain the required content.

### Architecture completion

- [ ] Completed Design 1 documentation.
- [ ] Completed Design 2 documentation.
- [ ] Completed Design 3 documentation.
- [ ] Added architecture diagrams.
- [ ] Explained all major technology choices.
- [ ] Covered scaling and high availability.
- [ ] Covered security.
- [ ] Covered observability.
- [ ] Covered failure modes.
- [ ] Covered disaster recovery.
- [ ] Explained cost and trade-offs.

### Interview preparation

- [ ] Practised all ten interview questions.
- [ ] Used the two-minute timer.
- [ ] Recorded weak areas.
- [ ] Completed three 40-minute architecture drills.
- [ ] Completed one five-minute spoken walkthrough.
- [ ] Explained at least three architectural trade-offs for each design.

### Final review

- [ ] Verified RTO and RPO concepts.
- [ ] Reviewed Kubernetes scaling.
- [ ] Reviewed GitOps architecture.
- [ ] Reviewed supply-chain security.
- [ ] Reviewed multi-region recovery.
- [ ] Reviewed observability.
- [ ] Verified the Git repository and commit if using Git.

## 14. Cost and Safety

Day 87 is an offline system design exercise.

No cloud resources are required.

Do not create AWS resources simply to demonstrate the architecture.

All diagrams, documentation and interview practice can be completed locally.

The AWS components discussed are architectural design choices, not resources deployed by this assignment.

## 15. Final Learning Outcomes

By completing Day 87, I should be able to:

1. Design a highly available AWS web platform.
2. Explain enterprise Kubernetes architecture.
3. Design secure CI/CD pipelines.
4. Explain GitOps deployment.
5. Design software supply-chain security.
6. Explain progressive delivery.
7. Design multi-region disaster recovery.
8. Define and measure RTO and RPO.
9. Explain observability architecture.
10. Defend architecture decisions in interviews.

---

## Final Takeaway

**Clarify requirements. Design for failure. Justify every trade-off.**

System design is not about using the maximum number of technologies. It is about selecting the simplest architecture that satisfies business requirements while maintaining reliability, security, scalability and cost efficiency.

A strong DevOps engineer understands individual tools.

A strong DevOps architect understands how those tools work together to deliver a reliable production system.

---

<div align="center">

**DEVOPS WINTER ARC — DAY 87/90**

**SYSTEM DESIGN & ARCHITECTURE INTERVIEW SPRINT**

*Think architecturally. Design for failure. Explain confidently.*

</div>
