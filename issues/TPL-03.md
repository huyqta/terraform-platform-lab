# TPL-03 · Viết HCL và dự đoán Terraform plan

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-02](TPL-02.md)

Tự viết biến có kiểu, validation, for_each và output. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo main.tf mới rồi làm từng block trong starter/01-local.
2. Chạy plan có lưu file, apply đúng file và kiểm tra output.
3. Thêm scheduler vào components rồi đọc plan.
4. Đảo thứ tự giá trị đầu vào và chạy plan lần nữa.
5. Dọn local state bằng terraform destroy sau phần đối chiếu.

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
