# TPL-03 · Viết HCL và dự đoán Terraform plan

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-02](TPL-02.md)

Tự viết biến có kiểu, validation, for_each và output. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo main.tf mới rồi làm từng block trong starter/01-local.

   Từ gốc repo, tạo thư mục bài ngoài các mẫu: `mkdir -p work/tpl-03`, rồi `cd work/tpl-03`. Tạo `main.tf` bằng trình soạn thảo. Thư mục chứa những tệp `.tf` mà anh chạy lệnh trong bài này được gọi là *root module*, hay gọi ngắn là *root*. Terraform đọc các tệp `.tf` trong thư mục đó cùng nhau. Đặt mẫu [starter/01-local/main.tf](../starter/01-local/main.tf) cạnh cửa sổ làm bài. Viết từng nhóm theo thứ tự: block `terraform` khai phiên bản, hai block `variable`, block `resource "terraform_data" "component"`, cuối cùng `output "names"`. HCL (HashiCorp Configuration Language) là cú pháp của tệp này. Gạch chân trên giấy mọi chỗ `var.` đọc biến, `each.key` đọc khóa, và `component.output.name` lấy kết quả. Resource tích hợp `terraform_data` chỉ phục vụ bài local, không tạo tài nguyên GCP.

2. Chạy plan có lưu file, apply đúng file và kiểm tra output.

   Lưu tệp và chạy `terraform fmt`, `terraform init -input=false`, `terraform validate`, rồi `terraform plan -out=lab.tfplan`. Dấu `+` báo tạo, `~` báo sửa, và `-` báo xóa. Đọc phần tổng kết và kiểm tra có **2 to add, 0 to change, 0 to destroy**. Sau đó chạy `terraform apply lab.tfplan`, `terraform output -json names` và `terraform state list`. Đầu ra phải có `lab-api`, `lab-worker` và hai địa chỉ tương ứng. Tệp plan đã lưu cố định tập thay đổi Terraform sẽ áp dụng.

3. Thêm scheduler vào components rồi đọc plan.

   Giữ nguyên nội dung `main.tf`. Chạy riêng `terraform plan -var='components=["api","worker","scheduler"]' -detailed-exitcode`, rồi ngay dòng sau `echo "$?"`. Tìm dòng chứa `terraform_data.component["scheduler"]` và tổng **1 to add**. Mã thoát **2** báo có thay đổi dự kiến. Đây là lệnh quan sát, chưa apply.

4. Đảo thứ tự giá trị đầu vào và chạy plan lần nữa.

   Quay về tập ban đầu nhưng đổi thứ tự bằng `terraform plan -var='components=["worker","api"]' -detailed-exitcode`. Kết quả mong đợi là **No changes** và mã thoát **0**. Đối chiếu với TPL-01: `set(string)` và khóa `for_each` khiến địa chỉ của từng resource không phụ thuộc vị trí.

5. Dọn local state bằng terraform destroy sau phần đối chiếu.

   Ở chính `work/tpl-03`, chạy `terraform plan -destroy` và xem Terraform đề xuất xóa đúng hai đối tượng local. Chạy `terraform destroy`, gõ `yes` sau khi đọc lại và xác nhận `terraform state list` không còn địa chỉ nào. Nếu state còn đối tượng, xem thông báo destroy trước khi thử lại. Giữ `main.tf` cho bài sau. Phần lệnh tóm tắt bên dưới cũng chạy được trong thư mục bản sao anh vừa tạo.


Trong thư mục `starter/01-local`, viết lại từng block trong bản sao riêng để tự giải trước khi đối chiếu. `type = set(string)` làm thứ tự đầu vào không còn ý nghĩa. Tham chiếu ở output dùng kết quả resource đã xuất hiện trong state.

```bash
terraform fmt
terraform init -input=false
terraform validate
terraform plan -out=lab.tfplan
terraform apply lab.tfplan
terraform output -json names
terraform state list
terraform plan -var='components=["api","worker","scheduler"]' -detailed-exitcode
terraform plan -var='components=["worker","api"]' -detailed-exitcode
terraform destroy
```

Kỳ vọng lần lượt có hai địa chỉ ban đầu, sau đó plan thêm một địa chỉ với mã thoát 2, rồi plan không đổi với mã 0. Không apply hai plan so sánh.

## Kiểm chứng

- terraform output -json names
- terraform plan -detailed-exitcode

**Bàn giao** main.tf tự viết và bản tóm tắt hai plan.

**Đạt khi** Thêm scheduler chỉ tạo một địa chỉ mới, đảo thứ tự không đổi tài nguyên.

## Xử lý khi gặp lỗi

Mã thoát 2 từ detailed-exitcode nghĩa là có thay đổi chờ áp dụng.

## Tự đánh giá

Khi nào dùng for_each tốt hơn count?

[Tài liệu tham khảo](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each)
