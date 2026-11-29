# TPL-13 · Service LoadBalancer và Cloud Load Balancing

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-12](TPL-12.md)

Quan sát load balancer được controller sinh ra từ Service. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo Service type LoadBalancer ngắn hạn và xem forwarding rule, địa chỉ và backend.
2. Thử HTTP từ địa chỉ được cấp.
3. Xóa Service và chờ tài nguyên load balancer của phiên lab biến mất.
4. Lưu lại Service ClusterIP của workload.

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
