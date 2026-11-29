# TPL-19 · Cloud Logging và log-based metric

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-15](TPL-15.md)

Tìm lỗi có cấu trúc và viết metric đếm lỗi ứng dụng. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Gọi /demo-error trên fixture hoặc port-forward, lấy request_id.
2. Lọc log theo k8s_container và jsonPayload.request_id.
3. Viết google_logging_metric theo dự án, namespace, container và status 503.
4. Tạo lỗi mới sau khi metric có hiệu lực, đối chiếu Logs Explorer và Metrics Explorer.

Mở `starter/04-observability/main.tf`. Xem cấu trúc `metric_descriptor` và giá trị filter, rồi đối chiếu bản ghi trước khi tạo metric. Đặt `TF_VAR_project_id="$PROJECT_ID"`, `TF_VAR_region="$REGION"` và `TF_VAR_public_host="$GATEWAY_IP"` khi thử root mẫu. Dùng request_id chỉ để truy vết trong log.

## Kiểm chứng

- gcloud logging read 'resource.type="k8s_container" AND jsonPayload.status=503' --project="$PROJECT_ID" --limit=5

**Bàn giao** Terraform log metric và log tương quan bằng request_id.

**Đạt khi** Có log 503 đúng request_id và metric tăng sau lỗi mới.

## Xử lý khi gặp lỗi

Không có metric → thử filter trong Logs Explorer, kiểm tra kiểu JSON và độ trễ ingest.

## Tự đánh giá

Vì sao không dùng request_id làm metric label?

[Tài liệu tham khảo](https://docs.cloud.google.com/logging/docs/logs-based-metrics/counter-metrics)
