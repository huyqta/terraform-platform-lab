# TPL-13 · Service LoadBalancer và Cloud Load Balancing

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-12](TPL-12.md)

Quan sát load balancer được controller sinh ra từ Service. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo Service type LoadBalancer ngắn hạn và xem forwarding rule, địa chỉ và backend.

   Trong root workload của TPL-12 hoặc root riêng, thêm `kubernetes_service_v1` tên `health-lb` cùng namespace. Đặt `spec.type = "LoadBalancer"`, dùng selector `app = "health"`, port 80 và target port 8080. Giữ Service ClusterIP riêng. Ghi ảnh hoặc danh sách forwarding rule trước apply bằng `gcloud compute forwarding-rules list --project="$PROJECT_ID"`. Service yêu cầu controller tạo load balancer; anh quản lý Service bằng Terraform và quan sát tài nguyên controller tạo.

2. Thử HTTP từ địa chỉ được cấp.

   Chạy `kubectl -n lab get service health-lb -w` và ngắt khi `EXTERNAL-IP` có giá trị. Từ laptop, chạy `curl -i --max-time 10 "http://<external-ip>/healthz"`. Kỳ vọng HTTP 200 và JSON `message: ok`. So IP với forwarding rule mới và ghi tên các backend Google Cloud liên quan. Nếu IP vẫn pending, xem `kubectl -n lab describe service health-lb` thay vì tạo thêm load balancer.

3. Xóa Service và chờ tài nguyên load balancer của phiên lab biến mất.

   Nếu Service nằm trong root workload, bỏ block **health-lb** khỏi cấu hình rồi lập plan thông thường. Nếu ở root riêng chỉ có Service này, dùng destroy plan của root đó. Chỉ apply khi plan không đụng Deployment hay ClusterIP. Chạy lại `gcloud compute forwarding-rules list --project="$PROJECT_ID"` sau khi controller xử lý và xác nhận tài nguyên đã ghi ở bước đầu biến mất.

4. Lưu lại Service ClusterIP của workload.

   Chạy `kubectl -n lab get service health`. Service `health` vẫn phải có type `ClusterIP` và vẫn port-forward như TPL-12. Ghi hai hàng so sánh: địa chỉ nào dùng trong cluster, địa chỉ nào từng truy cập từ ngoài. Dùng kết quả này làm mốc trước khi thêm Ingress.

## Kiểm chứng

- kubectl -n lab get service
- gcloud compute forwarding-rules list --project="$PROJECT_ID"

**Bàn giao** Kết quả HTTP và danh sách tài nguyên trước/sau.

**Đạt khi** Endpoint công khai trả 200 và tài nguyên do Service tạo được dọn.

## Xử lý khi gặp lỗi

EXTERNAL-IP pending → kiểm tra events, quota và chính sách project.

## Tự đánh giá

Đâu là phần Kubernetes controller quản lý và đâu là phần Terraform sở hữu?

[Tài liệu tham khảo](https://docs.cloud.google.com/kubernetes-engine/docs/concepts/service-load-balancer)
