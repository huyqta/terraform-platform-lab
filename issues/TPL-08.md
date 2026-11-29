# TPL-08 · Module VPC và subnet cho GKE

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-06](TPL-06.md)

Viết module network có input/output rõ ràng. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Dựng custom VPC bằng google_compute_network và google_compute_subnetwork.
2. Thêm secondary range có tên cho Pod và Service, bật Private Google Access.
3. Viết validation hoặc check cho cấu hình và truyền output qua root.
4. Đối chiếu dải địa chỉ trong Google Cloud.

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
