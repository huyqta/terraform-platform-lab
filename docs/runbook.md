# Runbook triển khai, quan sát và dọn tài nguyên

## Trước mỗi phiên

1. Đọc credit còn lại, hạn dùng, loại billing và quota. Ước tính theo region, số node, dung lượng và thời gian chạy. Mức làm việc đề xuất là 200 USD, giữ 100 USD dự phòng nếu còn đủ 300 USD. Đây là ngân sách học, không phải báo giá. Budget Alert gửi thông báo và dữ liệu thanh toán có độ trễ. Xem [Free Trial](https://docs.cloud.google.com/free/docs/free-cloud-features) và [Cloud Billing budgets](https://docs.cloud.google.com/billing/docs/how-to/budgets).
2. Kiểm tra project, root, tài nguyên có sẵn và định danh triển khai. Dùng dữ liệu giả. Đặt nhãn lab ở tài nguyên hỗ trợ nhãn.
3. Đọc plan có lưu file trước khi apply. Đưa các root về trạng thái đã-được-kiểm-chứng hoặc tái tạo từ phiên trước nếu từng dọn chúng. Các issue dùng chung project lab nhưng mỗi phiên có state hoặc prefix riêng, và root có phụ thuộc phải nhận đúng output của phiên đang chạy.
4. Xem giá [GKE](https://cloud.google.com/kubernetes-engine/pricing), [Cloud NAT](https://cloud.google.com/nat/pricing), [Load Balancing](https://cloud.google.com/vpc/network-pricing), [Cloud SQL](https://cloud.google.com/sql/pricing), [Filestore](https://cloud.google.com/filestore/pricing) và [Dataflow](https://cloud.google.com/dataflow/pricing). Ưu tiên xong bài cơ bản trước khi chạy dịch vụ tính theo giờ. Giữ cửa sổ thực hành vừa đủ chờ tạo, kiểm chứng và dọn.

## Trong phiên

Triển khai bootstrap → foundation → cluster → workloads → Gateway → observability. Database và volumes đi theo từng phiên cần cluster. Analytics tạo topic, subscription và table rồi mới khởi chạy Dataflow. Chụp ảnh hoặc ghi timestamp và giá trị quan sát được, che danh tính và thông tin nhạy cảm.

Với Monitoring, dùng /demo-error để tạo 503, lấy request_id từ phản hồi rồi tìm cùng bản ghi trong Cloud Logging. Đợi metric có mẫu mới và xem incident. Dùng /healthz để kiểm tra uptime. Với alert trên metric đếm lỗi, dừng lỗi và ghi thời gian đóng tự động nếu chuỗi trở thành không dữ liệu. Có thể mở một bài diễn tập riêng tác động tới /healthz để đo thời gian hồi phục.

## Kết thúc phiên

1. Dừng tạo sự kiện. Drain Dataflow nếu cần xử lý phần đang chờ, hoặc cancel nếu dữ liệu có thể bỏ. Kiểm tra job đã terminal trước khi dọn subscription, dataset và bucket staging.
2. Dọn alert/uptime của phiên. Xóa Gateway, Ingress hoặc Service LoadBalancer trong khi cluster còn hoạt động, chờ controller dọn tài nguyên Google Cloud rồi mới xóa cluster.
3. Xóa workload và claim, kiểm tra PersistentVolume và disk. Với Retain, xác minh tài nguyên còn lại rồi dọn đúng disk. Xóa Filestore đã tạo cho lab, kiểm tra SQL và các lớp deletion protection của lab trước khi dọn database.
4. Dọn node pool, cluster, router/NAT, địa chỉ dành riêng và mạng của phiên theo thứ tự phụ thuộc. Kiểm tra image, bucket và log retention nếu thực hành ngày cuối.
5. Dùng plan -destroy lưu file và đọc danh sách trước khi áp dụng. Chạy lệnh liệt kê theo project đối với forwarding rules, địa chỉ, disks, Cloud SQL, Filestore, GKE và Dataflow. Đối chiếu trạng thái Billing sau khi dữ liệu cập nhật.
6. Giữ backend cho đến khi xong tất cả root. Khi kết thúc toàn bộ khóa, lưu bằng chứng cần giữ rồi xử lý cả object versioning/soft delete nếu còn bản state. Khóa KMS có quy trình hủy phiên bản riêng. Kiểm tra trạng thái key versions và khả năng xóa theo phiên bản provider. Nếu Terraform chỉ dọn state hoặc lên lịch hủy key version, ghi ngoại lệ và dùng quy trình Cloud KMS khi cần xóa hẳn. Xem [Delete Cloud KMS resources](https://docs.cloud.google.com/kms/docs/delete-kms-resources).

Chỉ thực hiện dọn trên tài nguyên lab đã xác minh thuộc phiên của mình. Giữ danh sách ngoại lệ có chủ đích và chi phí dự kiến.
