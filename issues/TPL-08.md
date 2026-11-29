# TPL-08 · Module VPC và subnet cho GKE

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-06](TPL-06.md)

Viết module network có input/output rõ ràng. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Dựng custom VPC bằng google_compute_network và google_compute_subnetwork.

   Dùng [mẫu network](../starter/03-network/modules/network/main.tf) làm bản đối chiếu. Tạo thư mục `modules/network` trong root của anh. Ở module con, viết `google_compute_network` với `auto_create_subnetworks = false`, rồi thêm `google_compute_subnetwork` tham chiếu ID network. VPC (Virtual Private Cloud) là mạng riêng ảo, subnet là một dải địa chỉ của mạng trong một region. Dùng primary range `10.22.0.0/24` cho node lab. Ở root, viết `module "network"` với `source = "./modules/network"` và truyền tên, region; chạy lại `init` sau khi thêm module.

2. Thêm secondary range có tên cho Pod và Service, bật Private Google Access.

   Trong subnet, thêm hai block `secondary_ip_range`: `pods` dùng `10.24.0.0/16`, `services` dùng `10.25.0.0/20`. CIDR là cách viết dải địa chỉ, trong đó phần `/n` quyết định kích cỡ. Đối chiếu ba dải trên giấy và xác nhận không trùng các mạng có sẵn sẽ nối với VPC này. Bật `private_ip_google_access = true` để node riêng có đường đến dịch vụ Google phù hợp. Kết nối Internet bên ngoài được kiểm tra ở TPL-09 và TPL-12.

3. Viết validation hoặc check cho cấu hình và truyền output qua root.

   Tạo biến `subnet_cidr` kiểu `string` trong module nếu muốn thay dải chính từ root. Viết `validation` với `condition = can(cidrnetmask(var.subnet_cidr))` và một thông báo dễ hiểu, rồi thay literal của `ip_cidr_range` bằng biến đó. Thử giá trị sai trên bản sao hoặc plan trước apply. Thêm output cho ID network, ID subnet và hai tên range. Ở root, đọc chúng bằng `module.network.<tên_output>` để GKE dùng ở TPL-11. Giữ `subnet_self_link` trong mẫu nếu sẽ thêm NAT.

4. Đối chiếu dải địa chỉ trong Google Cloud.

   Bật Compute Engine API trong project lab nếu chưa bật. Chạy fmt, validate và plan sau khi đã init. Với phiên chỉ VPC, plan phải cho thấy một mạng và một subnet, chưa có router/NAT. Sau apply, chạy `gcloud compute networks subnets describe "$SUBNET" --region="$REGION" --project="$PROJECT_ID"`. Đối chiếu primary range, hai secondary range và Private Google Access với mã. Ghi các output vào nhật ký để dùng lại hoặc dọn theo [runbook](../docs/runbook.md) nếu giữa hai buổi học có thời gian chờ.


Đọc `starter/03-network/modules/network/main.tf`. Bắt đầu chỉ với VPC, thêm subnet primary range, sau đó thêm từng secondary range và xem plan sau mỗi lần. Root mẫu có cả NAT. Nếu muốn làm riêng bài mạng, hoãn viết các block router/NAT đến TPL-09. Bật Compute Engine API trước khi thử root này.

## Kiểm chứng

- gcloud compute networks subnets describe "$SUBNET" --region="$REGION"

**Bàn giao** Module network và bản đồ CIDR.

**Đạt khi** Subnet có đúng hai secondary ranges, root truyền tên range qua output.

## Xử lý khi gặp lỗi

Range bị chồng → kiểm tra primary range, secondary ranges và dải Private Services Access.

## Tự đánh giá

Đâu là ranh giới phù hợp của module network?

[Tài liệu tham khảo](https://docs.cloud.google.com/kubernetes-engine/docs/concepts/alias-ips)
