# Kiến trúc Terraform Platform Lab

```mermaid
flowchart TD
  Client["Máy kiểm tra HTTP"] --> Gateway["Gateway hoặc Ingress"]
  Gateway --> Service["Kubernetes Service"]
  Service --> Pods["Deployment trên GKE"]
  Pods --> SQL["Cloud SQL private IP"]
  Pods --> Logs["Cloud Logging"]
  Logs --> Monitoring["Cloud Monitoring"]
  Events["Sự kiện giả"] --> PubSub["Pub/Sub"]
  PubSub --> Dataflow["Dataflow"]
  Dataflow --> BigQuery["BigQuery"]
```

- VPC dùng subnet riêng, secondary ranges cho Pod và Service, Cloud NAT cho Internet egress. Chọn đường truy cập control plane trước khi bật cấu hình hạn chế. Private Google Access phục vụ đường tới dịch vụ Google. Ingress và Gateway chạy ở hai phiên với Service riêng.
- Cloud Storage lưu Terraform state ở root bootstrap và giữ dữ liệu thử ở bucket riêng. Artifact Registry giữ image fixture theo digest.
- Tách root theo vòng đời dự kiến `bootstrap`, `foundation`, `cluster`, `workloads`, `database`, `volumes`, `observability`, `analytics`. Không lập plan Kubernetes trước khi có cluster và schema cần thiết. Dùng output nhỏ gọn hoặc data sources. Quyền đọc remote state cho phép đọc cả state snapshot, cần giới hạn người và tiến trình được đọc.
- Root infrastructure có quyền khác với node và workload. Dùng WIF for GKE cho workload truy cập tài nguyên Google, dùng WIF từ CI khi thực hành xác thực.
- KMS được kiểm chứng ở bucket riêng. Persistent Disk và Filestore là hai lab lưu trữ. BigQuery nhận sự kiện tổng hợp từ Pub/Sub qua Dataflow, chủ động publish bằng lệnh để tập trung vào hạ tầng.
