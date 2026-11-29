# TPL-04 · Dựng bucket Cloud Storage đầu tiên

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-03](TPL-03.md)

Viết resource Google có quyền truy cập riêng tư. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Mở starter/02-bucket, điền terraform.tfvars từ file mẫu.

   Mở [starter/02-bucket](../starter/02-bucket) và tạo bản sao thư mục cho phiên lab. Chạy `cp terraform.tfvars.example terraform.tfvars` trong bản sao. Tệp `.tfvars` cấp giá trị cho các `variable` đã khai báo. Điền Project ID từ TPL-02, region và tên bucket chữ thường có hậu tố riêng, ví dụ `tpl-hoc-20261129-abc123`. Tên bucket phải duy nhất trên toàn bộ Cloud Storage. Bật API như hướng dẫn [môi trường](../docs/environment.md). Đọc block resource mẫu và viết lại từng trường trước khi chạy: `location`, IAM cấp bucket và chặn truy cập công khai.

2. Chạy thử terraform test rồi mới lập plan cloud.

   Chạy `terraform init -input=false`, `terraform validate` và `terraform test`. Mẫu kiểm tra dùng Google provider giả lập, nên nó kiểm tra chính sách trong cấu hình mà không tạo bucket. Sau khi pass, chạy `terraform plan -out=lab.tfplan`. Ở lần đầu, tìm **1 to add** với đúng tên, vùng và cấu hình riêng tư. Tên project sai, lỗi quyền hoặc cảnh báo ngoài phạm vi là dấu hiệu cần xử lý trước khi apply.

3. Cloud apply, tải tệp marker giả và đọc lại.

   Chạy `terraform apply lab.tfplan` với plan vừa đọc. Gán `LAB_BUCKET` từ output theo đoạn lệnh bên dưới, tạo `marker.txt` chỉ có một dòng chữ giả, tải lên rồi đọc lại bằng `gcloud storage cat`. Đây là bài kiểm chứng đối tượng thực. So nội dung đọc với tệp local và chạy `gcloud storage buckets describe "gs://$LAB_BUCKET"` để xem bucket vừa tạo.

4. Xóa đúng marker rồi destroy, xác nhận bucket lab biến mất.

   Xóa đúng `marker.txt` trên bucket lab như lệnh bên dưới. Xem `gcloud storage ls "gs://$LAB_BUCKET"` và bảo đảm không còn object cần giữ. Chạy plan dọn rồi xác nhận nó xóa đúng một bucket trước khi apply. Dùng `describe` với cùng tài khoản để kiểm tra bucket không còn tồn tại. `force_destroy = false` sẽ ngăn xóa khi bucket còn dữ liệu. Giữ bản ghi đầu ra đã che tên project, chỉ commit cấu hình mẫu chứ không commit state, plan hoặc `.tfvars` thật.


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
