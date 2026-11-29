

# Day 58 — Terraform Validation & Testing

## Objective

Learn how to validate Terraform configurations and input values, use preconditions and postconditions, write Terraform tests, and understand static analysis and security tools.

**Lab safety:** This practical lab uses the Terraform local provider to create a text file. It does not require AWS resources or cloud charges. Never commit Terraform state files, credentials, or secrets to GitHub.

---

## 1. Key Concepts

### Terraform validation workflow

| Command | Purpose |
|---|---|
| `terraform fmt` | Formats Terraform files consistently. |
| `terraform validate` | Checks configuration syntax and internal consistency. |
| `terraform plan` | Evaluates the configuration and previews proposed changes. |
| `terraform show` | Displays a saved plan or state in readable form. |
| `terraform apply` | Applies the planned changes. |
| `terraform destroy` | Removes resources managed by the configuration. |

`terraform validate` does not guarantee that `terraform plan` or `terraform apply` will succeed. Validation checks the configuration’s structure; planning and applying can reveal additional problems involving input values, provider behavior, permissions, or real infrastructure.

### Variable validation

Variable validation rules restrict which values an input variable may accept. If a value fails the condition, Terraform reports the custom `error_message`.

In this lab, `environment` accepts only `dev`, `test`, or `prod`. The value `stage` is invalid.

---

## 2. Practical Lab — Validate a Local Configuration

### Step 1: Create the lab directory

```bash
cd ~/DevOps-Winter-Arc/Week8-Terraform
mkdir -p day58-terraform-validation
cd day58-terraform-validation
```

### Step 2: Create `main.tf`

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "Use dev, test, or prod."
  }
}

resource "local_file" "report" {
  filename = "${path.module}/${var.environment}.txt"
  content  = "Validation passed for ${var.environment}."
}
```

### Code explanation

- `terraform.required_providers` declares the provider this configuration needs.
- `hashicorp/local` is the local provider. It manages local files rather than cloud infrastructure.
- `variable "environment"` declares an input variable whose value must be a string.
- `validation` checks whether the value is included in the allowed list.
- `contains(list, value)` returns `true` when the value is present in the list.
- `error_message` provides a clear explanation when the input fails validation.
- `resource "local_file" "report"` declares a local file resource.
- `filename` builds the file path using the selected environment, such as `dev.txt`.
- `content` sets the text written to the file.
- `${path.module}` refers to the directory containing this Terraform module.

### Step 3: Create `terraform.tfvars`

```hcl
environment = "dev"
```

Terraform automatically loads values from `terraform.tfvars` when running commands in this directory.

### Step 4: Format, initialize, and validate

```bash
terraform fmt -check
terraform fmt -recursive
terraform init
terraform validate
```

Expected result: formatting is clean, initialization completes, and validation reports that the configuration is valid.

### Step 5: Plan with a valid value

```bash
terraform plan
```

The plan should propose creating a local file ending in `dev.txt`.

To save and inspect a plan:

```bash
terraform plan -out=tfplan
terraform show tfplan
```

### Step 6: Test an invalid value

Change `terraform.tfvars` to:

```hcl
environment = "stage"
```

Run:

```bash
terraform plan
```

Terraform should reject the value and display the custom validation message:

```text
Use dev, test, or prod.
```

Record this error for the assignment.

Restore the valid value:

```hcl
environment = "dev"
```

Then run:

```bash
terraform plan
terraform apply
```

When prompted, enter `yes`.

Verify the generated file:

```bash
cat dev.txt
```

Expected content:

```text
Validation passed for dev.
```

### Step 7: Clean up

```bash
terraform destroy
```

When prompted, enter `yes`. The managed `dev.txt` file should be removed. Keep the configuration files for submission.

---

## 3. Why `terraform validate` Does Not Replace `terraform plan`

`terraform validate` checks whether the configuration is syntactically valid and internally consistent. It does not show the changes Terraform intends to make.

`terraform plan` evaluates the configuration with its input values and provider behavior, then previews the proposed changes. It can therefore reveal issues that `validate` does not.

**Conclusion:** Use both. Validation checks the configuration; planning previews the proposed operation.

---

## 4. Preconditions & Postconditions

Preconditions and postconditions are assertions associated with resources or data sources.

- **Precondition:** Checks an assumption before Terraform performs an operation.
- **Postcondition:** Checks an expected result after Terraform evaluates the resource or data source.
- If an assertion fails, Terraform reports the associated error message.

### Reference example

Save the following as `assertions-example.tf` for study. It is a **reference example and is not intended to be executed** as part of the main lab.

```hcl
resource "local_file" "report" {
  filename = "${path.module}/${var.environment}.txt"
  content  = "Validation passed for ${var.environment}."

  lifecycle {
    precondition {
      condition     = contains(["dev", "test", "prod"], var.environment)
      error_message = "Environment must be dev, test, or prod."
    }

    postcondition {
      condition     = self.content != ""
      error_message = "The report content must not be empty."
    }
  }
}
```

### Explanation

The precondition checks that the environment is one of the allowed values before the resource operation proceeds. The postcondition checks that the resulting file content is not empty.

The main lab already uses variable validation for the environment input. This reference example demonstrates the different purpose of lifecycle assertions.

**Difference:** A precondition checks an assumption before an operation; a postcondition verifies an expected result afterward.

---

## 5. Terraform Testing

Terraform tests help verify that configuration logic produces expected results. Test files use the `.tftest.hcl` or `.tftest.json` extension. The `terraform test` command discovers and runs the tests.

Terraform tests can run `plan` or `apply` operations. A test using `command = plan` checks planned values without creating infrastructure. Tests using `apply` can create real resources, so they must be designed carefully.

### Important test components

- **`run` block:** Defines a test run and whether it uses `plan` or `apply`.
- **`assert` block:** Checks a condition. If it is false, the test fails and displays `error_message`.
- **`expected_failures`:** Identifies custom conditions that the test expects to fail. The test passes only when the specified expected failures occur. It is useful for testing invalid inputs and other intentional failure cases.

### Local-file test example

Create `report.tftest.hcl` beside `main.tf`:

```hcl
variables {
  environment = "dev"
}

run "plans_dev_report" {
  command = plan

  assert {
    condition     = local_file.report.filename == "${path.module}/dev.txt"
    error_message = "The report filename should end in dev.txt."
  }

  assert {
    condition     = local_file.report.content == "Validation passed for dev."
    error_message = "The report content is incorrect."
  }
}
```

Run the test:

```bash
terraform test
```

The test checks that Terraform plans the expected filename and content. Because the run uses `command = plan`, it does not create the local file.

### Official test example

The official Terraform testing tutorial includes a test for an S3 bucket. It supplies a test input, runs a test operation, and asserts that the bucket name and uploaded file hashes match the expected values. The example demonstrates how assertions verify that configuration produces the intended results.

The official example uses AWS. For this lab, describe it as the requested official example, but use the local-file test above for your own run.

---

## 6. Static Analysis & Security Tools

Static analysis checks configuration files without needing to deploy the infrastructure. These tools help find issues before changes are applied.

| Tool | Main purpose | What it can detect |
|---|---|---|
| **TFLint** | Terraform linting | Terraform configuration problems, questionable patterns, and violations of configured linting rules. |
| **Checkov** | IaC policy and security checks | Infrastructure-as-Code settings that violate security or compliance policies. |
| **Trivy IaC scanning** | IaC security scanning | Security misconfigurations and risky infrastructure settings in supported IaC files. |

### Example of how the tools are used

Suppose a Terraform configuration defines a cloud storage resource with settings that might expose data.

- TFLint may flag a configuration issue or a rule violation.
- Checkov may report that the resource violates a security policy.
- Trivy may identify the insecure configuration as an IaC security finding.

These are illustrative examples. Exact findings depend on the configuration, tool version, and enabled rules or policies.

### Why human review is still necessary

Tool findings need human review because:

1. **Context matters:** A setting that is inappropriate in production may be acceptable in a temporary test environment.
2. **False positives occur:** A tool may flag a configuration that is intentional or already mitigated elsewhere.
3. **Tools can miss issues:** No scanner can identify every possible design flaw or risk.
4. **Risk requires judgment:** A person must decide the impact, priority, and appropriate fix—or document why a finding is acceptable.

**Summary:** TFLint focuses on Terraform linting; Checkov focuses on IaC policy and security checks; Trivy scans IaC for security misconfigurations. They complement one another but do not replace human review.

---

## 7. Submission Requirements

Submit or prepare:

1. `main.tf` and `terraform.tfvars`, with no secrets.
2. Outputs from `terraform fmt`, `terraform validate`, and `terraform plan`.
3. The invalid-input validation error and the corrected successful run.
4. An explanation of preconditions versus postconditions.
5. An explanation of `terraform test` and `.tftest.hcl`, including an official test example and what it verifies.
6. A comparison of TFLint, Checkov, and Trivy IaC scanning.
7. Confirmation that `dev.txt` was verified and `terraform destroy` was run.

Do not commit Terraform state files or secrets to GitHub.

---

## 8. Interview Questions & Answers

### 1. What is the difference between `terraform fmt` and `terraform validate`?

`terraform fmt` formats Terraform files consistently. `terraform validate` checks the configuration’s syntax and internal consistency. Formatting improves readability; validation checks whether the configuration is structurally valid.

### 2. Does `terraform validate` guarantee that `terraform apply` will succeed?

No. Validation does not check every condition that can affect planning or applying. Provider behavior, input values, permissions, remote infrastructure, and other runtime conditions can still cause failures.

### 3. What is variable validation?

Variable validation is a rule attached to an input variable. It checks whether the supplied value meets a condition. If it does not, Terraform reports the configured custom error message.

### 4. What are preconditions and postconditions?

They are assertions associated with resources or data sources. Preconditions check assumptions before an operation; postconditions verify expected results afterward.

### 5. What is a Terraform `check` block?

A `check` block defines assertions that Terraform evaluates to monitor conditions. A failed check reports a warning rather than necessarily stopping the operation. Preconditions and postconditions are different: their failures can block the operation or mark it as failed.

### 6. What is `terraform test` used for?

It runs automated tests of Terraform configurations or modules. Test files define runs and assertions to check whether the configuration behaves as expected. Tests can use `plan` to check planned values without creating infrastructure, or `apply` when actual resource behavior must be tested.

### 7. What do TFLint and Checkov do?

TFLint lints Terraform configurations and checks them against configured rules, including provider-specific rules. Checkov scans Infrastructure as Code against security and compliance policies. Both can help detect issues before deployment, but findings still require human review.

### 8. How are TFLint, Checkov, and Trivy different?

TFLint is primarily a Terraform linter. Checkov focuses on IaC policy and security checks. Trivy includes IaC scanning for security misconfigurations. Their checks overlap in places, so teams may use more than one to broaden coverage.

### 9. Why should a team use `terraform plan` before `terraform apply`?

`terraform plan` previews the proposed changes so the team can review what Terraform intends to create, modify, or destroy before applying those changes.

### 10. Why should Terraform state files and secrets not be committed to GitHub?

State files can contain sensitive infrastructure details and values. Secrets such as credentials or tokens must be protected. Keep them out of source control and use an appropriate secure storage method.

---

## 9. Useful Commands — Quick Reference

```bash
terraform fmt -check
terraform fmt -recursive
terraform init
terraform validate
terraform plan
terraform plan -out=tfplan
terraform show tfplan
terraform apply
terraform test
terraform destroy
```

