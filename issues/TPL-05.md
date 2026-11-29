# TPL-05 · Bootstrap backend Cloud Storage

**Thời lượng dự kiến** 2.5 giờ  
**Điều kiện trước khi bắt đầu** [TPL-04](TPL-04.md)

Tách vòng đời backend và cấu hình remote state locking. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo root bootstrap sở hữu bucket có versioning, chặn public và không force_destroy.

   Tạo hai thư mục riêng `work/tpl-05/bootstrap` và `work/tpl-05/app`. Trong bootstrap, tự viết lại Terraform của TPL-04 với một tên bucket mới chỉ để lưu state. Thêm block `versioning { enabled = true }`, giữ `public_access_prevention = "enforced"`, `uniform_bucket_level_access = true` và `force_destroy = false`. Chạy init, plan, apply ở **bootstrap**, rồi lưu tên bucket thành `STATE_BUCKET`. Bản thân root bootstrap tiếp tục dùng state local trong bài này, vì bucket phải tồn tại trước khi cấu hình backend.

2. Thêm backend gcs với bucket có sẵn và prefix riêng.

   Sao chép `main.tf` local từ TPL-03 vào `app`, init và apply trước để tạo state có hai địa chỉ. Trước khi thêm backend, ghi lại `terraform state list` rồi dùng `terraform state pull` lưu bản sao state vào tệp riêng ngoài Git, chỉ cấp quyền đọc cho anh. Sau đó tạo `backend.tf` trong **app** theo mẫu, với tên bucket thật. Backend là nơi Terraform đọc và ghi snapshot state. Prefix là đoạn đường dẫn trong bucket, nên các root khác nhau cần prefix khác nhau. Block backend nhận giá trị cụ thể, không thể tham chiếu `var.*`.

   ```hcl
   terraform {
     backend "gcs" {
       bucket = "ten-bucket-state-da-tao"
       prefix = "tf/lab"
     }
   }
   ```

3. Chạy init -migrate-state cho bucket ứng dụng hoặc resource local đã có state.

   Trong **app**, xác nhận đã có bản sao state ở bước trước rồi chạy `terraform init -migrate-state`, đọc câu hỏi xác nhận Terraform đang chuyển *từ local sang gcs* và đồng ý khi bucket/prefix đúng. Máy cần ADC và quyền đọc/ghi object ở bucket backend. Dùng `gcloud storage ls "gs://$STATE_BUCKET/tf/lab/"` để xem state từ xa.

4. Xác nhận state list và chạy lại plan, rồi ghi cách khôi phục khi migrate lỗi.

   Chạy lại `terraform state list` trong **app** và so với danh sách trước đó, rồi chạy `terraform plan` để thấy **No changes**. Nếu thấy Terraform định tạo lại cả hai resource, dừng và kiểm tra bucket, prefix và workspace trước khi apply. Giữ bản sao gần nhất để phục hồi và không xóa backend khi root ứng dụng còn dùng. Khi hoàn tất: destroy **app** trước, đối soát các phiên bản object trong backend, rồi mới dọn **bootstrap** nếu không dùng cho bài sau.

## Kiểm chứng

- terraform state list
- gcloud storage ls "gs://$STATE_BUCKET/tf/lab/"

**Bàn giao** Root bootstrap và root dùng remote state.

**Đạt khi** State ở đúng prefix và plan sau migrate không thay đổi tài nguyên.

## Xử lý khi gặp lỗi

Lỗi khóa → kiểm tra tiến trình đang giữ khóa, chỉ tháo khóa của phiên đã chết sau khi xác minh.

## Tự đánh giá

Tại sao không xóa bucket backend cùng root tài nguyên ứng dụng?

[Tài liệu tham khảo](https://developer.hashicorp.com/terraform/language/backend/gcs)
