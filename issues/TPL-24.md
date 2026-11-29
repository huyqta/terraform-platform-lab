# TPL-24 · Quality gates và GitHub Actions

**Thời lượng dự kiến** 2.5 giờ  
**Điều kiện trước khi bắt đầu** [TPL-23](TPL-23.md), [TPL-20](TPL-20.md), [TPL-22](TPL-22.md)

Viết workflow kiểm tra Terraform và bảo vệ apply. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo workflow chạy fmt, init -backend=false, validate và test mock theo từng root.

   Tạo `.github/workflows/terraform-check.yml` trên nhánh học của anh. Dùng trigger `pull_request`, một job Linux và matrix có từng Terraform root. Sau checkout và setup Terraform, đặt `working-directory` của mỗi lệnh theo phần tử matrix. Bắt đầu với `terraform fmt -check -recursive`, `terraform init -backend=false -input=false -lockfile=readonly` và `terraform validate`. Chỉ thêm `terraform test` cho `starter/01-local` và `starter/02-bucket` khi tests dùng resource tích hợp hoặc mock. Backend là nơi lưu state; cờ `-backend=false` giúp job kiểm tra không cần state cloud.

2. Ghim Terraform và provider lockfile đã kiểm tra.

   Chọn Terraform 1.12.2 như môi trường tham chiếu, ghim rõ trong thiết lập runner. Đưa `.terraform.lock.hcl` có sẵn của mỗi root Google lên Git, kiểm tra các checksum nếu đổi hệ điều hành/kiến trúc, và chạy init với `-lockfile=readonly` trong CI. Lockfile khóa phiên bản provider, không khóa bản Terraform CLI. Khi cần nâng provider, làm một thay đổi riêng và đọc diff lockfile trước khi merge.

3. Phân quyền workflow chỉ đọc ở pull request và thiết kế Workload Identity Federation cho plan tin cậy nếu triển khai.

   Đặt `permissions: { contents: read }` cho luồng kiểm tra pull request. Với nhánh từ fork, giữ job định dạng/validate/mock không có credential cloud. Nếu thực hành cloud plan ở job riêng, chọn luồng tin cậy và cấp `id-token: write` chỉ cho job đó, dùng Workload Identity Federation (WIF) giới hạn repo/ref và service account phù hợp. Vẽ hai luồng quyền trong nhật ký trước khi thiết lập kết nối thật.

4. Lưu nội dung plan đã loại thông tin nhạy cảm, apply chỉ từ môi trường được phê duyệt.

   Tạo một pull request thử với lỗi format có chủ đích, xem job fail ở bước fmt, rồi sửa và xem pass. Khi cần chia sẻ kết quả plan, viết tóm tắt số lượng thay đổi và loại tài nguyên đã che thông tin. Không tải raw plan hoặc state lên artifact công khai. Nếu tự dựng job apply, dùng GitHub Environment có phê duyệt, cố định commit/plan đã duyệt và quyền hợp lý. Bài này có thể hoàn thành phần kiểm tra mà chưa bật cloud apply.

## Kiểm chứng

- Chạy các lệnh CI tại local, sau đó xác nhận workflow summary khi có repo

**Bàn giao** Workflow và ma trận quyền CI.

**Đạt khi** Thay đổi format sai làm job fail, sửa format làm job pass và pull request ngoài không được cấp cloud credentials.

## Xử lý khi gặp lỗi

Kiểm tra terraform test có mock provider trước khi cho workflow chạy không credential.

## Tự đánh giá

Vì sao file plan cần bảo vệ tương tự state?

[Tài liệu tham khảo](https://docs.cloud.google.com/iam/docs/workload-identity-federation-with-deployment-pipelines)
