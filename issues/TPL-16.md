# TPL-16 · Cloud SQL PostgreSQL private IP

**Thời lượng dự kiến** 3 giờ  
**Điều kiện trước khi bắt đầu** [TPL-12](TPL-12.md)

Viết kết nối private từ GKE đến dữ liệu nghiệp vụ. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_compute_global_address cho Private Services Access và google_service_networking_connection.
2. Viết google_sql_database_instance có ipv4_enabled=false và phụ thuộc kết nối private.
3. Tạo database và IAM service-account user, cấp Cloud SQL Client và Instance User đúng phạm vi.
4. Chạy Pod thử hoặc sidecar Cloud SQL Auth Proxy --private-ip --auto-iam-authn bằng workload identity.
5. Dùng psql tạo bảng giả và chạy truy vấn.

## Kiểm chứng

- gcloud sql instances describe "$SQL_INSTANCE"
- psql -c 'SELECT current_user, 1'

**Bàn giao** Root database, một truy vấn thành công và xác nhận không public IP.

**Đạt khi** Pod truy vấn thành công qua proxy và database không có public IP.

## Xử lý khi gặp lỗi

Proxy timeout → kiểm tra route; login failed → kiểm tra user IAM PostgreSQL và quyền trong database.

## Tự đánh giá

Proxy tự tạo đường mạng private hay cần đường kết nối có sẵn?

[Tài liệu tham khảo](https://docs.cloud.google.com/sql/docs/postgres/connect-kubernetes-engine)
