# TPL-22 · Dataflow streaming Pub/Sub đến BigQuery

**Thời lượng dự kiến** 3 giờ  
**Điều kiện trước khi bắt đầu** [TPL-21](TPL-21.md)

Quản lý tài nguyên phụ thuộc và vòng đời job có giới hạn. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Chọn bản classic template PubSub_Subscription_to_BigQuery cố định theo region và kiểm tra tham số.
2. Viết worker service account quyền tối thiểu, staging bucket, network và giới hạn worker theo schema provider.
3. Viết google_dataflow_job, chỉ chạy khi lab có cửa sổ thực hành.
4. Publish event mới, query đúng event_id rồi drain hoặc cancel theo mục tiêu.
5. Xác nhận job terminal trước khi dọn dữ liệu và network.

Khi chọn template, đọc tài liệu bản template và schema của provider để điền `template_gcs_path`, `temp_gcs_location`, `parameters`, service account và giới hạn số worker. Kiểm tra cách `on_delete` áp dụng cho tài nguyên. Dùng input subscription đã tạo. Trong thử nghiệm ngắn, gửi event mới sau khi job RUNNING, kiểm tra event_id rồi dừng job trước khi dọn root phụ thuộc.

## Kiểm chứng

- gcloud dataflow jobs list --region="$REGION" --project="$PROJECT_ID"
- Lọc BigQuery theo event_id và partition

**Bàn giao** Job Terraform, kết quả BigQuery và bằng chứng job dừng.

**Đạt khi** Đọc được event_id đúng từ BigQuery và Dataflow hết trạng thái RUNNING.

## Xử lý khi gặp lỗi

Job không tiến triển → kiểm tra worker IAM, network, template và subscription backlog.

## Tự đánh giá

Khi nào drain tốt hơn cancel và khi nào nên dùng subscription BigQuery trực tiếp?

[Tài liệu tham khảo](https://docs.cloud.google.com/dataflow/docs/guides/templates/provided/pubsub-subscription-to-bigquery)
