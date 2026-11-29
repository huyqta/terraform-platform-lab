# TPL-06 · Quyền IAM theo từng vai trò

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-05](TPL-05.md)

Tách quyền người triển khai, node và workload. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_service_account và google_project_iam_member cho vai trò cấp project cần thiết.

   Mở một root riêng `work/tpl-06`. Tạo hai bucket riêng tư tương tự TPL-04 và đặt tên rõ là bucket cho phép và bucket đối chứng. Viết `google_service_account.reader` với `account_id = "tpl-lab-reader"`. IAM (Identity and Access Management) quyết định *ai* có *quyền gì* lên *đối tượng nào*. Liệt kê trong bảng ba danh tính: tài khoản triển khai, reader và node/workload của các bài sau. `google_project_iam_member` dùng cho vai trò thực sự cần toàn project, ví dụ vai trò node ở TPL-11. Để bài đối chứng có nghĩa, không cấp quyền đọc Storage ở cấp project cho reader.

2. Dùng google_storage_bucket_iam_member cấp quyền đọc riêng cho một bucket.

   Thêm `google_storage_bucket_iam_member.allowed_reader`. Trong block, `bucket` trỏ tới tên bucket cho phép, `role = "roles/storage.objectViewer"`, `member = "serviceAccount:${google_service_account.reader.email}"`. Tham chiếu này giúp Terraform nhận ra phụ thuộc. Dùng resource kiểu `*_iam_member` để thêm một thành viên vào một vai trò. Đọc plan và kiểm tra chỉ có grant ở đúng bucket, rồi apply và dùng tài khoản triển khai tải một marker lên mỗi bucket.

3. Kiểm tra principal bằng impersonation khi đã cấp quyền giả lập phù hợp.

   Để chạy lệnh với danh tính reader, cho **tài khoản của anh** quyền `roles/iam.serviceAccountTokenCreator` trên service account reader (chẳng hạn qua `google_service_account_iam_member`). Đây là quyền mượn danh tính ngắn hạn. Quyền đọc Storage vẫn thuộc reader và được kiểm tra riêng. Đặt `READER_SA` bằng email đầy đủ của reader rồi dùng cờ `--impersonate-service-account="$READER_SA"` ở bước sau. Nếu lệnh báo không tạo được token, kiểm tra grant này trước khi sửa quyền Storage.

4. So sánh đọc bucket được cấp và bucket đối chứng.

   Chạy `gcloud storage ls "gs://$LAB_BUCKET" --impersonate-service-account="$READER_SA"` với bucket cho phép. Sau đó chạy lại với URI của bucket đối chứng. Kỳ vọng bước đầu thấy marker, bước sau trả 403. Nếu cả hai đều đọc được, kiểm tra quyền thừa kế ở project và xác nhận lệnh thực sự dùng impersonation. Nếu cả hai đều lỗi, ghi đúng thông báo để phân biệt lỗi token và lỗi đọc object. Dọn marker bằng tài khoản triển khai, rồi dọn quyền, bucket và service account dành riêng cho bài.

## Kiểm chứng

- gcloud storage ls "gs://$LAB_BUCKET" --impersonate-service-account="$READER_SA"

**Bàn giao** Ma trận principal–role–scope và hai kết quả kiểm tra.

**Đạt khi** Danh tính thử nghiệm đọc bucket được cấp và bị từ chối ở bucket đối chứng.

## Xử lý khi gặp lỗi

403 ở cả hai bucket → kiểm tra Token Creator riêng với quyền Storage và đợi IAM đồng bộ.

## Tự đánh giá

Khi nào IAM member ít ảnh hưởng hơn binding hoặc policy?

[Tài liệu tham khảo](https://docs.cloud.google.com/iam/docs/service-account-impersonation)
