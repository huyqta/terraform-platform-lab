# TPL-06 · Quyền IAM theo từng vai trò

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-05](TPL-05.md)

Tách quyền người triển khai, node và workload. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_service_account và google_project_iam_member cho vai trò cấp project cần thiết.
2. Dùng google_storage_bucket_iam_member cấp quyền đọc riêng cho một bucket.
3. Kiểm tra principal bằng impersonation khi đã cấp quyền giả lập phù hợp.
4. So sánh đọc bucket được cấp và bucket đối chứng.

## Kiểm chứng

- gcloud storage ls "gs://$LAB_BUCKET" --impersonate-service-account="$READER_SA"

**Bàn giao** Ma trận principal–role–scope và hai kết quả kiểm tra.

**Đạt khi** Danh tính thử nghiệm đọc bucket được cấp và bị từ chối ở bucket đối chứng.

## Xử lý khi gặp lỗi

403 ở cả hai bucket → kiểm tra Token Creator riêng với quyền Storage và đợi IAM đồng bộ.

## Tự đánh giá

Khi nào IAM member ít ảnh hưởng hơn binding hoặc policy?

[Tài liệu tham khảo](https://docs.cloud.google.com/iam/docs/service-account-impersonation)
