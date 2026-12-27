# DAY 86 — CI/CD & DEVSECOPS INTERVIEW SPRINT

## Secure Pipelines, Supply-Chain Security & GitOps

**DevOps Winter Arc — Day 86/90**

![DevSecOps](https://img.shields.io/badge/Focus-DevSecOps-blue?style=flat-square)
![CI/CD](https://img.shields.io/badge/CI%2FCD-Automation-success?style=flat-square)
![GitOps](https://img.shields.io/badge/GitOps-ArgoCD-orange?style=flat-square)
![Security](https://img.shields.io/badge/Security-Zero%20Trust-red?style=flat-square)
![Cost](https://img.shields.io/badge/Cloud%20Cost-Zero-brightgreen?style=flat-square)

---

# 1. Objective

Day 86 focuses on mastering CI/CD and DevSecOps technical interviews by understanding production pipeline architecture, implementing security gates, practising GitOps deployment strategies and troubleshooting common production incidents.

The objective is to understand how application code moves from a developer's Git commit to a monitored production deployment while maintaining security, traceability, reliability and automation.

This assignment includes:

- End-to-end CI/CD architecture.
- GitHub Actions and Jenkins.
- DevSecOps security gates.
- Secret scanning using Gitleaks.
- Static code analysis using SonarQube.
- Container and IaC scanning using Trivy.
- SBOM generation.
- Image signing using Cosign.
- GitOps deployment using ArgoCD.
- Secrets management using HashiCorp Vault.
- Kubernetes admission control using Kyverno.
- Runtime threat detection using Falco.
- Six production incident playbooks.
- Ten timed interview questions.
- Two project architecture explanations.

**Execution environment:** Local machine.

**Cloud cost:** Zero AWS resources or EKS resources are required.

## Learning Outcomes

After completing Day 86, I should be able to:

1. Explain an end-to-end production DevSecOps pipeline.
2. Compare GitHub Actions and Jenkins.
3. Explain GitHub Actions OIDC authentication to AWS.
4. Understand the shift-left security approach.
5. Explain Gitleaks, SonarQube, Trivy and Falco.
6. Understand Docker image tagging using Git commit SHAs.
7. Explain SBOM generation and software supply-chain security.
8. Understand Cosign image signing and verification.
9. Explain pull-based GitOps with ArgoCD.
10. Understand Helm and Kustomize environment promotion.
11. Explain Blue/Green and Canary deployment strategies.
12. Understand HashiCorp Vault secrets delivery.
13. Explain Kyverno admission control.
14. Troubleshoot six common CI/CD and DevSecOps incidents.
15. Design secure and reliable CI/CD architecture.

---

# 2. Project Structure

Create the project directory:

```bash
mkdir -p ~/DevOps-Winter-Arc/Week10/day86-cicd-devsecops-sprint
cd ~/DevOps-Winter-Arc/Week10/day86-cicd-devsecops-sprint
```

Create the workflow and evidence directories:

```bash
mkdir -p .github/workflows
mkdir -p evidence
```

Recommended project structure:

```text
day86-cicd-devsecops-sprint/
│
├── README.md
├── notes.md
│
├── .github/
│   └── workflows/
│       └── devsecops-ci.yml
│
└── evidence/
    ├── yaml-validation.txt
    ├── actionlint-validation.txt
    ├── gitleaks-scan.txt
    ├── trivy-config-scan.txt
    ├── pipeline-architecture.txt
    ├── incident-playbooks.txt
    └── interview-practice.txt
```

The workflow file contains the CI pipeline blueprint.

The evidence folder stores actual validation and scanner outputs.

The notes file stores interview answers and concepts that need revision.

---

# 3. Understanding CI/CD

## 3.1 What is Continuous Integration?

Continuous Integration (CI) is the practice of frequently integrating code changes into a shared repository and automatically validating them.

When a developer pushes code or creates a pull request, the CI pipeline can:

- Check out source code.
- Install dependencies.
- Run linting.
- Execute unit tests.
- Perform static code analysis.
- Scan for exposed secrets.
- Build application artifacts.

The objective is to identify problems early, before code reaches production.

## 3.2 What is Continuous Delivery?

Continuous Delivery means that code changes are automatically built, tested and prepared for release.

The production deployment is generally controlled through an approval or release process.

## 3.3 What is Continuous Deployment?

Continuous Deployment automatically deploys every change that passes the required pipeline gates.

There is no mandatory manual approval between a successful pipeline and deployment.

## 3.4 CI vs CD

| Continuous Integration | Continuous Delivery/Deployment |
|---|---|
| Integrates code changes | Releases validated artifacts |
| Runs tests and checks | Deploys application changes |
| Detects integration problems | Delivers changes to environments |
| Focuses on code quality | Focuses on release and deployment |

---

# 4. End-to-End DevSecOps Pipeline

The assignment defines this delivery flow:

**Developer → GitHub → CI → Security → Build → Artifact → GitOps Deploy → Monitor**

## 4.1 Eight-stage architecture

```text
+----------------------+
|      DEVELOPER       |
|  Write and commit    |
|      application     |
+----------+-----------+
           |
           v
+----------------------+
|        GITHUB        |
| Source repository    |
| Pull requests        |
| Branch protection    |
+----------+-----------+
           |
           v
+----------------------+
|          CI          |
|   GitHub Actions     |
|       Jenkins        |
| Lint / Unit Tests    |
+----------+-----------+
           |
           v
+----------------------+
|     SECURITY         |
|       Gitleaks       |
|      SonarQube       |
| Secret and SAST      |
+----------+-----------+
           |
           v
+----------------------+
|        BUILD         |
|    Docker Build      |
|     Git SHA Tag      |
+----------+-----------+
           |
           v
+----------------------+
|       ARTIFACT       |
|        Trivy         |
|         SBOM         |
|        Cosign        |
| Image Registry       |
+----------+-----------+
           |
           v
+----------------------+
|     GITOPS DEPLOY    |
|        ArgoCD        |
|    Helm/Kustomize    |
| Kubernetes           |
+----------+-----------+
           |
           v
+----------------------+
|       MONITOR        |
|     Prometheus       |
|       Grafana        |
|        SLOs          |
+----------------------+
```

## 4.2 Explanation of each stage

### Stage 1 — Developer

The developer writes application code and commits changes.

Important practices:

- Use Git branches.
- Create pull requests.
- Follow code-review standards.
- Never commit credentials.
- Use meaningful commit messages.

### Stage 2 — GitHub

GitHub stores the application source code and triggers automation.

Important features:

- Repository management.
- Branch protection.
- Pull requests.
- GitHub Actions.
- Secrets and environment configuration.
- Commit history.
- Auditability.

### Stage 3 — Continuous Integration

GitHub Actions or Jenkins executes automated checks.

Typical tasks:

```text
Checkout
   |
Install dependencies
   |
Lint
   |
Unit tests
   |
Integration tests
   |
Build validation
```

A failed mandatory check should prevent the pipeline from promoting the change.

### Stage 4 — Security Gates

Security checks should run early in the development lifecycle.

Tools:

- Gitleaks for secret detection.
- SonarQube for static analysis and code quality.
- Dependency scanning for vulnerable libraries.
- IaC scanning for infrastructure misconfigurations.

### Stage 5 — Build

Docker builds the application container image.

Example:

```bash
docker build -t demo-app:$(git rev-parse HEAD) .
```

The Git commit SHA helps associate the image with its source revision.

### Stage 6 — Artifact Security

The built image is checked and secured.

Tools:

- Trivy: vulnerability scanning.
- SBOM: component inventory.
- Cosign: image signing.
- Container registry: artifact storage.

The same verified artifact should be promoted through environments rather than rebuilding different images for each environment.

### Stage 7 — GitOps Deployment

ArgoCD watches the GitOps repository.

When the desired configuration changes, ArgoCD reconciles the Kubernetes cluster with the desired state.

### Stage 8 — Monitoring

Prometheus collects metrics and Grafana displays them.

Monitor:

- HTTP error rate.
- Application availability.
- p95 and p99 latency.
- CPU and memory utilization.
- Pod restarts.
- Deployment health.
- SLO compliance.

---

# 5. CI Runners and Pipeline Hardening

## 5.1 GitHub Actions

GitHub Actions is an automation platform integrated with GitHub repositories.

It supports:

- Workflow automation.
- Pull-request checks.
- CI/CD pipelines.
- Matrix builds.
- Reusable workflows.
- Environment approvals.
- OIDC authentication.

Example workflow trigger:

```yaml
on:
  pull_request:
    branches: ["main"]

  push:
    branches: ["main"]
```

## 5.2 Jenkins

Jenkins is an open-source automation server used for CI/CD.

Features:

- Pipeline as Code.
- Jenkinsfile.
- Plugin ecosystem.
- Distributed build agents.
- Self-hosted runners.
- Custom integrations.
- Flexible pipeline stages.

Example Jenkinsfile:

```groovy
pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build') {
            steps {
                echo 'Building application'
            }
        }

        stage('Test') {
            steps {
                echo 'Running tests'
            }
        }

        stage('Security') {
            steps {
                echo 'Running security checks'
            }
        }
    }
}
```

## 5.3 GitHub Actions vs Jenkins

| Feature | GitHub Actions | Jenkins |
|---|---|---|
| Platform | GitHub integrated | Self-hosted or managed |
| Configuration | YAML workflows | Jenkinsfile |
| Plugins | Actions marketplace | Large plugin ecosystem |
| Maintenance | GitHub manages hosted runners | Organization manages Jenkins infrastructure when self-hosted |
| Customization | Good | Highly flexible |
| GitHub integration | Native | Requires integration |
| Scaling | Hosted or self-hosted runners | Distributed agents |

### When to choose each

Choose GitHub Actions when:

- Code is already hosted on GitHub.
- Native PR integration is important.
- The organization wants less CI infrastructure maintenance.

Choose Jenkins when:

- Extensive custom integrations are required.
- Existing enterprise Jenkins infrastructure is already established.
- Complex on-premises execution environments are required.

## 5.4 Ephemeral Runners

Ephemeral runners are temporary execution environments that are discarded after a job completes.

Benefits:

- Reduced persistence of compromised files.
- Cleaner build environments.
- Less cross-job contamination.
- Better isolation.

Important: Ephemeral runners should still use least-privilege permissions and isolated execution for untrusted code.

## 5.5 Least-Privilege Permissions

A workflow should receive only the permissions it needs.

Example:

```yaml
permissions:
  contents: read
```

For a trusted deployment job requiring OIDC:

```yaml
permissions:
  contents: read
  id-token: write
```

Do not grant OIDC token permissions to untrusted pull-request workflows unless the trust boundary has been carefully designed.

## 5.6 Pinning GitHub Actions

For production, pin third-party Actions to verified full commit SHAs.

Example format:

```yaml
uses: actions/checkout@<verified-full-commit-sha>
```

Version tags are easier to read but can move. Full commit SHA pinning makes the referenced action immutable.

Verify the selected commit belongs to the intended upstream project before using it.

---

# 6. Shift-Left Security Gates

Shift-left security means identifying security issues as early as possible in the development lifecycle.

Instead of waiting until production, security checks run during development and CI.

## 6.1 Gitleaks — Secret Detection

Gitleaks detects secrets such as:

- API keys.
- AWS access keys.
- Passwords.
- Tokens.
- Private keys.
- Other credential patterns.

Local scan:

```bash
docker run --rm \
  -v "$(pwd):/repo" \
  zricethezav/gitleaks:latest \
  detect --source=/repo --no-git
```

Expected result: no secrets detected in a clean repository.

If a credential is exposed:

1. Revoke or rotate it.
2. Investigate possible access.
3. Remove it from repository history where appropriate.
4. Introduce pre-commit and CI secret scanning.
5. Move credentials to a secrets manager.

Deleting a Git commit is not sufficient to make an exposed credential safe.

## 6.2 SonarQube — Static Application Security Testing

SonarQube analyzes source code for:

- Bugs.
- Vulnerabilities.
- Code smells.
- Maintainability issues.
- Security hotspots.
- Code quality problems.

Example conceptual pipeline:

```text
Source Code
    |
    v
Sonar Scanner
    |
    v
SonarQube Server
    |
    v
Quality Gate
    |
    v
Pass / Fail
```

A quality gate can block code promotion when configured conditions are not met.

## 6.3 Trivy — Vulnerability and Configuration Scanning

Trivy scans:

- Container images.
- Application dependencies.
- Operating-system packages.
- Infrastructure as Code.
- Kubernetes configuration.
- Other supported artifacts.

Local IaC scan:

```bash
docker run --rm \
  -v "$(pwd):/repo" \
  aquasec/trivy:latest \
  config /repo
```

Container image scan example:

```bash
trivy image demo-app:latest
```

Severity filtering:

```bash
trivy image \
  --severity HIGH,CRITICAL \
  --exit-code 1 \
  demo-app:latest
```

A configured gate should fail when matching vulnerabilities are detected.

Do not ignore findings merely to obtain a successful build.

## 6.4 SBOM — Software Bill of Materials

SBOM is an inventory of the software components and dependencies included in an application or artifact.

It can identify:

- Libraries.
- Dependency versions.
- Package metadata.
- Component relationships.
- Software supply-chain exposure.

Example generation using Syft:

```bash
syft demo-app:latest -o spdx-json > sbom.spdx.json
```

SBOM formats include:

- SPDX.
- CycloneDX.

An SBOM improves dependency visibility and vulnerability investigation.

## 6.5 Cosign — Container Image Signing

Cosign signs container images and allows verification of artifact authenticity and integrity.

Example:

```bash
cosign sign --key cosign.key \
  registry.example.com/demo-app@sha256:<digest>
```

Verification:

```bash
cosign verify --key cosign.pub \
  registry.example.com/demo-app@sha256:<digest>
```

Production signing workflows should protect signing identities and keys. Keyless signing is also possible using supported identity and transparency mechanisms.

Never put private signing keys in public repositories.

---

# 7. GitOps and Progressive Delivery

## 7.1 What is GitOps?

GitOps is an operational model in which Git stores the desired state of infrastructure and applications.

A GitOps controller continuously compares:

- Desired state in Git.
- Actual state in the cluster.

It reconciles differences according to its configured policies.

## 7.2 ArgoCD

ArgoCD is a declarative GitOps continuous delivery tool for Kubernetes.

Responsibilities:

- Monitor Git repositories.
- Compare desired and live state.
- Synchronize Kubernetes resources.
- Detect drift.
- Support health assessment.
- Support automated synchronization and self-healing.

## 7.3 Pull-Based vs Push-Based Deployment

| Push-based | Pull-based |
|---|---|
| CI sends deployment commands | Controller pulls desired state |
| CI needs cluster credentials | Cluster-side controller accesses Git |
| More deployment logic in CI | Reconciliation handled by GitOps |
| Drift handling often needs extra logic | Continuous comparison and reconciliation |

Pull-based GitOps reduces the need to expose direct Kubernetes write credentials to the CI runner.

## 7.4 Helm and Kustomize

**Helm**

Helm packages Kubernetes applications into reusable charts.

**Kustomize**

Kustomize customizes Kubernetes YAML using overlays and patches without requiring templating.

Example environment structure:

```text
gitops-repository/
│
├── base/
│   ├── deployment.yaml
│   └── service.yaml
│
└── overlays/
    ├── dev/
    │   └── kustomization.yaml
    ├── staging/
    │   └── kustomization.yaml
    └── production/
        └── kustomization.yaml
```

Promote the same verified artifact digest across environments.

## 7.5 Blue/Green Deployment

Blue/Green uses two application environments.

- Blue is the currently active environment.
- Green contains the new version.

After validating Green, traffic is switched to it.

If the new version fails, traffic can be routed back to Blue.

Benefits:

- Fast traffic switching.
- Easy rollback path.
- Reduced release risk.

## 7.6 Canary Deployment

Canary deployment releases a new version to a limited percentage of traffic first.

Example:

```text
Step 1: 5% traffic to Canary
Step 2: Monitor errors and latency
Step 3: Increase to 25%
Step 4: Evaluate SLOs
Step 5: Increase to 50%
Step 6: Complete rollout to 100%
```

If the Canary fails its health checks, abort the rollout.

## 7.7 Rollback

A GitOps rollback can be performed by reverting the GitOps repository to the previous known-good artifact reference.

Example:

```bash
git revert <bad-release-commit>
git push origin main
```

ArgoCD detects the Git change and reconciles the cluster.

Always verify actual application health after rollback.

---

# 8. Secrets Management and Runtime Security

## 8.1 HashiCorp Vault

Vault manages sensitive information such as:

- Database credentials.
- API keys.
- Service credentials.
- Certificates.
- Dynamic cloud credentials.

Vault supports dynamic secrets with limited lifetimes and revocation.

### How Vault works with Kubernetes

```text
Kubernetes Pod
      |
      v
ServiceAccount Identity
      |
      v
Vault Kubernetes Auth
      |
      v
Policy Verification
      |
      v
Authorized Secret
      |
      v
Application
```

The workload authenticates using an approved identity mechanism. Vault checks its policies and supplies authorized secrets.

This avoids hardcoding credentials in Git or container images.

## 8.2 Kyverno — Kubernetes Admission Control

Kyverno is a Kubernetes policy engine.

It can enforce policies such as:

- Require signed images.
- Restrict privileged containers.
- Require resource limits.
- Block images from unapproved registries.
- Require approved labels.

### Image signature verification

```text
CI Pipeline
    |
    v
Build Container
    |
    v
Trivy Scan
    |
    v
Cosign Sign
    |
    v
Container Registry
    |
    v
Kubernetes Deployment
    |
    v
Kyverno Admission Policy
    |
    +---- Verified: Allow
    |
    +---- Invalid: Reject
```

Kyverno verifies the image against the configured signature identity or key policy.

## 8.3 Falco — Runtime Threat Detection

Falco monitors runtime activity and detects suspicious behavior.

Examples:

- Unexpected shell execution inside a container.
- Suspicious process activity.
- Unexpected file modifications.
- Unusual access to sensitive paths.
- Suspicious privilege behavior.

Falco provides runtime visibility after deployment, complementing source and artifact scanning.

---

# 9. Practical Lab — Hardened DevSecOps Pipeline Blueprint

## 9.1 Create the project directory

```bash
mkdir -p ~/DevOps-Winter-Arc/Week10/day86-cicd-devsecops-sprint
cd ~/DevOps-Winter-Arc/Week10/day86-cicd-devsecops-sprint
```

Create the workflow directory:

```bash
mkdir -p .github/workflows
mkdir -p evidence
```

## 9.2 Create the workflow file

```bash
nano .github/workflows/devsecops-ci.yml
```

Paste the following locally verifiable CI blueprint:

```yaml
name: DevSecOps CI Pipeline

on:
  pull_request:
    branches: ["main"]

  push:
    branches: ["main"]

permissions:
  contents: read

jobs:
  security-and-build:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout source
        uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Secret scan (Gitleaks)
        uses: gitleaks/gitleaks-action@v2

      - name: Build immutable image (Git SHA tag)
        run: docker build -t demo-app:${{ github.sha }} .

      - name: Vulnerability gate (Trivy)
        uses: aquasecurity/trivy-action@0.28.0
        with:
          image-ref: demo-app:${{ github.sha }}
          severity: HIGH,CRITICAL
          exit-code: "1"
          ignore-unfixed: true
```

Save and exit.

**Important:** This is a CI blueprint based on the assignment's sample, with conservative workflow permissions. It is not a complete production deployment pipeline.

The assignment's example includes a job-level `id-token: write` permission for OIDC. This should be added only to a separate trusted deployment job that actually needs AWS authentication, not to a general untrusted pull-request job.

Production hardening should also pin third-party Actions to verified full commit SHAs.

## 9.3 Understand the YAML

### Workflow name

```yaml
name: DevSecOps CI Pipeline
```

Defines the name displayed in GitHub Actions.

### Triggers

```yaml
on:
  pull_request:
    branches: ["main"]

  push:
    branches: ["main"]
```

The workflow runs for pull requests targeting `main` and pushes to `main`.

### Permissions

```yaml
permissions:
  contents: read
```

Provides read-only repository access by default.

### Runner

```yaml
runs-on: ubuntu-latest
```

Uses a GitHub-hosted Ubuntu runner.

### Checkout

```yaml
uses: actions/checkout@v4
```

Retrieves source code.

### Gitleaks

```yaml
uses: gitleaks/gitleaks-action@v2
```

Scans repository content for possible secrets.

### Docker Build

```yaml
run: docker build -t demo-app:${{ github.sha }} .
```

Builds an image using the current commit SHA.

### Trivy

```yaml
uses: aquasecurity/trivy-action@0.28.0
```

Scans the built image for HIGH and CRITICAL vulnerabilities.

```yaml
exit-code: "1"
```

Causes the step to fail when matching findings are detected.

The Docker build requires a Dockerfile in the repository root. The supplied workflow is a blueprint and should not be described as fully executed until the application source and Dockerfile exist and the workflow has actually run.

---

# 10. Local Verification

## 10.1 Check prerequisites

```bash
python3 --version
docker --version
```

Check Docker daemon:

```bash
docker info
```

If Docker is not running, start Docker Desktop or the appropriate local Docker service before executing scanner commands.

## 10.2 Validate YAML syntax

Install PyYAML if needed:

```bash
python3 -m pip install --user PyYAML
```

Validate:

```bash
python3 -c "import yaml; yaml.safe_load(open('.github/workflows/devsecops-ci.yml')); print('YAML valid')"
```

Expected:

```text
YAML valid
```

This checks YAML syntax. It does not fully validate GitHub Actions workflow semantics or execute the workflow.

## 10.3 Validate with actionlint

If actionlint is installed:

```bash
actionlint .github/workflows/devsecops-ci.yml
```

Review any reported workflow or expression issues.

## 10.4 Run Gitleaks

```bash
docker run --rm \
  -v "$(pwd):/repo" \
  zricethezav/gitleaks:latest \
  detect --source=/repo --no-git
```

This performs a filesystem scan of the repository.

For Git history scanning, use a Git-aware scan with the correct repository history available.

## 10.5 Run Trivy

```bash
docker run --rm \
  -v "$(pwd):/repo" \
  aquasec/trivy:latest \
  config /repo
```

This checks supported IaC and configuration files for security misconfigurations.

A scan may return findings. Review their severity and recommended remediation rather than assuming that a completed scan means the repository is secure.

## 10.6 Save evidence

```bash
python3 -c "import yaml; yaml.safe_load(open('.github/workflows/devsecops-ci.yml')); print('YAML valid')" \
  | tee evidence/yaml-validation.txt
```

Gitleaks:

```bash
docker run --rm \
  -v "$(pwd):/repo" \
  zricethezav/gitleaks:latest \
  detect --source=/repo --no-git \
  2>&1 | tee evidence/gitleaks-scan.txt
```

Trivy:

```bash
docker run --rm \
  -v "$(pwd):/repo" \
  aquasec/trivy:latest \
  config /repo \
  2>&1 | tee evidence/trivy-config-scan.txt
```

The scanner output files must contain actual results from the local machine.

---

# 11. Six Essential CI/CD and DevSecOps Incident Playbooks

## Scenario 1 — Secret Committed to Git

### Problem

A developer accidentally commits an AWS access key, database password or API token.

### First Checks

- Identify which credential was exposed.
- Determine its permissions and scope.
- Check CloudTrail or relevant audit logs.
- Investigate suspicious access.
- Check whether the credential is still active.

### Safe Resolution

1. Revoke or rotate the exposed credential immediately.
2. Investigate possible unauthorized access.
3. Remove the secret from Git history where appropriate.
4. Add Gitleaks pre-commit and CI scanning.
5. Move secrets into Vault or a suitable secrets manager.
6. Review and improve repository controls.

**Important:** Deleting the commit does not revoke an exposed credential.

## Scenario 2 — Bad Release Breaks Production

### Problem

A new application release causes production errors, latency or availability issues.

### First Checks

Inspect Grafana:

- HTTP 5xx rate.
- p95/p99 latency.
- Application availability.
- Request volume.
- Resource utilization.

Inspect ArgoCD:

- Current sync revision.
- Application health.
- Deployment status.
- Resource differences.

### Safe Resolution

1. Confirm the release caused the incident.
2. Revert the GitOps repository to the previous known-good artifact digest.
3. Let ArgoCD reconcile.
4. Verify the application becomes healthy.
5. Confirm SLO recovery.
6. Investigate the faulty release after service recovery.

For Canary deployments, abort the rollout when metric gates fail.

For Blue/Green deployments, route traffic back to the healthy environment.

## Scenario 3 — Critical CVE Blocks Build

### Problem

Trivy finds a critical vulnerability and the pipeline fails.

### First Checks

- Inspect the Trivy report.
- Identify the affected package.
- Determine whether it is an OS package or application library.
- Check whether a fixed version is available.
- Confirm whether the affected component is included in the final image.

### Safe Resolution

1. Upgrade the vulnerable dependency or base image.
2. Rebuild the container.
3. Run Trivy again.
4. Review the updated scan.
5. Document a time-bound exception if no fix exists.
6. Apply compensating runtime controls where appropriate.

Never permanently disable the vulnerability gate just to make a build pass.

## Scenario 4 — Unsigned Image Rejected

### Problem

Kyverno rejects a container image because its signature cannot be verified.

### First Checks

- Inspect Kyverno admission events.
- Check Cosign signing logs.
- Verify the correct image digest.
- Check the signature identity or public key.
- Review the configured Kyverno policy.

### Safe Resolution

1. Correct the CI signing step.
2. Sign the correct immutable artifact.
3. Verify the image signature.
4. Update the GitOps deployment to the correct digest.
5. Redeploy through GitOps.
6. Verify the admission policy succeeds.

Never disable production signature verification to bypass the incident.

## Scenario 5 — Flaky or Slow CI Pipeline

### Problem

CI takes too long or fails inconsistently.

### First Checks

- Job duration.
- Cache hit rates.
- Runner resource usage.
- Dependency download time.
- Flaky test frequency.
- External service availability.

### Safe Resolution

- Add dependency caching.
- Use Docker layer caching.
- Run independent lint, test and security jobs in parallel.
- Isolate flaky integration tests.
- Use appropriate ephemeral runners.
- Measure performance improvements.

## Scenario 6 — Manual Drift in Production Cluster

### Problem

An engineer manually changes a Kubernetes resource outside GitOps.

### First Checks

- Check ArgoCD OutOfSync status.
- Inspect the resource diff.
- Check audit logs.
- Identify who made the change.
- Determine whether the change was authorized.

### Safe Resolution

1. Investigate the manual modification.
2. If unauthorized, allow ArgoCD self-healing to restore Git-defined state.
3. If approved, update the GitOps repository.
4. Restrict unnecessary human `kubectl` write access.
5. Review production RBAC.
6. Verify application health after reconciliation.

---

# 12. Ten High-Yield CI/CD and DevSecOps Interview Questions

## Q1. Walk through every stage of a production DevSecOps pipeline from Git push to live traffic monitoring.

**Answer:**

A developer pushes source code to GitHub. GitHub Actions or Jenkins starts the CI pipeline. It checks out the code and runs linting and unit tests. Gitleaks checks for exposed secrets and SonarQube performs static analysis. Docker builds an immutable image tagged with the Git commit SHA. Trivy scans the image, an SBOM records dependencies, and Cosign signs the artifact. The verified image digest is referenced in the GitOps repository. ArgoCD deploys the application to Kubernetes. Prometheus and Grafana monitor availability, latency, errors and SLOs.

## Q2. Compare GitHub Actions and Jenkins. When would an enterprise choose one over the other?

**Answer:**

GitHub Actions is integrated with GitHub repositories, pull requests, branch protection and workflow automation. Jenkins is a flexible automation server with a large plugin ecosystem and strong customization capabilities. Enterprises may choose GitHub Actions to simplify repository-integrated CI/CD and reduce infrastructure maintenance. Jenkins may be preferred when existing enterprise integrations, custom execution environments or legacy pipeline investments are important.

## Q3. How does GitHub Actions OIDC authentication to AWS work?

**Answer:**

GitHub Actions requests a short-lived OIDC identity token. AWS STS validates that token against the IAM role's trust policy and provides temporary credentials. The workflow uses those credentials to access authorized AWS resources. This avoids storing long-lived IAM access keys in GitHub secrets. The trust policy should restrict the trusted repository, branch or deployment identity.

## Q4. Why is pull-based GitOps safer than push-based deployments?

**Answer:**

In push-based deployment, CI directly sends commands to Kubernetes and requires cluster credentials. In pull-based GitOps, ArgoCD runs as a controller and retrieves desired configuration from Git. This reduces the need to expose Kubernetes write credentials to CI and provides a central, auditable desired state. ArgoCD also continuously detects drift and can reconcile unauthorized manual changes.

## Q5. Difference between Gitleaks, SonarQube, Trivy and Falco?

**Answer:**

Gitleaks detects secrets in source repositories. SonarQube performs static source-code analysis and code-quality checks. Trivy scans container images, dependencies and IaC configuration for vulnerabilities and misconfigurations. Falco monitors runtime activity and detects suspicious behavior in running workloads. Each tool protects a different part of the software lifecycle.

## Q6. Why should container images use immutable Git SHA tags instead of latest?

**Answer:**

The `latest` tag is mutable and can point to different images over time. A Git SHA tag identifies the source revision associated with the build and improves traceability and reproducibility. For stronger artifact identity, deployments should also use the immutable image digest and verify its signature.

## Q7. How do SBOMs, Cosign and Kyverno work together?

**Answer:**

SBOM provides an inventory of software components and dependencies. Cosign signs the container image to establish verifiable artifact integrity and identity. Kyverno verifies the image signature during Kubernetes admission. Together, these controls provide component visibility, artifact authenticity and deployment-time policy enforcement.

## Q8. How does HashiCorp Vault deliver secrets to Kubernetes Pods?

**Answer:**

A Kubernetes workload authenticates to Vault through an approved authentication method, commonly using its ServiceAccount identity. Vault validates the identity and associated policy, then provides the authorized secret. Dynamic credentials can have limited lifetimes and can be revoked. This avoids hardcoding credentials in Git or container images.

## Q9. A developer complains that Trivy and SonarQube slow down urgent hotfixes. How do you balance security and speed?

**Answer:**

I would optimize the pipeline without silently removing mandatory security controls. Independent checks can run in parallel, dependency and Docker layer caching can reduce repeated work, and incremental scanning can avoid unnecessary processing. For genuine emergencies, I would use a documented, approved and time-bound exception with compensating controls and a clear remediation deadline. Critical security gates should not be permanently bypassed.

## Q10. Explain how you design an automated rollback if post-deployment health checks or Prometheus SLOs degrade.

**Answer:**

Define rollout health metrics such as availability, error rate and latency. During a Canary rollout, evaluate Prometheus metrics against predefined thresholds. If the release violates the thresholds, pause or abort the rollout and route traffic back to the known-good version. Update the GitOps repository to the previous verified artifact digest so ArgoCD reconciles the desired state. Finally, verify SLO recovery and investigate the release.

---

# 13. Project Architecture Explanation Practice

The assignment requires explaining Project 1 (AWS CI/CD) and Project 12 (Supply-Chain Security) in under three minutes each.

## Project 1 — AWS CI/CD

### Architecture Flow

```text
Developer
    |
    v
GitHub Repository
    |
    v
GitHub Actions
    |
    v
Lint and Unit Tests
    |
    v
Security Scanning
    |
    v
Docker Build
    |
    v
Container Registry
    |
    v
Deployment
    |
    v
Monitoring
```

### Three-Minute Explanation

"My AWS CI/CD project demonstrates how application delivery can be automated using a secure and repeatable pipeline.

The developer commits code to GitHub, which triggers the CI workflow. The pipeline checks out the source, runs linting and tests, and performs security checks. Docker builds the application image, and the artifact is tagged with the source revision.

The verified image is stored in a container registry and deployed through the selected deployment process. Monitoring checks the application's health and helps detect failures after release.

The important benefits are automation, repeatability, faster feedback, traceability and reduced manual deployment errors."

Adjust this explanation to match the actual services and implementation in your project. Do not claim unimplemented integrations.

## Project 12 — Supply-Chain Security

### Architecture Flow

```text
Source Code
    |
    v
Gitleaks
    |
    v
SonarQube
    |
    v
Docker Build
    |
    v
Trivy Scan
    |
    v
SBOM Generation
    |
    v
Cosign Signing
    |
    v
Container Registry
    |
    v
Kyverno Verification
    |
    v
Kubernetes Deployment
    |
    v
Falco Runtime Monitoring
```

### Three-Minute Explanation

"My supply-chain security project focuses on securing application artifacts from source code to runtime.

Gitleaks scans the source repository for exposed secrets. SonarQube analyzes source code for quality and security issues. Docker builds an immutable container image, and Trivy scans it for vulnerabilities.

An SBOM records the software components included in the image. Cosign signs the image, and Kyverno verifies the signature before allowing the workload to run in Kubernetes.

Falco provides runtime threat detection after deployment.

This approach improves artifact traceability, integrity, vulnerability visibility and deployment security."

---

# 14. GitOps Environment Promotion

A production-ready delivery strategy should promote the same verified artifact through environments.

```text
              CI Pipeline
                  |
                  v
             Build Image
                  |
                  v
             Scan Artifact
                  |
                  v
             Generate SBOM
                  |
                  v
              Sign Image
                  |
                  v
             Immutable Digest
                  |
          +-------+-------+
          |               |
          v               v
        DEV             STAGING
          |               |
       Validate        Validate
          |               |
          +-------+-------+
                  |
             Approval
                  |
                  v
              PRODUCTION
                  |
                  v
             SLO Monitoring
                  |
          +-------+-------+
          |               |
          v               v
       Healthy          Unhealthy
          |               |
       Continue       Rollback
```

Important principles:

- Build once and promote the same artifact.
- Reference images by digest.
- Keep environment configuration separate.
- Require appropriate approvals for production.
- Use ArgoCD for reconciliation.
- Use automated health checks.
- Maintain a known-good rollback revision.

---

# 15. Troubleshooting Reference

| Problem | Possible cause | First action |
|---|---|---|
| Gitleaks job fails | Exposed secret pattern | Inspect finding and rotate any real credential |
| Docker build fails | Missing Dockerfile or dependency issue | Check build context and build logs |
| Trivy blocks build | HIGH/CRITICAL vulnerability | Inspect package and remediation |
| SonarQube gate fails | Quality gate condition not met | Inspect analysis report |
| OIDC authentication fails | Incorrect IAM trust policy or token claims | Review role trust and workflow identity |
| Cosign verification fails | Wrong digest or signing identity | Check signature and image reference |
| Kyverno rejects image | Signature policy not satisfied | Inspect admission events |
| ArgoCD OutOfSync | Live state differs from Git | Review resource diff |
| Canary fails | Error rate or latency threshold breached | Abort rollout and verify rollback |
| CI runs slowly | Poor caching or serial jobs | Profile durations and parallelize safe tasks |

---

# 16. Validation and Evidence Collection

Navigate to the project:

```bash
cd ~/DevOps-Winter-Arc/Week10/day86-cicd-devsecops-sprint
```

Check files:

```bash
find . -maxdepth 4 -type f | sort
```

Validate YAML:

```bash
python3 -c "import yaml; yaml.safe_load(open('.github/workflows/devsecops-ci.yml')); print('YAML valid')"
```

Validate GitHub Actions syntax if actionlint is installed:

```bash
actionlint .github/workflows/devsecops-ci.yml
```

Run Gitleaks:

```bash
docker run --rm \
  -v "$(pwd):/repo" \
  zricethezav/gitleaks:latest \
  detect --source=/repo --no-git
```

Run Trivy:

```bash
docker run --rm \
  -v "$(pwd):/repo" \
  aquasec/trivy:latest \
  config /repo
```

Capture evidence:

```bash
mkdir -p evidence
```

```bash
python3 -c "import yaml; yaml.safe_load(open('.github/workflows/devsecops-ci.yml')); print('YAML valid')" \
  > evidence/yaml-validation.txt
```

```bash
docker run --rm \
  -v "$(pwd):/repo" \
  zricethezav/gitleaks:latest \
  detect --source=/repo --no-git \
  > evidence/gitleaks-scan.txt 2>&1
```

```bash
docker run --rm \
  -v "$(pwd):/repo" \
  aquasec/trivy:latest \
  config /repo \
  > evidence/trivy-config-scan.txt 2>&1
```

Evidence must be collected from actual command executions. A saved command or example output is not proof that a scan completed successfully.

---

# 17. Day 86 Submission Checklist

## Practical Deliverables

- [ ] Created `day86-cicd-devsecops-sprint`.
- [ ] Created `.github/workflows/devsecops-ci.yml`.
- [ ] Understood each workflow section.
- [ ] Validated YAML syntax.
- [ ] Ran actionlint if available.
- [ ] Ran local Gitleaks scan.
- [ ] Ran local Trivy configuration scan.
- [ ] Saved actual validation and scanner outputs.

## Architecture Revision

- [ ] Understood all eight pipeline stages.
- [ ] Explained GitHub Actions.
- [ ] Explained Jenkins.
- [ ] Understood ephemeral runners.
- [ ] Understood least-privilege permissions.
- [ ] Understood OIDC authentication.
- [ ] Understood Gitleaks and SonarQube.
- [ ] Understood Trivy and SBOM.
- [ ] Understood Cosign.
- [ ] Understood ArgoCD and GitOps.
- [ ] Understood Helm and Kustomize.
- [ ] Understood Blue/Green and Canary.
- [ ] Understood Vault.
- [ ] Understood Kyverno.
- [ ] Understood Falco.

## Interview Practice

- [ ] Created `notes.md`.
- [ ] Practised all ten interview questions.
- [ ] Used a 90-second timer for each answer.
- [ ] Recorded questions where I hesitated.
- [ ] Rehearsed all six incident playbooks without looking.
- [ ] Explained Project 1 in under three minutes.
- [ ] Explained Project 12 in under three minutes.

## Submission Evidence

- [ ] Workflow YAML.
- [ ] YAML validation output.
- [ ] Gitleaks output.
- [ ] Trivy output.
- [ ] Eight-stage pipeline diagram.
- [ ] Interview notes.
- [ ] Incident playbook practice.
- [ ] Project explanation practice.

---

# 18. Cost and Safety Notes

Day 86 is a local interview sprint.

No AWS resources are required.

Do not create:

- EKS clusters.
- EC2 instances.
- NAT Gateways.
- Load Balancers.
- RDS databases.
- Production container registries.

Docker images and vulnerability databases may consume local disk space and require internet access to download.

Never paste real credentials into:

- Workflow YAML.
- Public Git repositories.
- Dockerfiles.
- README files.
- Screenshots.
- Interview notes.

Use short-lived OIDC credentials and an appropriate secrets manager for production workflows.

Treat scanner reports carefully because they may expose sensitive file paths or secret fragments.

---

# 19. Final Learning Summary

Day 86 develops the ability to design and explain secure production CI/CD pipelines.

The most important concepts are:

1. CI/CD architecture.
2. GitHub Actions and Jenkins.
3. Ephemeral runners and least privilege.
4. OIDC authentication.
5. Shift-left security.
6. Gitleaks and SonarQube.
7. Trivy vulnerability scanning.
8. SBOM generation.
9. Cosign image signing.
10. ArgoCD GitOps.
11. Helm and Kustomize.
12. Blue/Green and Canary deployment.
13. HashiCorp Vault.
14. Kyverno admission control.
15. Falco runtime security.
16. Production incident response.
17. Automated rollback using SLOs.

## Final Takeaway

**Shift left. Sign every build. Deliver with zero trust.**

A strong DevSecOps engineer does not simply know how to write a pipeline.

A strong engineer understands how to:

- Secure source code.
- Protect credentials.
- Validate application quality.
- Build immutable artifacts.
- Scan vulnerabilities.
- Generate SBOMs.
- Sign and verify container images.
- Deploy through GitOps.
- Enforce admission policies.
- Monitor runtime behavior.
- Roll back unhealthy releases.
- Maintain secure and auditable delivery workflows.

---

<div align="center">

**DEVOPS WINTER ARC — DAY 86/90**

**CI/CD & DEVSECOPS INTERVIEW SPRINT**

*Shift left. Sign every build. Deliver with zero trust.*

</div>
