# TPL-19 · Cloud Logging và log-based metric

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-15](TPL-15.md)

Tìm lỗi có cấu trúc và viết metric đếm lỗi ứng dụng. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Gọi /demo-error trên fixture hoặc port-forward, lấy request_id.

   Trong TPL-12 có Deployment health. Dùng Gateway TPL-15 hoặc mở port-forward trên Service health để gửi một request thử vào `/demo-error`. Ví dụ `curl -i http://127.0.0.1:8080/demo-error` khi port-forward chạy. Kỳ vọng HTTP 503 do fixture tạo. Sao chép `request_id` từ phần JSON và ghi thời điểm. Nếu chỉ chạy hộp mẫu bằng Python local, log sẽ ở terminal local. Muốn tìm ở Cloud Logging, gửi request tới bản đang chạy trên GKE và bật thu thập log workload.

2. Lọc log theo k8s_container và jsonPayload.request_id.

   Mở **Logging → Logs Explorer** trong đúng project và đặt khoảng thời gian gần request. Chạy truy vấn sau với request ID thật. Nếu rỗng, bỏ dòng cuối để xem log của container và đối chiếu với `kubectl -n lab logs deployment/health --since=10m`. Mở một bản ghi để xem liệu ứng dụng được phân tích thành `jsonPayload` hay còn ở `textPayload`.

   ```text
   resource.type="k8s_container"
   resource.labels.namespace_name="lab"
   resource.labels.container_name="health"
   jsonPayload.request_id="thay-bang-request-id"
   ```

3. Viết google_logging_metric theo dự án, namespace, container và status 503.

   Mở [mẫu observability](../starter/04-observability/main.tf). Trong root bài 19, viết block `google_logging_metric.synthetic_503`, thử filter trong Logs Explorer trước, rồi dùng `jsonPayload.status=503` và `jsonPayload.route="/demo-error"` cùng phạm vi namespace/container. Viết `metric_descriptor` có `metric_kind = "DELTA"`, `value_type = "INT64"`, nghĩa là số lỗi phát sinh trong một khoảng. Đừng dùng request ID làm nhãn metric vì mỗi request mới sẽ tạo thêm giá trị nhãn.

4. Tạo lỗi mới sau khi metric có hiệu lực, đối chiếu Logs Explorer và Metrics Explorer.

   Sau apply, gửi thêm một hoặc hai request 503 mới, giữ request ID và thời gian. Vào **Monitoring → Metrics Explorer**, chọn metric theo tên `logging.googleapis.com/user/tpl_synthetic_503` và resource Kubernetes Container, rồi tìm điểm dữ liệu ứng với thời gian thử. Bản ghi cũ giúp kiểm tra filter, còn phép thử metric cần log mới sau khi tạo metric. Nếu chưa thấy điểm, chờ ingestion và kiểm tra project, thời gian, kiểu số 503 và tên metric.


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
