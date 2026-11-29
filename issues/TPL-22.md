# TPL-22 · Dataflow streaming Pub/Sub đến BigQuery

**Thời lượng dự kiến** 3 giờ  
**Điều kiện trước khi bắt đầu** [TPL-21](TPL-21.md)

Quản lý tài nguyên phụ thuộc và vòng đời job có giới hạn. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Chọn bản classic template PubSub_Subscription_to_BigQuery cố định theo region và kiểm tra tham số.

   Mở [tài liệu template classic](https://docs.cloud.google.com/dataflow/docs/guides/templates/provided/pubsub-subscription-to-bigquery). Chọn một bản template có thật cho region và ghi đường dẫn `gs://dataflow-templates/<phiên-bản>/PubSub_Subscription_to_BigQuery` theo cấu trúc tài liệu đang công bố. Đọc tham số đầu vào subscription và output table. So JSON mẫu TPL-21 với schema table. Đừng trộn tên tham số của Flex template vào classic template.

2. Viết worker service account quyền tối thiểu, staging bucket, network và giới hạn worker theo schema provider.

   Bật Dataflow API, tạo worker service account riêng và staging bucket cùng region. Cấp quyền Dataflow Worker ở project theo tài liệu, quyền đọc subscription, quyền ghi dataset và quyền truy cập staging bucket theo phạm vi cần thiết. Danh tính chạy Terraform cần quyền chọn worker service account. Xác định network/subnet trước khi tạo job, đặc biệt nếu worker không có IP public. Ghi giới hạn worker và chỉ chọn mức phù hợp quota, thời gian và mục tiêu lab.

3. Viết google_dataflow_job, chỉ chạy khi lab có cửa sổ thực hành.

   Trong một root có thể dọn riêng, viết `google_dataflow_job` với `name`, `region`, `template_gcs_path`, `temp_gcs_location`, `service_account_email` và map `parameters` theo template. Dùng `inputSubscription` dạng `projects/PROJECT/subscriptions/SUBSCRIPTION` và `outputTableSpec` dạng `PROJECT:DATASET.TABLE` như tài liệu của template này. Nếu cấu hình `outputDeadletterTable` để giữ hàng bị từ chối, dùng một bảng hoặc định danh đích riêng theo tài liệu và dọn nó sau lab. Kiểm tra schema của Google provider cho giới hạn worker và `on_delete`. Đọc plan rồi apply khi có thời gian chờ job chạy và dừng. Vào **Dataflow → Jobs** để theo dõi trạng thái.

4. Publish event mới, query đúng event_id rồi drain hoặc cancel theo mục tiêu.

   Chờ job `RUNNING`, rồi publish một event mới với ID khác theo TPL-21. Lọc BigQuery theo ID và ngày, ghi hàng trả về. Nếu rỗng, kiểm tra log worker, backlog subscription và lỗi ghi BigQuery trước khi tạo thêm event. Chọn **Drain** để xử lý phần đã nhận trước khi dừng, hoặc **Cancel** nếu dữ liệu tổng hợp có thể bỏ. Ghi lý do và thao tác đã dùng.

5. Xác nhận job terminal trước khi dọn dữ liệu và network.

   Chạy `gcloud dataflow jobs list --region="$REGION" --project="$PROJECT_ID"` và kiểm tra đúng job đã ở trạng thái kết thúc, ví dụ Drained hoặc Cancelled. Chờ điều này trước khi dọn subscription, dataset, bucket và network. Nếu Terraform vẫn giữ địa chỉ job trong state, xem plan và hành vi `on_delete` của provider trước khi apply teardown. Giữ kết quả event và ID job đã che, rồi theo dõi chi phí cập nhật trong Billing.


Khi chọn template, đọc tài liệu bản template và schema của provider để điền `template_gcs_path`, `temp_gcs_location`, `parameters`, service account và giới hạn số worker. Kiểm tra cách `on_delete` áp dụng cho tài nguyên. Dùng input subscription đã tạo. Trong thử nghiệm ngắn, gửi event mới sau khi job RUNNING, kiểm tra event_id rồi dừng job trước khi dọn root phụ thuộc.

## Kiểm chứng

- gcloud dataflow jobs list --region="$REGION" --project="$PROJECT_ID"
- Lọc BigQuery theo event_id và partition

**Bàn giao** Job Terraform, kết quả BigQuery và bằng chứng job dừng.

**Đạt khi** Đọc được event_id đúng từ BigQuery và Dataflow hết trạng thái RUNNING.

## Xử lý khi gặp lỗi

Job không tiến triển → kiểm tra worker IAM, network, template và subscription backlog.

## Tự đánh giá

Khi nào drain tốt hơn cancel và khi nào nên dùng subscription BigQuery trực tiếp?

[Tài liệu tham khảo](https://docs.cloud.google.com/dataflow/docs/guides/templates/provided/pubsub-subscription-to-bigquery)
