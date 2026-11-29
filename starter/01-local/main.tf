terraform {
  required_version = ">= 1.12.2, < 2.0.0"
}

variable "environment" {
  type    = string
  default = "lab"

  validation {
    condition     = contains(["lab", "dev"], var.environment)
    error_message = "Môi trường chỉ nhận lab hoặc dev."
  }
}

variable "components" {
  type    = set(string)
  default = ["api", "worker"]
}

# Mỗi tên là một địa chỉ state ổn định, kể cả khi đổi thứ tự đầu vào.
resource "terraform_data" "component" {
  for_each = var.components

  input = {
    name        = "${var.environment}-${each.key}"
    environment = var.environment
  }
}

output "names" {
  value = { for key, component in terraform_data.component : key => component.output.name }
}
