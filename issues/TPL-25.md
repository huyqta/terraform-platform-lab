# TPL-25 · Diễn tập dựng, quan sát và dọn hệ thống

**Thời lượng dự kiến** 4 giờ  
**Điều kiện trước khi bắt đầu** [TPL-07](TPL-07.md), [TPL-16](TPL-16.md), [TPL-18](TPL-18.md), [TPL-20](TPL-20.md), [TPL-22](TPL-22.md), [TPL-24](TPL-24.md)

Dựng lại các root từ bản checkout mới và chứng minh tín hiệu hoạt động. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Chạy từng root theo docs/runbook.md và lưu plan.
2. Demo route 200, log 503 và incident.
3. Tái hiện truy vấn Cloud SQL và luồng Pub/Sub → Dataflow → BigQuery, Filestore chạy theo phiên nếu không đủ quota.
4. Xuất bằng chứng rồi dọn theo thứ tự controller trước, hạ tầng sau.
5. Kiểm tra tài nguyên còn lại và chi phí sau độ trễ Billing.

## Kiểm chứng

- Đối chiếu terminal job, forwarding rule, bucket, PVC/disk, SQL, Filestore, NAT và GKE theo docs/runbook.md

**Bàn giao** Báo cáo demo, bằng chứng và bảng đối soát dọn tài nguyên.

**Đạt khi** Chạy lại được kịch bản demo trong phạm vi khai báo, không còn tài nguyên tính giờ của phiên lab trừ ngoại lệ báo rõ.

## Xử lý khi gặp lỗi

Terraform báo state sạch nhưng GCP còn tài nguyên → đối chiếu tài nguyên controller và lifecycle Retain.

## Tự đánh giá

Nếu quota chỉ đủ một hệ thống con, anh sẽ chọn thứ tự demo nào và ghi rõ giới hạn ra sao?

[Tài liệu tham khảo](https://developer.hashicorp.com/terraform/cli/commands/plan)
