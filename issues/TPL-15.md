# TPL-15 · GKE Gateway API và HTTPRoute

**Thời lượng dự kiến** 2.5 giờ  
**Điều kiện trước khi bắt đầu** [TPL-14](TPL-14.md)

Dựng tuyến HTTP bằng Gateway API qua Terraform. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Bật Gateway API trên cluster và chờ GatewayClass trước khi plan kubernetes_manifest.
2. Tạo Service riêng và Gateway dùng gke-l7-global-external-managed.
3. Viết HTTPRoute và kiểm tra trạng thái Accepted, ResolvedRefs, Programmed ở đối tượng tương ứng.
4. Gắn HealthCheckPolicy /healthz nếu cần và ghi lựa chọn Gateway so với Ingress.

Chạy `kubectl api-resources --api-group=gateway.networking.k8s.io` và `kubectl get gatewayclass` trước khi lập plan. Gateway dùng listener HTTP port 80, HTTPRoute tham chiếu Gateway bằng `parentRefs` và Service cổng 80 bằng `backendRefs`. Chạy một Service riêng cho Gateway.

## Kiểm chứng

- kubectl -n lab describe gateway health
- kubectl -n lab describe httproute health

**Bàn giao** Gateway, HTTPRoute và kết quả kiểm tra route.

**Đạt khi** Gateway Programmed, route Accepted và /healthz trả 200 qua IP Gateway.

## Xử lý khi gặp lỗi

Terraform plan không tìm schema → kiểm tra control plane reachable và GatewayClass/CRD đã có trước plan.

## Tự đánh giá

Gateway và HTTPRoute nên do các vai trò nào quản lý?

[Tài liệu tham khảo](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/deploying-gateways)
