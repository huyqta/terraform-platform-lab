# TPL-11 · GKE Standard zonal và Node Pool

**Thời lượng dự kiến** 3 giờ  
**Điều kiện trước khi bắt đầu** [TPL-09](TPL-09.md)

Dựng cluster riêng node pool, hạn chế quyền và tài nguyên chạy. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_container_cluster kiểu VPC-native với private nodes, secondary ranges và Workload Identity Federation for GKE.
2. Viết google_container_node_pool riêng với một node để bắt đầu, node service account riêng và scope cloud-platform.
3. Chọn release channel, thiết kế endpoint có đường truy cập từ máy chạy Terraform và Lens.
4. Kiểm tra quota và plan trước khi tạo.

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
