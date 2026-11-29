mock_provider "google" {}

run "bucket_is_private" {
  command = plan

  variables {
    project_id  = "course-example-project"
    bucket_name = "course-example-private-bucket"
  }

  assert {
    condition = (
      google_storage_bucket.lab.uniform_bucket_level_access &&
      google_storage_bucket.lab.public_access_prevention == "enforced" &&
      !google_storage_bucket.lab.force_destroy
    )
    error_message = "Bucket phải áp dụng IAM thống nhất, chặn public và giữ kiểm tra bucket rỗng."
  }
}
