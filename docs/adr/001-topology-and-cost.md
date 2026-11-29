# Quyết định 001 · Kiến trúc và chi phí

**Trạng thái** Đề xuất cho môi trường học.

**Bối cảnh** Cần học cách viết node pool, quan sát hệ thống thật và dựng các dịch vụ tính phí khác nhau bằng một lượng credit hữu hạn.

**Quyết định** GKE Standard zonal với một node cho bài cơ bản, thêm node tạm khi bài Filestore cần. Chạy Cloud SQL, Filestore, Dataflow và các loại load balancer theo phiên riêng. Dùng Cloud Storage backend bootstrap độc lập. Dùng fixture HTTP để kiểm tra vận hành.

**Hệ quả** Cấu hình zonal có ít tài nguyên và cho phép tự viết node pool. Nó có giới hạn chịu lỗi theo zone. Dùng Autopilot để so sánh mô hình quản lý trong bài đọc thêm. Việc chọn public endpoint giới hạn dải nguồn hoặc đường private cho control plane phụ thuộc vị trí máy chạy Terraform và Lens.
