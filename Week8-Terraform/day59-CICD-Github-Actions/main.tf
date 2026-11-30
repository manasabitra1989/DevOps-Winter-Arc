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
