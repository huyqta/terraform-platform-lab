# TPL-07 · Quản lý khóa mã hóa bằng Cloud KMS

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-06](TPL-06.md)

Dựng key ring, crypto key và mã hóa bucket bằng khóa quản lý riêng. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_kms_key_ring và google_kms_crypto_key cùng vị trí bucket.

   Chuẩn bị một bucket dữ liệu riêng ở region đã chọn, ví dụ `us-central1`. Bật Cloud KMS API. Viết `google_kms_key_ring.lab` với `location = var.region`, rồi `google_kms_crypto_key.bucket` với `key_ring = google_kms_key_ring.lab.id` và `purpose = "ENCRYPT_DECRYPT"`. Key ring gom các key, còn key quản lý các phiên bản có vật liệu mã hóa. Dùng cùng vị trí bucket và key.

2. Lấy service agent Cloud Storage rồi cấp roles/cloudkms.cryptoKeyEncrypterDecrypter ở cấp khóa.

   Viết data source `data "google_storage_project_service_account" "agent" { project = var.project_id }` để lấy địa chỉ service agent của Storage. Trong `google_kms_crypto_key_iam_member`, điền `crypto_key_id` bằng ID key, `role = "roles/cloudkms.cryptoKeyEncrypterDecrypter"` và `member = "serviceAccount:${data.google_storage_project_service_account.agent.email_address}"`. Đây là **danh tính của dịch vụ Storage**, tách với danh tính của anh. Lập plan và apply phần key, grant trước khi thêm mã hóa mặc định cho bucket.

3. Chỉ áp dụng default KMS key sau IAM, tải object mới và đọc metadata.

   Trong block bucket, thêm block `encryption` với `default_kms_key_name = google_kms_crypto_key.bucket.id`. Nếu cả hai cùng root, khai báo bucket phụ thuộc vào grant của key vì tham chiếu ID key chỉ tạo thứ tự với key. Apply, tải **một object mới** rồi chạy `gcloud storage objects describe "gs://$LAB_BUCKET/marker.txt"`. Tìm giá trị `kms_key` hoặc trường KMS tương ứng trong đầu ra và đọc lại nội dung bằng `gcloud storage cat`. Đợi IAM đồng bộ nếu gặp lỗi quyền ngay sau grant.

4. Dọn object và bucket thử nghiệm, ghi nhận vòng đời riêng của key ring và crypto key.

   Chỉ dọn object và bucket thử nghiệm của bài. Ghi lại ID, vị trí, trạng thái key version và phần Terraform dự kiến thực hiện khi dọn. Đọc [runbook](../docs/runbook.md) và quy trình KMS trước mọi thao tác hủy phiên bản. Khi khóa còn dùng cho dữ liệu cần giữ, dừng ở bước ghi nhận. Viết một dòng lý do bài kiểm tra phải tải object sau khi đổi cấu hình mã hóa.

## Kiểm chứng

- gcloud storage objects describe "gs://$LAB_BUCKET/marker.txt"

**Bàn giao** Root hoặc module mã hóa và metadata object đã rút gọn.

**Đạt khi** Object mới chỉ ra đúng Cloud KMS key và vẫn tải xuống được.

## Xử lý khi gặp lỗi

PERMISSION_DENIED → kiểm tra đúng service agent, phạm vi IAM và vị trí khóa.

## Tự đánh giá

Vì sao bật mã hóa mặc định không tự mã hóa lại mọi object cũ?

[Tài liệu tham khảo](https://docs.cloud.google.com/storage/docs/encryption/using-customer-managed-keys)
