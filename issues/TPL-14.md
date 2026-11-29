# TPL-14 · GKE Ingress và health check

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-13](TPL-13.md)

Viết Ingress cho ứng dụng HTTP và kiểm tra tuyến phía ngoài. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo Service riêng cho Ingress và bật container-native load balancing khi bài lab cần.

   Trong namespace `lab`, viết Service mới `health-ingress` có selector `app = "health"`, port 80 → 8080. Với cấu hình GKE container-native của bài, dùng `ClusterIP` và annotation `cloud.google.com/neg = "{\"ingress\": true}"` trong `metadata.annotations`. NEG (Network Endpoint Group) là nhóm địa chỉ Pod và port mà load balancer có thể dùng làm backend. Chạy `kubectl -n lab describe service health-ingress` sau khi apply để quan sát annotation, selector và events.

2. Viết kubernetes_ingress_v1 theo cấu hình controller GKE.

   Viết `kubernetes_ingress_v1` với annotation `kubernetes.io/ingress.class = "gce"` để chọn controller GKE. Trong rule HTTP, đặt path `/healthz`, `path_type = "Prefix"` và backend Service `health-ingress` cổng 80. Dùng tham chiếu Terraform tới tên Service nếu cùng root. Plan thêm Ingress, apply rồi xem `kubectl -n lab get ingress`. Việc cấp IP public và đánh dấu backend healthy có thể hoàn tất ở hai thời điểm khác nhau.

3. Kiểm tra events, forwarded path và backend health.

   Chạy `kubectl -n lab describe ingress health` (hoặc thay bằng tên Ingress anh đặt), lấy IP và thử `curl -i "http://$INGRESS_IP/healthz"`. Vào **Network services → Load balancing → Backend** để so trạng thái backend với readiness của Pod. Nếu HTTP 502/503, thử port-forward qua Service, sau đó xác minh NEG có endpoints và health check trỏ đúng cổng/đường dẫn. Khi cấu hình readiness không đủ để controller suy ra đúng, đọc tài liệu bài để cấu hình BackendConfig.

4. Dọn Ingress cùng Service chuyên dụng trước khi làm Gateway.

   Ghi lại IP và tên forwarding rule. Bỏ Ingress khỏi cấu hình, plan/apply và chờ load balancer biến mất, rồi dọn Service `health-ingress`. Giữ cluster, Deployment và Service `health` nếu làm TPL-15 ngay. Nếu sẽ nghỉ dài, dọn các root theo [runbook](../docs/runbook.md) rồi dựng lại khi học tiếp.

## Kiểm chứng

- kubectl -n lab describe ingress health
- curl -fsS "http://$INGRESS_IP/healthz"

**Bàn giao** Ingress Terraform và bảng tuyến.

**Đạt khi** Route /healthz trả 200 qua Ingress và có kiểm chứng dọn load balancer.

## Xử lý khi gặp lỗi

502 hoặc 503 → kiểm tra NEG, port, readiness và health check của load balancer.

## Tự đánh giá

Tại sao Pod Ready chưa đảm bảo backend bên ngoài Healthy?

[Tài liệu tham khảo](https://docs.cloud.google.com/kubernetes-engine/docs/concepts/ingress)
