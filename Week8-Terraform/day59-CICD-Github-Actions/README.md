# Day 59 — Terraform CI/CD with GitHub Actions

## 1. Overview

This lab demonstrates how to automate Terraform code checks using GitHub Actions.

The workflow runs when code is pushed to `main` or when a pull request targets `main`. It checks Terraform formatting, initializes the configuration, validates it, and creates an execution plan.

The workflow is for **continuous integration (CI)**. It does not deploy infrastructure and does not run `terraform apply`.

### Objectives

- Understand CI/CD for Infrastructure as Code (IaC).
- Understand GitHub Actions workflows, events, jobs, steps, and runners.
- Configure `push` and `pull_request` triggers.
- Run Terraform checks in a GitHub-hosted runner.
- Test a valid change, an intentionally failing change, and a corrected change.
- Verify that the CI workflow runs for a pull request.
- Understand branch protection, workflow permissions, secrets, and deployment approval gates.

## 2. Repository Structure

This task is part of the DevOps Winter Arc repository. The Day 59 documentation and Terraform configuration are kept together, while GitHub Actions workflow files are stored in the repository-root workflow directory.

```text
DevOps-Winter-Arc/
├── .github/
│   └── workflows/
│       └── day59-terraform-ci.yml
└── Week8-Terraform/
    └── day59-CICD-Github-Actions/
        ├── README.md
        ├── main.tf
        └── .terraform.lock.hcl
```

GitHub Actions discovers workflow files from the repository-root `.github/workflows/` directory. A workflow file placed inside the Day 59 project folder would not be discovered as a repository workflow.

The Terraform configuration is in a subfolder, so the workflow sets its working directory to:

```text
Week8-Terraform/day59-CICD-Github-Actions
```

The workflow path is relative to the repository root.

## 3. Terraform Configuration

The Day 59 example uses the Terraform `local` provider to plan the creation of a local text file. It does not configure AWS or another cloud provider.

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "local_file" "ci_example" {
  filename = "${path.module}/ci-example.txt"
  content  = "Terraform CI checks passed."
}
```

The plan should show one local-file resource to add. Since the workflow does not run `terraform apply`, it does not create the file.

## 4. GitHub Actions Workflow

The workflow file is:

```text
.github/workflows/day59-terraform-ci.yml
```

Its contents are:

```yaml
name: Day 59 - Terraform CI

on:
  push:
    branches:
      - main
  pull_request:
    branches:
      - main

permissions:
  contents: read

jobs:
  terraform:
    name: Terraform checks
    runs-on: ubuntu-latest

    defaults:
      run:
        working-directory: Week8-Terraform/day59-CICD-Github-Actions

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Set up Terraform
        uses: hashicorp/setup-terraform@v3

      - name: Check Terraform formatting
        run: terraform fmt -check -recursive

      - name: Initialize Terraform
        run: terraform init -backend=false

      - name: Validate Terraform
        run: terraform validate

      - name: Create Terraform plan
        run: terraform plan -input=false -lock=false
```

### Workflow explanation

| Component | Purpose |
|---|---|
| `name` | Gives the workflow a recognizable name in GitHub Actions. |
| `on.push` | Runs the workflow when a commit is pushed to `main`. |
| `on.pull_request` | Runs the workflow when a pull request targets `main`. |
| `permissions` | Grants the workflow read-only access to repository contents. |
| `jobs` | Defines the work GitHub Actions should execute. |
| `runs-on` | Selects a GitHub-hosted Ubuntu runner. |
| `working-directory` | Runs the Terraform commands from the Day 59 subfolder. |
| `steps` | Lists the actions and commands executed in order. |

### Why use `working-directory`?

The workflow YAML is at the repository root, but the Terraform files are in a subfolder. Setting `working-directory` tells each `run` step where to execute its command. Without it, Terraform would run from the repository root and might not find the Day 59 configuration.

## 5. Workflow Steps

### Step 1 — Checkout the repository

```yaml
- name: Checkout repository
  uses: actions/checkout@v4
```

This downloads the repository contents into the GitHub Actions runner so the workflow can access the Terraform files.

### Step 2 — Set up Terraform

```yaml
- name: Set up Terraform
  uses: hashicorp/setup-terraform@v3
```

This installs Terraform in the runner so the subsequent Terraform commands can execute.

### Step 3 — Check formatting

```bash
terraform fmt -check -recursive
```

This checks whether Terraform files are formatted consistently. The `-check` option reports formatting differences without changing the files. The `-recursive` option checks Terraform files in subdirectories as well.

### Step 4 — Initialize Terraform

```bash
terraform init -backend=false
```

This initializes the Terraform working directory and installs the required provider plugins. The `-backend=false` option skips backend initialization, so this lab does not need a remote state backend.

### Step 5 — Validate the configuration

```bash
terraform validate
```

This checks whether the Terraform configuration is syntactically valid and internally consistent. It does not deploy infrastructure.

### Step 6 — Create a plan

```bash
terraform plan -input=false -lock=false
```

This asks Terraform to calculate the proposed changes. `-input=false` prevents interactive input in CI. `-lock=false` disables state locking for this lab’s plan command.

A plan describes intended changes; it does not execute them. The workflow intentionally has no `terraform apply` step.

## 6. Create and Run the Workflow

From the repository root, create the workflow directory and file:

```bash
mkdir -p .github/workflows
nano .github/workflows/day59-terraform-ci.yml
```

Paste the workflow YAML from Section 4 and save the file.

Create the Day 59 project directory if needed:

```bash
mkdir -p Week8-Terraform/day59-CICD-Github-Actions
```

Place the Terraform configuration in `main.tf` inside that directory. Then run the checks locally before pushing:

```bash
cd Week8-Terraform/day59-CICD-Github-Actions

terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform plan -input=false -lock=false
```

Return to the repository root, stage the intended files, and inspect the staged changes:

```bash
cd ~/DevOps-Winter-Arc

git status --short
git add .github/workflows/day59-terraform-ci.yml
git add Week8-Terraform/day59-CICD-Github-Actions/main.tf
git add Week8-Terraform/day59-CICD-Github-Actions/.terraform.lock.hcl

git status --short
```

Commit and push:

```bash
git commit -m "Day59 - Add Terraform CI workflow"
git push origin main
```

If the push is rejected because the remote contains newer commits, first integrate those commits with `git pull --rebase origin main`, resolve any conflicts if prompted, and then push again. Do not use a force push to bypass the rejection.

After pushing, open the repository’s **Actions** tab and inspect the workflow run.

## 7. Extend and Test the Pipeline

The pipeline should be tested with a valid change, an intentionally failing change, a correction, and a pull request.

### 7.1 Push a valid change

The initial valid configuration was pushed to `main`. The workflow ran and completed successfully.

The expected successful run includes these steps:

1. Checkout repository
2. Set up Terraform
3. Check Terraform formatting
4. Initialize Terraform
5. Validate Terraform
6. Create Terraform plan

The plan for the local-file example should report one resource to add, zero to change, and zero to destroy.

### 7.2 Introduce a formatting error on a test branch

Create a separate test branch so the intentionally failing change is not pushed directly to `main`:

```bash
cd ~/DevOps-Winter-Arc

git switch main
git pull --rebase origin main
git switch -c day59-ci-test
```

Open the Terraform configuration:

```bash
nano Week8-Terraform/day59-CICD-Github-Actions/main.tf
```

Temporarily remove the space around the assignment operator in the `filename` line. For example, change:

```hcl
filename = "${path.module}/ci-example.txt"
```

to:

```hcl
filename="${path.module}/ci-example.txt"
```

This remains valid HCL but is not Terraform-formatted. Run the formatter check locally:

```bash
cd Week8-Terraform/day59-CICD-Github-Actions
terraform fmt -check -recursive
```

The check should fail because the file needs formatting. This is an intentional test failure.

Commit and push the test branch:

```bash
cd ~/DevOps-Winter-Arc

git add Week8-Terraform/day59-CICD-Github-Actions/main.tf
git commit -m "Day59 - Test Terraform formatting failure"
git push -u origin day59-ci-test
```

Open **Actions** in GitHub and inspect the run for `day59-ci-test`. The expected result is a failure at **Check Terraform formatting**.

### 7.3 Fix the formatting and confirm the workflow passes

Run Terraform’s formatter:

```bash
cd ~/DevOps-Winter-Arc/Week8-Terraform/day59-CICD-Github-Actions

terraform fmt -recursive
terraform fmt -check -recursive
```

The formatting check should now pass. Commit and push the correction:

```bash
cd ~/DevOps-Winter-Arc

git add Week8-Terraform/day59-CICD-Github-Actions/main.tf
git commit -m "Day59 - Fix Terraform formatting"
git push
```

GitHub Actions should start another run for the test branch. Confirm that the formatting, initialization, validation, and plan steps pass.

### 7.4 Open a pull request to `main`

On GitHub, create a pull request with:

- **Base branch:** `main`
- **Compare branch:** `day59-ci-test`

The `pull_request` trigger is configured for pull requests targeting `main`, so GitHub Actions should run the Terraform CI workflow for the pull request.

Open the pull request’s **Checks** section and confirm that the CI check runs. The corrected branch should pass the workflow.

## 8. Branch Protection and Security

### 8.1 Require CI checks before merging

Branch protection can prevent changes from being merged into `main` until required status checks pass.

To configure this in GitHub:

1. Open the repository’s **Settings**.
2. Open **Branches** or the repository’s branch rules settings.
3. Add or edit a rule targeting `main`.
4. Enable the option to require status checks before merging.
5. Select the Terraform CI check as a required check.
6. Save the rule.

With this protection enabled, a pull request cannot be merged until the required CI check passes. The exact settings available depend on the repository and GitHub plan.

### 8.2 Use minimal workflow permissions

The workflow uses:

```yaml
permissions:
  contents: read
```

This grants read access to repository contents, which is sufficient for checking out the code and running these Terraform checks. A CI workflow should not receive write permissions unless they are necessary for its task.

### 8.3 Protect credentials and state

Never commit:

- Cloud credentials or access keys.
- Secrets or tokens.
- Terraform state files.
- Sensitive `.tfvars` files.

Terraform state can contain sensitive values. Sensitive variable files may contain passwords, tokens, or other private information. Keep them out of version control and use appropriate secure storage when needed.

This lab uses a local provider and does not require AWS credentials.

### 8.4 Avoid automatic apply

This workflow does not run `terraform apply` because its purpose is to check and plan Terraform code, not to deploy infrastructure. Automatically applying changes on every push or pull request could create, modify, or destroy resources without review.

For future deployment pipelines, use protected environments and manual approval gates before applying infrastructure changes. For production use, pin GitHub Actions to reviewed versions or immutable commit SHAs.

## 9. Interview Questions and Answers

### 1. What is CI/CD for IaC?

CI/CD for Infrastructure as Code automates checks and delivery processes for infrastructure definitions such as Terraform configuration.

Continuous integration (CI) checks proposed changes early—for example, formatting, initialization, validation, and planning. Continuous delivery or deployment (CD) extends the process toward delivering or applying changes. This lab focuses on CI and does not deploy infrastructure.

### 2. What is a GitHub Actions workflow?

A GitHub Actions workflow is an automated process defined in a YAML file in the repository’s `.github/workflows/` directory. It is triggered by events such as pushes or pull requests and contains jobs made up of steps.

### 3. What is the difference between `push` and `pull_request` triggers?

- `push` runs the workflow when commits are pushed to a specified branch—in this lab, `main`.
- `pull_request` runs the workflow for a pull request targeting a specified branch—in this lab, `main`.

The push trigger checks changes that reach `main`; the pull request trigger checks proposed changes before they are merged.

### 4. Why run `fmt`, `validate`, and `plan` in CI?

- `terraform fmt -check -recursive` detects formatting differences.
- `terraform validate` checks the configuration for syntax and internal consistency.
- `terraform plan` calculates the proposed changes so they can be reviewed before execution.

Together, these checks catch common problems early without applying infrastructure changes.

### 5. What does `terraform init -backend=false` do?

`terraform init` initializes the Terraform working directory and installs required providers and modules. The `-backend=false` option skips backend initialization. This is useful for a CI validation workflow that does not need to connect to a configured remote backend.

### 6. Why avoid automatic `apply` on every pull request?

`terraform apply` executes the changes proposed by a plan. Running it automatically on every pull request could create, modify, or destroy infrastructure before a person has reviewed and approved the change. This lab uses CI checks and planning only.

### 7. What are workflow permissions and secrets?

Workflow permissions define what the GitHub Actions workflow is allowed to do through its token. This workflow grants only `contents: read`.

Secrets are sensitive values such as credentials or tokens. They should be stored using an appropriate secrets mechanism and only made available to workflows that need them. They must not be committed to the repository. This lab does not need cloud credentials.

### 8. What is branch protection?

Branch protection is a repository rule that restricts changes to a branch. It can require pull requests, reviews, and successful status checks before merging. Requiring the Terraform CI check helps prevent changes from being merged when the workflow fails.

## 10. Cost and Safety

This pipeline checks and plans Terraform only. It creates no AWS resources and does not need AWS credentials.

GitHub Actions usage may be subject to account or repository limits. Never commit Terraform state files, secrets, cloud credentials, or sensitive `.tfvars` files.

The workflow deliberately excludes `terraform apply`. Any future deployment workflow should use protected environments, manual approval gates, and carefully restricted permissions.
