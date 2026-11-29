# Terraform Platform Lab

Giáo trình tiếng Việt, học theo hướng dẫn, dành cho người đã quen dòng lệnh và Git nhưng muốn tự viết Terraform từ đầu trên Google Cloud. Gói này gồm lộ trình mới, 25 issue, bài viết mã theo từng bước, năm thư mục Terraform mẫu và một ứng dụng kiểm tra sức khỏe. Học khoảng 8–10 tuần, 6–8 giờ/tuần. 58 giờ là bậc độ lớn cho bài thực hành, chưa gồm thời gian đợi tài nguyên hoặc xử lý quota.

## Kết quả thực hành

- Viết và đọc Terraform plan, quản lý state, tạo module, import, refactor và phát hiện drift.
- Tạo mạng, hạ tầng GKE và ứng dụng kiểm tra sức khỏe. So sánh Service LoadBalancer, Ingress và Gateway theo từng phiên.
- Dùng log có cấu trúc để truy một request lỗi, tạo dashboard và quan sát incident mở rồi hồi phục.
- Dựng các phiên riêng cho Cloud SQL, Persistent Disk, Filestore, Pub/Sub, Dataflow và BigQuery. Chứng minh tài nguyên được dọn khi kết thúc.

## Bắt đầu

1. Làm [TPL-01](issues/TPL-01.md), sau đó [TPL-02](issues/TPL-02.md).
2. Làm [TPL-03](issues/TPL-03.md) để viết HCL từ đầu và tự dự đoán plan trước mỗi lần chạy.
3. Dùng [TPL-04](issues/TPL-04.md) để tạo Cloud Storage trong project trial.
4. Xem [lộ trình](pla/roadmap.json), [kiến trúc](docs/architecture.md) và [runbook](docs/runbook.md) trước khi vào GKE.

| Mẫu | Issue | Phạm vi |
|---|---|---|
| `starter/01-local` | TPL-03 | Tài nguyên local, biến, for_each và kiểm thử |
| `starter/02-bucket` | TPL-04 | Bucket riêng tư và chính sách truy cập |
| `starter/03-network` | TPL-08, TPL-09 | Module VPC, subnet, Cloud Router và Cloud NAT |
| `starter/04-observability` | TPL-19, TPL-20 | Log-based metric, uptime check và cảnh báo lỗi |
| `starter/05-gke` | TPL-11 | Cluster Standard zonal, private nodes và Node Pool riêng |
| `starter/health-app` | TPL-10, TPL-12 | Fixture HTTP đơn giản để tạo tín hiệu |

Nhánh học viên dự kiến là `main`, chứa đề bài và các mẫu minh họa có phạm vi hẹp. Giải pháp hoàn chỉnh dự kiến ở repo tham chiếu riêng sau khi mỗi bài có bằng chứng kiểm thử. Xem [kết quả kiểm tra](evidence/verification.md) để biết phạm vi đã chạy. Trạng thái xuất bản GitHub được ghi trong `pla/publication-state.json`.
