# Phạm vi và tiêu chí

Mục tiêu là tự dựng một nền tảng lab bằng Terraform rồi giải thích các thay đổi trước khi apply. Ứng dụng HTTP mẫu có /healthz và /demo-error. Dữ liệu nghiệp vụ dùng PostgreSQL với truy vấn thử từ GKE. Luồng phân tích dùng sự kiện JSON tổng hợp qua Pub/Sub, Dataflow và BigQuery. Các phần này có thể demo ở những phiên khác nhau, không yêu cầu một ứng dụng kinh doanh đầy đủ.

| Khả năng | Bằng chứng |
|---|---|
| Dựng và bàn giao hạ tầng | Checkout mới, định dạng hợp lệ, plan có thể đọc lại và mỗi root có quyền sở hữu rõ |
| Điều phối truy cập Kubernetes | /healthz trả 200, đối chiếu Service, Ingress và Gateway |
| Đọc tín hiệu vận hành | Tìm 503 theo request_id, xem số lỗi, chứng minh incident và ghi timeline hồi phục |
| Lưu trữ và dữ liệu | Truy vấn Cloud SQL, marker sống qua Pod replacement, hai node đọc chung Filestore và query event_id trong BigQuery |
| Ngừng chi phí lab | Load balancer, NAT, cluster, node, database, disk, Filestore và job được đối soát sau dọn |

Region mặc định là us-central1 với GKE Standard zonal. Đổi region theo quota, dịch vụ khả dụng và hạn mức thực tế. Khi một dịch vụ bị chặn, ghi rõ bằng chứng plan hoặc lỗi quota, rồi hoàn thành các phiên độc lập trước.
