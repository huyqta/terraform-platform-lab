# TPL-20 · Cloud Monitoring, dashboard và cảnh báo

**Thời lượng dự kiến** 3 giờ  
**Điều kiện trước khi bắt đầu** [TPL-19](TPL-19.md)

Viết uptime check, dashboard và cảnh báo có kiểm chứng. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_monitoring_uptime_check_config cho /healthz.

   Giữ Gateway TPL-15 đang hoạt động và thử `curl -i "http://$GATEWAY_IP/healthz"` từ ngoài cluster. Trong root observability, thêm `google_monitoring_uptime_check_config` như mẫu, truyền IP hoặc hostname Gateway vào `public_host`, chọn HTTP cổng 80 và path `/healthz`. Sau apply, mở **Monitoring → Uptime checks** để xem kết quả lần kiểm tra đầu tiên. Port-forward local của bài 12 không truy cập được từ trình kiểm tra public của Google.

2. Viết dashboard gồm uptime, lỗi, CPU và một chỉ số latency có dữ liệu.

   Trong Metrics Explorer, tìm từng metric trước khi viết dashboard. Ghi metric type, resource type, đơn vị và phép tổng hợp cần dùng. Lấy uptime từ uptime check, lỗi từ log metric TPL-19, CPU từ dữ liệu Kubernetes container, và latency từ uptime check hoặc load balancer nếu metric đã có dữ liệu. Tạo `dashboard.tf` với `google_monitoring_dashboard` và `dashboard_json = jsonencode({...})`, bắt đầu từ một biểu đồ chạy được rồi thêm ba biểu đồ còn lại. Dùng bộ lọc phù hợp phiên lab và đặt tên biểu đồ theo tín hiệu. Đối chiếu dashboard với Metrics Explorer sau apply.

3. Viết alert policy cho lỗi hoặc uptime và notification channel đã xác nhận.

   Thêm `google_monitoring_alert_policy.synthetic_503` theo mẫu. Đọc filter và giải thích điều kiện vượt 0 trong mỗi khoảng tổng hợp. Kiểm tra kênh email đã xác nhận ở **Monitoring → Alerting → Edit notification channels** nếu muốn nhận thông báo. Gán ID kênh cho đầu vào `notification_channel_ids` để dùng kênh đó, hoặc theo dõi incident trực tiếp trên Console nếu chưa có kênh. Uptime check và lỗi 503 dùng hai tín hiệu khác nhau.

4. Gây lỗi 503 có giới hạn hoặc chạy lỗi uptime riêng, chờ và ghi timeline mở/đóng incident.

   Gọi `/demo-error` một vài lần, ghi request ID, thời điểm và tên alert policy. Chờ incident xuất hiện rồi ngừng tạo lỗi. Với metric lỗi thưa, incident có thể đóng theo `auto_close` của policy khi không còn mẫu; ghi riêng thời điểm hồi phục của HTTP và thời điểm incident đóng. Nếu muốn thử alert uptime, tác động riêng tới đường dẫn `/healthz`, sau đó khôi phục và kiểm tra lại HTTP 200. Ghi đủ bốn mốc: tạo lỗi, metric có mẫu, incident mở và incident đóng.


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
