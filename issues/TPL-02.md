# TPL-02 · Chuẩn bị môi trường và chạy smoke test

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-01](TPL-01.md)

Cài công cụ và xác nhận đúng project thử nghiệm. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Đọc docs/environment.md và lưu phiên bản công cụ.

   Mở [docs/environment.md](../docs/environment.md) và chọn một shell Bash, chẳng hạn Terminal trên macOS/Linux hoặc WSL trên Windows. Nếu chưa có mã nguồn, clone repo bằng tài khoản GitHub đã được cấp quyền, rồi `cd terraform-platform-lab`. Chạy `pwd` và `ls` để xác nhận đang ở thư mục có `README.md` và `starter/`. Sau khi cài theo tài liệu, chạy `terraform version`, `gcloud version` và `kubectl version --client`. Ghi lại phiên bản và hệ điều hành. Bài local chỉ cần Terraform, còn Docker, Lens và plugin xác thực GKE có thể cài trước bài sử dụng.

2. Đặt PROJECT_ID, REGION và ZONE, kiểm tra ngày hết hạn credit và quota.

   Trong Google Cloud Console, chọn một project riêng để học. Vào **IAM & Admin → Settings** lấy *Project ID*, sau đó vào **Billing** xem credit và ngày hết hạn. Dùng vùng mẫu `us-central1` và zone `us-central1-a` nếu quota phù hợp. Thay chuỗi mẫu ngay trong dòng đầu và chạy cùng một cửa sổ shell. Quota là giới hạn số lượng tài nguyên project được phép dùng. Kiểm tra quota Compute Engine và GKE trước bài TPL-11, dù hôm nay chỉ làm local.

   ```bash
   export PROJECT_ID='thay-bang-project-id-lab'
   export REGION='us-central1'
   export ZONE='us-central1-a'
   ```

3. Chạy init, validate và test trong starter/01-local.

   Từ gốc repo, chạy các lệnh dưới đây theo thứ tự. Dấu `$` trong `$PROJECT_ID` lấy giá trị anh đã gán bằng `export`. Nếu mở một cửa sổ shell mới, gán lại biến trước khi dùng. `init` chuẩn bị thư mục Terraform; `validate` kiểm tra cấu hình; `test` chạy hai bài kiểm tra của mẫu. Trong bài này, chúng chỉ làm việc với đối tượng local. Anh cần thấy `2 passed, 0 failed`. Nếu gặp `terraform: command not found`, kiểm tra cài đặt và mở lại shell trước khi tiếp tục.

   ```bash
   cd starter/01-local
   terraform init -input=false
   terraform validate
   terraform test
   ```

4. Xác nhận danh tính gcloud và ADC riêng trước khi chạy lab cloud.

   Quay về gốc repo trước khi mở bài khác. Chạy `gcloud auth login`, `gcloud auth list` rồi `gcloud projects describe "$PROJECT_ID" --format='value(projectId)'`. So đầu ra với ID trong Console. Với provider Google, chạy `gcloud auth application-default login` và `gcloud auth application-default set-quota-project "$PROJECT_ID"`. Đây là ADC (Application Default Credentials), thông tin xác thực mà thư viện Google và Terraform có thể dùng. Nếu dùng nhiều tài khoản, chọn đúng tài khoản lab trong cả hai lần đăng nhập. Ghi kết quả xác thực với danh tính đã che, không in token.

## Kiểm chứng

- terraform test -no-color
- gcloud projects describe "$PROJECT_ID" --format='value(projectId)'

**Bàn giao** Bản ghi phiên bản và phạm vi project đã che thông tin.

**Đạt khi** Smoke test local xanh và xác định được project trial trước khi apply cloud.

## Xử lý khi gặp lỗi

403 → phân biệt lỗi xác thực, vai trò IAM, trạng thái API và quota đã hết.

## Tự đánh giá

Tại sao gcloud auth login và application-default login phục vụ hai đường xác thực khác nhau?

[Tài liệu tham khảo](https://docs.cloud.google.com/docs/authentication/provide-credentials-adc)
