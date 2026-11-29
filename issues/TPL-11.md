# TPL-11 · GKE Standard zonal và Node Pool

**Thời lượng dự kiến** 3 giờ  
**Điều kiện trước khi bắt đầu** [TPL-09](TPL-09.md)

Dựng cluster riêng node pool, hạn chế quyền và tài nguyên chạy. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_container_cluster kiểu VPC-native với private nodes, secondary ranges và Workload Identity Federation for GKE.

   Mở [starter/05-gke/main.tf](../starter/05-gke/main.tf). Trong root cluster, điền đầu vào `network` bằng output TPL-08/09, kiểm tra mọi ID thuộc project và region lab. Tự viết `google_container_cluster` theo thứ tự: `location` dạng zone, ID network/subnet, `ip_allocation_policy` với tên hai secondary ranges, `private_cluster_config` có private nodes, rồi `workload_identity_config` có workload pool của project. VPC-native nghĩa là Pod dùng secondary range của subnet. Workload Identity Federation for GKE cho phép workload nhận quyền Google Cloud mà không lưu tệp khóa service account.

2. Viết google_container_node_pool riêng với một node để bắt đầu, node service account riêng và scope cloud-platform.

   Tạo `google_service_account` cho node và grant `roles/container.defaultNodeServiceAccount` ở project lab. Thêm `google_container_node_pool` riêng tham chiếu tên cluster, đặt `node_count = 1` và `node_config.service_account` là email vừa tạo. Dùng scope `cloud-platform` như mẫu. Scope mở khả năng gọi dịch vụ, còn quyền thực hiện vẫn do IAM quyết định. Đọc vì sao cấu hình có cả `initial_node_count = 1` và `remove_default_node_pool = true`: GKE khởi tạo pool tạm, rồi Terraform quản lý pool riêng có vòng đời rõ ràng.

3. Chọn release channel, thiết kế endpoint có đường truy cập từ máy chạy Terraform và Lens.

   Dùng release channel `REGULAR` của mẫu. Channel quyết định nhịp nâng cấp của GKE. Xác định máy sẽ chạy Terraform, kubectl và Lens. Với endpoint ngoài của mẫu, điền IPv4 egress thực của máy chạy dưới dạng `x.x.x.x/32` vào `operator_cidr`. Máy local và Cloud Shell có thể có hai IP nguồn khác nhau. Nếu chọn endpoint private, trước hết vẽ đường kết nối được, ví dụ từ một máy nằm trong mạng lab. Private nodes và endpoint private là hai cài đặt riêng.

4. Kiểm tra quota và plan trước khi tạo.

   Bật Kubernetes Engine API. Trong **IAM & Admin → Quotas**, kiểm tra CPU, địa chỉ, disk và quota GKE theo khu vực. Đọc plan và đếm đúng một cluster và một node pool riêng, rồi apply trong cửa sổ có thời gian dọn. Chạy `gcloud container clusters get-credentials "$CLUSTER" --zone="$ZONE" --project="$PROJECT_ID"` và `kubectl get nodes -o wide`. Đợi `Ready` và kiểm tra cột external IP không có địa chỉ. Nếu Terraform chạy được nhưng kubectl timeout, kiểm tra endpoint và IP nguồn trước khi đổi cấu hình.


Các block tối thiểu để tự dựng là `ip_allocation_policy`, `private_cluster_config`, `workload_identity_config` và `release_channel`. Tách node pool mặc định bằng `remove_default_node_pool = true` cùng `initial_node_count = 1`, rồi dùng resource node pool riêng. Tạo trước node service account với quyền phù hợp và quyền đọc repo nếu dùng image riêng. Dùng `gcloud container clusters get-credentials "$CLUSTER" --zone="$ZONE" --project="$PROJECT_ID"` để lấy kubeconfig sau apply.

Mẫu `starter/05-gke` nhận output `network` từ bài 08–09. Điền `terraform.tfvars` từ file mẫu bằng output thực và IPv4 egress của máy với hậu tố /32. Bật `container.googleapis.com` trước khi plan. Tài khoản triển khai cần quyền dùng node service account. Nếu bài 10 đã tạo repo, thêm quyền đọc Artifact Registry cho địa chỉ `node_service_account` trước khi deploy. Cân nhắc để việc cấp quyền đọc repo sau TPL-11 nếu làm TPL-10 trước.

## Kiểm chứng

- kubectl get nodes -o wide
- gcloud container node-pools list --cluster="$CLUSTER" --zone="$ZONE"

**Bàn giao** Root GKE và sơ đồ đường truy cập control plane.

**Đạt khi** Nodes Ready, Node Pool đúng cấu hình và node không có external IP.

## Xử lý khi gặp lỗi

Cluster có node nhưng kubectl timeout → kiểm tra đường truy cập endpoint và danh sách mạng được cấp phép.

## Tự đánh giá

Vì sao private nodes và private control plane là hai quyết định riêng?

[Tài liệu tham khảo](https://docs.cloud.google.com/kubernetes-engine/docs/terraform)
