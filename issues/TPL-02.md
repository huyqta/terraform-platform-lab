# TPL-02 · Chuẩn bị môi trường và chạy smoke test

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-01](TPL-01.md)

Cài công cụ và xác nhận đúng project thử nghiệm. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Đọc docs/environment.md và lưu phiên bản công cụ.
2. Đặt PROJECT_ID, REGION và ZONE, kiểm tra ngày hết hạn credit và quota.
3. Chạy init, validate và test trong starter/01-local.
4. Xác nhận danh tính gcloud và ADC riêng trước khi chạy lab cloud.

## Kiểm chứng

- terraform test -no-color
- gcloud projects describe "$PROJECT_ID" --format='value(projectId)'

**Bàn giao** Bản ghi phiên bản và phạm vi project đã che thông tin.

**Đạt khi** Smoke test local xanh và xác định được project trial trước khi apply cloud.

## Xử lý khi gặp lỗi

403 → phân biệt lỗi xác thực, vai trò IAM, trạng thái API và quota đã hết.

## Tự đánh giá

Tại sao gcloud auth login và application-default login phục vụ hai đường xác thực khác nhau?

[Tài liệu tham khảo](https://docs.cloud.google.com/docs/authentication/provide-credentials-adc)
