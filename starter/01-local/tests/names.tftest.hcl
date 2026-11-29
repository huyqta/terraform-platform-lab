run "names_follow_environment" {
  command = apply

  variables {
    environment = "dev"
    components  = ["worker", "api"]
  }

  assert {
    condition     = output.names["api"] == "dev-api" && output.names["worker"] == "dev-worker"
    error_message = "Tên phải gắn đúng tiền tố môi trường cho từng component."
  }
}

run "reject_unknown_environment" {
  command = plan

  variables {
    environment = "prod"
  }

  expect_failures = [var.environment]
}
