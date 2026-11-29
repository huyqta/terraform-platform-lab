# Quyết định 002 · State và danh tính

**Trạng thái** Đề xuất cho môi trường học.

**Quyết định** Mỗi root có prefix state riêng trong bucket bootstrap có object versioning. State không chứa mật khẩu PostgreSQL do người học nhập. Dùng IAM database authentication và quyền riêng cho node, workload và CI. Mẫu Cloud SQL sử dụng proxy với hướng kết nối private.

**Hệ quả** Người học cần apply đúng thứ tự và giữ được đường đến control plane trước khi dọn Kubernetes. Không lưu credential, plan file hoặc state trong Git. Có thể khôi phục state từ phiên bản trước sau khi đối chiếu tài nguyên thật và khóa quyền ghi trong quá trình khôi phục.
