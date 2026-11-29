# Kết quả kiểm tra

Ngày 29/11/2026. Linux amd64, Terraform 1.12.2. Mã Google provider được khóa vào phiên bản 7.46.2. Kiểm tra chạy với bản sao sạch từ các tệp bàn giao, trước khi có repo GitHub hoặc commit SHA.

| Phạm vi | Kết quả | Bằng chứng |
|---|---|---|
| Roadmap và schema | Đã chạy | Validator strict và JSON Schema, 25 issue, 8 mốc |
| TPL-03 | Đã chạy local | init, validate, terraform test 2/2 pass, plan và apply 2 resource, thêm scheduler đề xuất 1 resource với mã 2, đảo thứ tự mã 0, destroy xong state trống |
| Health fixture | Đã chạy local | HTTP 200 cho /healthz, 503 cho /demo-error, request_id trùng phản hồi và log JSON |
| Định dạng các mẫu HCL | Đã chạy | terraform fmt -check -recursive starter trả mã 0 |
| Google provider | Khởi tạo được, kiểm tra schema bị chặn | terraform init tải và xác thực provider. terraform validate và test mock cần tiến trình plugin. Môi trường từ chối mở Unix socket mà plugin sử dụng. |
| Các phiên Google Cloud và CI | Chưa chạy | Chưa có project, credential của người học hoặc repo được chỉ định để chạy các phiên thật. Không có claim nào về kết nối, quota, thời gian, chi phí hoặc cleanup trên GCP thật. |

Các issue cloud ở trạng thái draft/unverified. Mẫu Terraform cho các root cloud là điểm khởi đầu để học và cần chạy validate, plan, apply, functional checks và cleanup bằng đúng tài khoản lab trước khi đánh dấu verified. Việc chương trình cung cấp mẫu cho một issue không xác nhận dịch vụ đã được tạo.
