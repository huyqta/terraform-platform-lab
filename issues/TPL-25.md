# TPL-25 · Diễn tập dựng, quan sát và dọn hệ thống

**Thời lượng dự kiến** 4 giờ  
**Điều kiện trước khi bắt đầu** [TPL-07](TPL-07.md), [TPL-16](TPL-16.md), [TPL-18](TPL-18.md), [TPL-20](TPL-20.md), [TPL-22](TPL-22.md), [TPL-24](TPL-24.md)

Dựng lại các root từ bản checkout mới và chứng minh tín hiệu hoạt động. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Chạy từng root theo docs/runbook.md và lưu plan.

   Trong checkout mới, chuẩn bị biến project/region/zone, danh tính và hồ sơ chi phí. Đọc [runbook](../docs/runbook.md) rồi lập bảng root, trạng thái, phụ thuộc và thời gian dọn. Dựng theo thứ tự bootstrap → network → cluster → workloads → Gateway → observability; database/volumes cần cluster, analytics có thể chạy theo phiên riêng. Với mỗi root, chạy fmt, init, validate và plan trước apply. Ghi giờ bắt đầu, plan thay đổi gì và quyết định tiếp hay dừng. Nếu có issue chỉ mới làm trên giấy hoặc mock, đánh dấu rõ trước khi áp dụng.

2. Demo route 200, log 503 và incident.

   Gửi `/healthz` qua Gateway, ghi mã 200 và thời gian. Gửi `/demo-error`, lấy request ID từ phản hồi 503 và tìm bản ghi trùng trong Cloud Logging. Chuyển sang Monitoring tìm điểm tăng của metric và trạng thái incident. Dừng tạo lỗi, xác nhận endpoint khỏe và theo dõi incident đóng hoặc ghi lý do chưa đóng trong cửa sổ lab. Bằng chứng nên gồm một timeline, một request ID và các giá trị quan sát được.

3. Tái hiện truy vấn Cloud SQL và luồng Pub/Sub → Dataflow → BigQuery, Filestore chạy theo phiên nếu không đủ quota.

   Dùng client trong Pod để chạy truy vấn kiểm tra Cloud SQL private IP. Ở phiên analytics, publish event có ID mới, chờ Dataflow xử lý rồi dùng BigQuery đọc lại đúng ID. Với Filestore, chạy phiên riêng nếu cần và dùng hai node đọc cùng một marker. Lưu kết quả theo từng phiên, ghi lỗi quota hoặc giới hạn cụ thể nếu một phép thử chưa chạy thành công.

4. Xuất bằng chứng rồi dọn theo thứ tự controller trước, hạ tầng sau.

   Xuất bằng chứng đã che thông tin trước khi dọn. Dừng Dataflow rồi chờ terminal. Khi cluster còn chạy, dọn Gateway/Ingress/Service LoadBalancer để controller có thể xóa tài nguyên đám mây, sau đó dọn Pod/PVC, disk giữ lại, Filestore, Cloud SQL và các thành phần network theo [runbook](../docs/runbook.md). Với mỗi root, đọc destroy plan trước khi dùng đúng file plan để apply. Dọn backend sau cùng nếu đã hoàn tất mọi root dùng nó.

5. Kiểm tra tài nguyên còn lại và chi phí sau độ trễ Billing.

   Kiểm tra lại danh sách forwarding rules, địa chỉ dành riêng, disk, Filestore, Cloud SQL, GKE, NAT và job Dataflow theo project. So với danh sách trước buổi để phát hiện tài nguyên controller tạo hoặc tài nguyên Retain còn sót. Ghi rõ mục nào còn giữ và lý do. Billing có độ trễ nên đặt một thời điểm tự kiểm tra sau, ghi số đã dùng và mức dự phòng. Báo cáo cuối gồm bảng kết quả, bằng chứng và mục chưa kiểm chứng.

## Kiểm chứng

- Đối chiếu terminal job, forwarding rule, bucket, PVC/disk, SQL, Filestore, NAT và GKE theo docs/runbook.md

**Bàn giao** Báo cáo demo, bằng chứng và bảng đối soát dọn tài nguyên.

**Đạt khi** Chạy lại được kịch bản demo trong phạm vi khai báo, không còn tài nguyên tính giờ của phiên lab trừ ngoại lệ báo rõ.

## Xử lý khi gặp lỗi

Terraform báo state sạch nhưng GCP còn tài nguyên → đối chiếu tài nguyên controller và lifecycle Retain.

## Tự đánh giá

Nếu quota chỉ đủ một hệ thống con, anh sẽ chọn thứ tự demo nào và ghi rõ giới hạn ra sao?

[Tài liệu tham khảo](https://developer.hashicorp.com/terraform/cli/commands/plan)
