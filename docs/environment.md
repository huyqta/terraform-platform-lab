# Chuẩn bị môi trường

Dùng Bash trên macOS hoặc Linux. Trên Windows, dùng Windows Subsystem for Linux và lưu repo trong thư mục home của Linux. Lens chạy ở máy desktop và phải đọc kubeconfig dùng được từ môi trường của nó. Với Windows, có thể dùng Lens cùng Google Cloud CLI và plugin được cài trên Windows, rồi lấy credentials ở chính môi trường đó.

## Công cụ

- Terraform 1.12.2 là phiên bản đã chạy cho lab local. Dùng [hướng dẫn cài chính thức](https://developer.hashicorp.com/terraform/install) cho hệ điều hành của anh.
- Cài [Google Cloud CLI](https://docs.cloud.google.com/sdk/docs/install-sdk), [Docker](https://docs.docker.com/get-docker/) và [Lens](https://docs.k8slens.dev/getting-started/install-lens/). Dùng Python 3.12 cho fixture; cần Docker khi build và push.
- Thực hiện `gcloud components install kubectl gke-gcloud-auth-plugin` nếu bản cài hỗ trợ trình quản lý component. Với bản cài qua gói hệ điều hành, cài các gói tương ứng theo [tài liệu truy cập GKE](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/cluster-access-for-kubectl).
- Ghi `terraform version`, `gcloud version`, `kubectl version --client`, `gke-gcloud-auth-plugin --version` và `docker version`. Google provider 7.46.2 đã được khóa cho các mẫu. Dùng lockfile, tránh tự nâng phiên bản giữa lab.

## Smoke test không cần tài khoản

```bash
cd starter/01-local
terraform init -input=false
terraform validate
terraform test
```

Kỳ vọng hai test pass. Quay về thư mục gốc của gói trước khi làm bài tiếp theo.

## Xác thực với project lab

```bash
export PROJECT_ID='thay-bang-project-lab-cua-anh'
export REGION='us-central1'
export ZONE='us-central1-a'
gcloud auth login
gcloud config set project "$PROJECT_ID"
gcloud projects describe "$PROJECT_ID" --format='value(projectId)'
gcloud auth application-default login
gcloud auth application-default set-quota-project "$PROJECT_ID"
gcloud billing projects describe "$PROJECT_ID"
```

Kiểm tra trạng thái trial, credit còn lại và ngày hết hạn trong Billing. Quyền gắn quota project yêu cầu quyền sử dụng dịch vụ trên project. Nếu thiếu quyền, xử lý trong project lab trước khi tiếp tục. Bật API theo từng lab và ghi lại phần bootstrap bằng `google_project_service` khi phù hợp. Với TPL-04, dùng `gcloud services enable storage.googleapis.com --project="$PROJECT_ID"`. Chỉ cấp các quyền cần thiết cho danh tính đang thực hành, tách project này khỏi môi trường công việc. Tránh in access token hoặc tải state và plan lên GitHub.

Lưu các phiên bản, khu vực, loại billing và kết quả smoke test vào nhật ký. Để làm lại lab local, dùng `terraform destroy` trong đúng thư mục bài trước khi xóa state.
