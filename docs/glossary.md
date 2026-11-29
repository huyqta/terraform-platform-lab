# Nền tảng và thuật ngữ

| Thuật ngữ | Ý nghĩa và ví dụ |
|---|---|
| GCP (Google Cloud Platform) | Nền tảng đám mây Google. Project lab gom tài nguyên và gắn tài khoản thanh toán. |
| IaC (Infrastructure as Code) | Hạ tầng dưới dạng mã. Một Git diff cho biết cấu hình bucket dự kiến thay đổi. |
| HCL (HashiCorp Configuration Language) | Ngôn ngữ cấu hình dùng trong Terraform. Một block resource mô tả bucket. |
| Provider, resource, data source | Provider giao tiếp với dịch vụ. Resource quản lý đối tượng. Data source đọc dữ liệu đã có. Ví dụ đọc cấu hình project trong khi Terraform sở hữu bucket mới. |
| Root module và child module | Root là thư mục chạy Terraform. Child module nhận input và trả output. Một root dùng module network để lấy ID subnet. |
| Plan, apply, destroy | Lập thay đổi, thực thi thay đổi và gỡ tài nguyên Terraform đang quản lý. So sánh plan trước khi đổi khóa của for_each. |
| State, backend, locking | State nối địa chỉ Terraform với đối tượng thật. Backend lưu state. Locking ngăn hai phiên ghi đồng thời. Ví dụ mỗi root có một prefix trên bucket backend. |
| Resource address, drift, import, moved | Địa chỉ là tên Terraform gắn với đối tượng. Drift là khác biệt tên hoặc thuộc tính do thay ngoài Terraform. Import nhận quản lý đối tượng sẵn có. Moved đổi địa chỉ mà giữ cùng đối tượng. |
| DAG (Directed Acyclic Graph) | Đồ thị có hướng không chu trình. Ví dụ subnet cần network trước khi tạo, cluster cần subnet. |
| ADC (Application Default Credentials) | Cơ chế Google tìm thông tin xác thực cho ứng dụng và provider. Có thể chạy gcloud CLI bằng một identity, nhưng Terraform dùng ADC khác. |
| IAM (Identity and Access Management) | Quản lý danh tính và truy cập. Ví dụ node account đọc image, workload account được truy cập Cloud SQL. |
| API (Application Programming Interface) | Giao diện tương tác giữa các phần mềm. Google provider gọi Compute API để tạo subnet. Gateway API mô tả điều phối truy cập Kubernetes. |
| KMS (Key Management Service) | Dịch vụ quản lý khóa. Ví dụ một khóa cấp quyền mã hóa cho service agent Cloud Storage. |
| CMEK (Customer-Managed Encryption Key) | Khóa mã hóa do khách hàng quản lý. Metadata của object mới cho biết object dùng khóa nào. |
| VPC (Virtual Private Cloud) | Mạng riêng ảo. Ví dụ Pod, Service và node có các dải địa chỉ riêng. |
| CIDR (Classless Inter-Domain Routing) | Cách biểu diễn dải địa chỉ. Ví dụ 10.22.0.0/24 là dải chính của subnet mẫu. |
| IP (Internet Protocol), NAT (Network Address Translation) | IP cung cấp địa chỉ và định tuyến. NAT dịch địa chỉ nguồn để node riêng đi ra Internet qua địa chỉ công cộng. |
| GKE (Google Kubernetes Engine) | Kubernetes được Google quản lý. Cluster gồm control plane và node pools. Mỗi node pool có nhóm cấu hình node chung. |
| Pod, Deployment, Service | Pod chạy container. Deployment duy trì replica và rollout. Service tạo điểm truy cập ổn định tới các Pod được chọn. |
| Ingress, Gateway, HTTPRoute | Ingress và Gateway điều phối lưu lượng vào theo hướng ứng dụng. HTTPRoute mô tả tuyến HTTP của Gateway. |
| HTTP (Hypertext Transfer Protocol) | Giao thức truyền yêu cầu và phản hồi web. /healthz trả 200 khi fixture sẵn sàng. |
| CRD (CustomResourceDefinition) | Định nghĩa kiểu đối tượng mở rộng của Kubernetes. Provider cần schema HTTPRoute trước khi lập plan cho manifest. |
| NEG (Network Endpoint Group) | Nhóm endpoint mạng cung cấp backend cho một số loại load balancer của Google. Ví dụ GKE thêm địa chỉ Pod và port vào NEG. |
| PD (Persistent Disk), CSI (Container Storage Interface) | PD là ổ đĩa block bền vững. CSI là giao diện Kubernetes dùng để gọi driver lưu trữ. |
| PV (PersistentVolume), PVC (PersistentVolumeClaim) | PV là volume và PVC là yêu cầu sử dụng volume. Pod mount PVC để đọc lại marker sau khi khởi động lại. |
| RWO (ReadWriteOnce), RWX (ReadWriteMany) | RWO cho phép mount đọc/ghi từ một node. RWX hỗ trợ nhiều node cùng mount đọc/ghi, ví dụ hai Pod dùng Filestore. |
| SQL (Structured Query Language) | Ngôn ngữ truy vấn. PostgreSQL phục vụ dữ liệu ứng dụng. BigQuery phục vụ truy vấn phân tích. |
| JSON (JavaScript Object Notation) | Định dạng dữ liệu cấu trúc. Dùng truyền event Pub/Sub và ghi log có status, route, request_id. |
| Pub/Sub (Publish/Subscribe) | Nhà phát gửi message lên topic. Subscription giữ trạng thái nhận cho một nhóm tiêu thụ. |
| Logging, metric, alert, incident | Log ghi một sự kiện. Metric là chuỗi số theo thời gian. Alert dùng điều kiện để mở incident, ví dụ đếm lỗi 503 theo phút. |
| SLI (Service Level Indicator), SLO (Service Level Objective) | Chỉ số dịch vụ và mục tiêu cho chỉ số đó. Ví dụ tỷ lệ /healthz thành công so với mục tiêu 99% trong 30 ngày. |
| CLI (Command-Line Interface) | Giao diện dòng lệnh. Ví dụ gcloud, terraform và kubectl. |
| CI (Continuous Integration), CD (Continuous Delivery) | Tích hợp liên tục và chuẩn bị thay đổi để phát hành. Ví dụ pull request chạy test tự động, bước apply cần phê duyệt môi trường. |
| WIF (Workload Identity Federation) | Liên kết danh tính workload. Ví dụ GitHub Actions dùng danh tính ngắn hạn để truy cập Google Cloud. WIF for GKE giao danh tính cho Pod theo cơ chế của GKE. |
| UTC (Coordinated Universal Time) | Giờ phối hợp quốc tế. Ghi timestamp UTC để so sánh log và incident, giờ hiển thị có thể đổi sang Việt Nam. |

## Tự kiểm tra trước khi dựng cloud

- Đổi thứ tự của tập tên Pod mẫu có đổi địa chỉ không? Không, vì khóa for_each giữ nguyên.
- Đổi khóa worker thành async-worker sẽ ra sao? Khi chưa khai báo moved, Terraform dự kiến xóa địa chỉ cũ và tạo địa chỉ mới.
- Vì sao apply có thể thất bại sau khi plan thành công? Quyền thực thi, quota, thay đổi bên ngoài và chính sách có thể chỉ được kiểm tra khi API xử lý thao tác.
