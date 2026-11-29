# TPL-14 · GKE Ingress và health check

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-13](TPL-13.md)

Viết Ingress cho ứng dụng HTTP và kiểm tra tuyến phía ngoài. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo Service riêng cho Ingress và bật container-native load balancing khi bài lab cần.
2. Viết kubernetes_ingress_v1 theo cấu hình controller GKE.
3. Kiểm tra events, forwarded path và backend health.
4. Dọn Ingress cùng Service chuyên dụng trước khi làm Gateway.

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
