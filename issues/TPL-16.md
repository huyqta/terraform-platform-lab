# TPL-16 · Cloud SQL PostgreSQL private IP

**Thời lượng dự kiến** 3 giờ  
**Điều kiện trước khi bắt đầu** [TPL-12](TPL-12.md)

Viết kết nối private từ GKE đến dữ liệu nghiệp vụ. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_compute_global_address cho Private Services Access và google_service_networking_connection.

   Bật Service Networking API và Cloud SQL Admin API. Trong root database, tạo `google_compute_global_address` với `purpose = "VPC_PEERING"`, `address_type = "INTERNAL"`, một prefix length phù hợp và `network` là VPC TPL-08. Dải cấp phát không được chồng lấn với subnet hoặc secondary ranges. Tạo `google_service_networking_connection` dùng `service = "servicenetworking.googleapis.com"` và `reserved_peering_ranges` chứa tên dải vừa cấp phát. Private Services Access nối VPC của bài với mạng dịch vụ được Google quản lý.

2. Viết google_sql_database_instance có ipv4_enabled=false và phụ thuộc kết nối private.

   Viết `google_sql_database_instance` một zone, PostgreSQL, chọn tier sau khi xem quota/giá và đặt `settings.ip_configuration` với `ipv4_enabled = false`, `private_network` là VPC của lab. Đặt `depends_on` tới kết nối Service Networking để Google không tạo instance quá sớm. Thêm database flag `cloudsql.iam_authentication=on`, ghi lựa chọn deletion protection và cách xử lý khi dọn. Trong plan, kiểm tra machine tier, region, private IP và phạm vi trước khi apply.

3. Tạo database và IAM service-account user, cấp Cloud SQL Client và Instance User đúng phạm vi.

   Tạo `google_sql_database` tên `appdb` và một Google service account cho Pod. Tạo `google_sql_user` loại `CLOUD_IAM_SERVICE_ACCOUNT`, dùng tên PostgreSQL theo email đã bỏ hậu tố `.gserviceaccount.com`. Cấp cho service account vai trò `roles/cloudsql.client` để kết nối và `roles/cloudsql.instanceUser` để đăng nhập IAM, giới hạn phạm vi nếu khả thi. Liên kết Kubernetes service account với Google service account theo bài Workload Identity for GKE: annotation email Google service account ở Kubernetes và quyền `roles/iam.workloadIdentityUser` tương ứng. Quyền IAM đăng nhập khác với các lệnh `GRANT` trong PostgreSQL.

4. Chạy Pod thử hoặc sidecar Cloud SQL Auth Proxy --private-ip --auto-iam-authn bằng workload identity.

   Dùng Pod lab với PostgreSQL client và Cloud SQL Auth Proxy v2 làm sidecar. Đặt `service_account_name` của Pod trỏ Kubernetes service account vừa liên kết. Lấy connection name dạng `project:region:instance` bằng `gcloud sql instances describe` rồi truyền vào proxy cùng `--private-ip --auto-iam-authn` và cổng local 5432. Pod client sẽ gọi `127.0.0.1:5432`. Kiểm tra log proxy trước khi thử SQL. Timeout thường liên quan đường mạng, còn lỗi IAM có thể xuất hiện dù route private hoạt động.

5. Dùng psql tạo bảng giả và chạy truy vấn.

   Từ container client chạy `psql -h 127.0.0.1 -U "$DB_IAM_USER" -d appdb -c 'SELECT current_user, 1'` với `DB_IAM_USER` là tên PostgreSQL đã tạo. Nếu cần tạo bảng giả, dùng tài khoản quản trị database cấp `CREATE` trên schema lab cho user IAM trước, sau đó chạy `CREATE TABLE lab_marker(id integer PRIMARY KEY)`, `INSERT INTO lab_marker VALUES (1)` và `SELECT * FROM lab_marker` trong schema đó. Ghi kết quả, xác nhận instance chỉ có private IP, rồi dọn Pod và instance lab theo [runbook](../docs/runbook.md).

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
