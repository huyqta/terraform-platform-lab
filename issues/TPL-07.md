# TPL-07 · Quản lý khóa mã hóa bằng Cloud KMS

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-06](TPL-06.md)

Dựng key ring, crypto key và mã hóa bucket bằng khóa quản lý riêng. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_kms_key_ring và google_kms_crypto_key cùng vị trí bucket.
2. Lấy service agent Cloud Storage rồi cấp roles/cloudkms.cryptoKeyEncrypterDecrypter ở cấp khóa.
3. Chỉ áp dụng default KMS key sau IAM, tải object mới và đọc metadata.
4. Dọn object và bucket thử nghiệm, ghi nhận vòng đời riêng của key ring và crypto key.

## Kiểm chứng

- gcloud storage objects describe "gs://$LAB_BUCKET/marker.txt"

**Bàn giao** Root hoặc module mã hóa và metadata object đã rút gọn.

**Đạt khi** Object mới chỉ ra đúng Cloud KMS key và vẫn tải xuống được.

## Xử lý khi gặp lỗi

PERMISSION_DENIED → kiểm tra đúng service agent, phạm vi IAM và vị trí khóa.

## Tự đánh giá

Vì sao bật mã hóa mặc định không tự mã hóa lại mọi object cũ?

[Tài liệu tham khảo](https://docs.cloud.google.com/storage/docs/encryption/using-customer-managed-keys)
