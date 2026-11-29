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
