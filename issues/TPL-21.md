# TPL-21 · Pub/Sub và BigQuery bằng Terraform

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-07](TPL-07.md)

Dựng nền tảng dữ liệu và kiểm tra hợp đồng schema. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết topic, subscription riêng cho pipeline, dataset cùng region và table theo event_id/event_type/event_ts.
2. Đặt partition theo cột thời gian, quyền IAM publisher/subscriber và quyền dataset.
3. Publish sự kiện giả có event_id duy nhất.
4. Chạy dry-run truy vấn có bộ lọc partition để ghi bytes processed.

## Kiểm chứng

- gcloud pubsub topics describe "$TOPIC"
- bq show "$PROJECT_ID:$DATASET.$TABLE"

**Bàn giao** Root analytics và event contract.

**Đạt khi** Dataset, table, topic, subscription sẵn sàng và truy vấn hợp lệ.

## Xử lý khi gặp lỗi

Dataset location mismatch → truyền --location và xác nhận vị trí triển khai.

## Tự đánh giá

Phân biệt quyền ghi table với quyền tạo BigQuery job.

[Tài liệu tham khảo](https://docs.cloud.google.com/bigquery/docs/creating-partitioned-tables)
