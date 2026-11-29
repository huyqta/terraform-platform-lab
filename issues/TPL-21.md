# TPL-21 · Pub/Sub và BigQuery bằng Terraform

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-07](TPL-07.md)

Dựng nền tảng dữ liệu và kiểm tra hợp đồng schema. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết topic, subscription riêng cho pipeline, dataset cùng region và table theo event_id/event_type/event_ts.

   Bật Pub/Sub và BigQuery API. Trong root analytics, viết `google_pubsub_topic` tên `tpl-events`, `google_pubsub_subscription` tham chiếu topic và `google_bigquery_dataset` ở vùng đã chọn. Thêm `google_bigquery_table` với schema JSON có `event_id` kiểu STRING, `event_type` kiểu STRING và `event_ts` kiểu TIMESTAMP; dùng `jsonencode` để viết schema dưới dạng HCL. Topic nhận sự kiện, subscription giữ tiến độ đọc cho một nhóm tiêu thụ, dataset chứa table. Ghi tên đầy đủ và location của mỗi đối tượng.

2. Đặt partition theo cột thời gian, quyền IAM publisher/subscriber và quyền dataset.

   Ở table, viết `time_partitioning` với `type = "DAY"` và `field = "event_ts"`. Partition chia dữ liệu theo ngày để truy vấn có thể bỏ qua phần ngoài khoảng. Dùng quyền Publisher trên topic cho danh tính gửi, Subscriber trên subscription cho worker của TPL-22, và quyền dữ liệu phù hợp trên dataset đích. Người chạy truy vấn cần quyền chạy job và quyền đọc dữ liệu. Sau plan/apply, dùng `bq show "$PROJECT_ID:$DATASET.$TABLE"` để đối chiếu schema và partition.

3. Publish sự kiện giả có event_id duy nhất.

   Đặt tên topic thật vào `TOPIC` và gửi một sự kiện giả duy nhất. Sau publish phải có message ID. Ghi riêng `event_id` do anh đặt vì đó là khóa truy vấn ở BigQuery; message ID là do Pub/Sub sinh. Bài này chưa có Dataflow, nên chưa kỳ vọng thấy hàng trong table. Tránh kéo/ack message trên subscription mà pipeline sắp dùng.

   ```bash
   EVENT_ID="tpl-$(date -u +%s)"
   EVENT_TS="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
   gcloud pubsub topics publish "$TOPIC" --project="$PROJECT_ID" \
     --message="{\"event_id\":\"$EVENT_ID\",\"event_type\":\"test\",\"event_ts\":\"$EVENT_TS\"}"
   ```

4. Chạy dry-run truy vấn có bộ lọc partition để ghi bytes processed.

   Trong BigQuery SQL Workspace, viết truy vấn chọn ba cột từ table vừa tạo, có `WHERE event_ts >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 1 DAY)`. Sao chép truy vấn sang `bq --location="$REGION" query --use_legacy_sql=false --dry_run` bằng cách truyền truy vấn qua stdin hoặc đối số. Dry run xác nhận cú pháp và báo số byte ước tính, không lấy hàng dữ liệu. Với table mới rỗng, 0 byte có thể là kết quả hợp lệ. Ghi location, bộ lọc ngày và số byte vào nhật ký.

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
