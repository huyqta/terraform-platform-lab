# TPL-15 · GKE Gateway API và HTTPRoute

**Thời lượng dự kiến** 2.5 giờ  
**Điều kiện trước khi bắt đầu** [TPL-14](TPL-14.md)

Dựng tuyến HTTP bằng Gateway API qua Terraform. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Bật Gateway API trên cluster và chờ GatewayClass trước khi plan kubernetes_manifest.

   Kiểm tra cluster có bật Gateway API, ví dụ qua `gateway_api_config` trong mẫu TPL-11. Sau apply cluster, dùng `kubectl get gatewayclass` và `kubectl api-resources --api-group=gateway.networking.k8s.io`. Chờ thấy GatewayClass `gke-l7-global-external-managed` và kiểu `HTTPRoute` trước khi lập plan root Kubernetes. `kubernetes_manifest` cần đọc schema từ cluster ngay lúc plan, vì vậy root cài cluster và root dùng manifest cần chạy theo thứ tự. GatewayClass chọn controller và loại load balancer.

2. Tạo Service riêng và Gateway dùng gke-l7-global-external-managed.

   Viết một Service `health-gateway` kiểu ClusterIP riêng, cổng 80 → 8080, chọn Pod health. Trong block `kubernetes_manifest`, gán `manifest` là object HCL tương đương manifest YAML sau. Nếu chuyển từ YAML để học, dùng `yamldecode(file(...))` hoặc viết các khóa HCL trực tiếp. Gateway sở hữu listener và địa chỉ, còn Service mô tả backend.

   ```yaml
   apiVersion: gateway.networking.k8s.io/v1
   kind: Gateway
   metadata:
     name: health
     namespace: lab
   spec:
     gatewayClassName: gke-l7-global-external-managed
     listeners:
       - name: http
         protocol: HTTP
         port: 80
   ```

3. Viết HTTPRoute và kiểm tra trạng thái Accepted, ResolvedRefs, Programmed ở đối tượng tương ứng.

   Viết `HTTPRoute` cùng namespace, API version `gateway.networking.k8s.io/v1`. `spec.parentRefs` chứa tên Gateway `health`, còn `spec.rules` có match path kiểu `PathPrefix` giá trị `/` và backendRefs tên `health-gateway`, port 80. `/` cho lab cả hai đường dẫn `/healthz` và `/demo-error`. Apply và xem `kubectl -n lab describe gateway health` cùng `kubectl -n lab describe httproute health`. Chờ **Programmed=True** ở Gateway, **Accepted=True** và **ResolvedRefs=True** ở route. Lấy IP đã cấp rồi thử `curl -i "http://$GATEWAY_IP/healthz"`.

4. Gắn HealthCheckPolicy /healthz nếu cần và ghi lựa chọn Gateway so với Ingress.

   Nếu route đã Accepted nhưng backend vẫn unhealthy, kiểm tra Service và port-forward trước. Nếu cần health check riêng, thêm `HealthCheckPolicy` của GKE cùng namespace, trỏ `targetRef` tới Service `health-gateway` và cấu hình HTTP `requestPath: /healthz`; đọc schema và ví dụ trong tài liệu bài trước khi apply. Ghi bảng so sánh hai cách triển khai theo ba cột: thành phần nhận IP, nơi khai báo route và nơi cấu hình health check. Giữ Gateway nếu làm bài Monitoring ngay, hoặc dọn HTTPRoute, Gateway và Service theo runbook.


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
