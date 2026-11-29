# TPL-05 · Bootstrap backend Cloud Storage

**Thời lượng dự kiến** 2.5 giờ  
**Điều kiện trước khi bắt đầu** [TPL-04](TPL-04.md)

Tách vòng đời backend và cấu hình remote state locking. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo root bootstrap sở hữu bucket có versioning, chặn public và không force_destroy.
2. Thêm backend gcs với bucket có sẵn và prefix riêng.
3. Chạy init -migrate-state cho bucket ứng dụng hoặc resource local đã có state.
4. Xác nhận state list và chạy lại plan, rồi ghi cách khôi phục khi migrate lỗi.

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
