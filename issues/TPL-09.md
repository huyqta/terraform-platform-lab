# TPL-09 · Cloud Router và Cloud NAT

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-08](TPL-08.md)

Viết egress cho node không có địa chỉ công cộng. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_compute_router và google_compute_router_nat cùng region với subnet.

   Mở [starter/03-network/main.tf](../starter/03-network/main.tf) cạnh root mạng TPL-08. Thêm `google_compute_router.lab`, điền `region = var.region` và `network = module.network.network_id`. Sau đó thêm `google_compute_router_nat.lab` cùng region và nối `router = google_compute_router.lab.name`. NAT (Network Address Translation) đổi địa chỉ nguồn khi node hoặc Pod đi ra Internet. Cloud Router giữ cấu hình của Cloud NAT, còn load balancer nhận kết nối đi vào ở bài khác.

2. Chọn subnet và ranges phù hợp cho NAT, bật log lỗi khi cần.

   Trong NAT, chọn `nat_ip_allocate_option = "AUTO_ONLY"` để GCP cấp địa chỉ, `source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"`, rồi thêm một block `subnetwork` có tên lấy từ `module.network.subnet_self_link` và `source_ip_ranges_to_nat = ["ALL_IP_RANGES"]`. Phạm vi này bao gồm primary và secondary ranges của subnet đã chọn. Bật `log_config` với `enable = true` và `filter = "ERRORS_ONLY"` cho bài đầu. Ghi tên router, NAT và subnet theo đúng cấu hình.

3. Ghi plan rồi kiểm tra config Cloud NAT.

   Trong root mạng, chạy `terraform plan -out=nat.tfplan`. Nếu TPL-08 đang tồn tại, plan chỉ nên thêm router và NAT. Nếu đã dọn bài trước, plan cũng sẽ tạo lại VPC/subnet. Kiểm tra đúng region rồi apply file plan. Sau đó dùng `gcloud compute routers nats describe "$NAT" --router="$ROUTER" --region="$REGION" --project="$PROJECT_ID"`. Tìm đúng tên subnet, chế độ cấp IP và cấu hình log.

4. Hoàn tất đối chứng egress ở issue 12 sau khi cluster chạy.

   Bây giờ chỉ xác nhận cấu hình NAT đã tồn tại. Khi TPL-12 có Pod, sẽ gọi dịch vụ Internet bên ngoài Google từ Pod và so IP trả về với `gcloud compute routers get-nat-ip-info`. Ghi việc này là bước kiểm chứng đang chờ. Một lệnh curl thành công trên laptop chỉ chứng minh mạng của laptop, nên không dùng làm bằng chứng NAT của Pod.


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
