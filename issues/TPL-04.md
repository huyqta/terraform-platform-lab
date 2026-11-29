# TPL-04 · Dựng bucket Cloud Storage đầu tiên

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-03](TPL-03.md)

Viết resource Google có quyền truy cập riêng tư. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Mở starter/02-bucket, điền terraform.tfvars từ file mẫu.
2. Chạy thử terraform test rồi mới lập plan cloud.
3. Cloud apply, tải tệp marker giả và đọc lại.
4. Xóa đúng marker rồi destroy, xác nhận bucket lab biến mất.

Dùng `starter/02-bucket`. Điền tên bucket duy nhất và đúng project lab vào `terraform.tfvars`. Đặt biến shell tương ứng cho bước đối chiếu. Dùng nội dung giả cho marker. `force_destroy = false` khiến bài dọn bị chặn nếu còn object, giúp anh phát hiện thao tác thiếu.

```bash
cp terraform.tfvars.example terraform.tfvars
# Điền project ID, tên bucket và region sau lệnh cp.
terraform init -input=false
terraform validate
terraform test
terraform plan -out=lab.tfplan
terraform apply lab.tfplan
export LAB_BUCKET="$(terraform output -raw bucket_name)"
printf 'terraform-platform-lab\n' > marker.txt
gcloud storage cp marker.txt "gs://$LAB_BUCKET/marker.txt"
gcloud storage cat "gs://$LAB_BUCKET/marker.txt"
gcloud storage rm "gs://$LAB_BUCKET/marker.txt"
terraform plan -destroy -out=cleanup.tfplan
terraform apply cleanup.tfplan
gcloud storage buckets describe "gs://$LAB_BUCKET"
```

Lệnh cuối kỳ vọng bucket không còn tồn tại. Lỗi 403 cần được kiểm tra qua tài khoản có quyền hoặc Inventory trong console.

## Kiểm chứng

- gcloud storage buckets describe "gs://$LAB_BUCKET"
- gcloud storage cat "gs://$LAB_BUCKET/marker.txt"

**Bàn giao** Bucket riêng tư, test mock và bằng chứng dọn tài nguyên.

**Đạt khi** Test mock xanh, đọc được marker đúng và bucket biến mất sau destroy.

## Xử lý khi gặp lỗi

409 → tên bucket đã có toàn cầu, đổi hậu tố và kiểm tra lại plan.

## Tự đánh giá

Mock provider chứng minh điều gì về cấu hình?

[Tài liệu tham khảo](https://docs.cloud.google.com/storage/docs/terraform-create-bucket)
