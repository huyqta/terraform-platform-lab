# TPL-20 · Cloud Monitoring, dashboard và cảnh báo

**Thời lượng dự kiến** 3 giờ  
**Điều kiện trước khi bắt đầu** [TPL-19](TPL-19.md)

Viết uptime check, dashboard và cảnh báo có kiểm chứng. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_monitoring_uptime_check_config cho /healthz.
2. Viết dashboard gồm uptime, lỗi, CPU và một chỉ số latency có dữ liệu.
3. Viết alert policy cho lỗi hoặc uptime và notification channel đã xác nhận.
4. Gây lỗi 503 có giới hạn hoặc chạy lỗi uptime riêng, chờ và ghi timeline mở/đóng incident.

Root mẫu có ba resource cho uptime, metric và alert. Tự viết dashboard ở file `dashboard.tf` với `google_monitoring_dashboard` và `jsonencode`. Chọn từng metric trong Metrics Explorer để xác nhận đúng tên và units trước khi đưa vào biểu đồ. Truyền `notification_channel_ids` nếu có kênh đã xác nhận, hoặc kiểm tra incident trực tiếp ở Monitoring khi chưa dùng email. Ghi `curl -sS -w '\n%{http_code}\n' "http://$GATEWAY_IP/demo-error"` và đối chiếu thông báo với timeline.

## Kiểm chứng

- Ghi request_id, mốc UTC, incident ID và ảnh biểu đồ trước/sau

**Bàn giao** Root observability, dashboard và incident timeline.

**Đạt khi** Có chuỗi tín hiệu Cloud Logging đến Monitoring, sự cố mở rồi hồi phục; ghi bằng chứng channel nếu đã nhận.

## Xử lý khi gặp lỗi

Alert không mở → kiểm tra filter, aligner, window và số mẫu yêu cầu.

## Tự đánh giá

Tại sao 503 ở /demo-error không làm uptime check /healthz thất bại?

[Tài liệu tham khảo](https://docs.cloud.google.com/monitoring/alerts)
