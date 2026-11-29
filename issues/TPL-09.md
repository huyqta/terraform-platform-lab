# TPL-09 · Cloud Router và Cloud NAT

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-08](TPL-08.md)

Viết egress cho node không có địa chỉ công cộng. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_compute_router và google_compute_router_nat cùng region với subnet.
2. Chọn subnet và ranges phù hợp cho NAT, bật log lỗi khi cần.
3. Ghi plan rồi kiểm tra config Cloud NAT.
4. Hoàn tất đối chứng egress ở issue 12 sau khi cluster chạy.

Trong `starter/03-network/main.tf`, thêm router trước, sau đó tham chiếu router bằng expression khi viết NAT. Đặt `TF_VAR_project_id="$PROJECT_ID"` và `TF_VAR_region="$REGION"` trước khi plan. Ở TPL-12, so địa chỉ egress quan sát với ánh xạ của router bằng `gcloud compute routers get-nat-ip-info "$ROUTER" --region="$REGION"`.

## Kiểm chứng

- gcloud compute routers nats describe "$NAT" --router="$ROUTER" --region="$REGION"

**Bàn giao** Terraform Cloud NAT và kế hoạch kiểm chứng egress.

**Đạt khi** Router và NAT ở đúng network, region, subnet, có bài đối chứng sau khi tạo cluster.

## Xử lý khi gặp lỗi

Không egress → kiểm tra ranges, firewall, NAT và đường đi thực tế của Pod.

## Tự đánh giá

Cloud NAT ảnh hưởng inbound traffic đến Gateway thế nào?

[Tài liệu tham khảo](https://docs.cloud.google.com/nat/docs/overview)
