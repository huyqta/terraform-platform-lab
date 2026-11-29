# TPL-24 · Quality gates và GitHub Actions

**Thời lượng dự kiến** 2.5 giờ  
**Điều kiện trước khi bắt đầu** [TPL-23](TPL-23.md), [TPL-20](TPL-20.md), [TPL-22](TPL-22.md)

Viết workflow kiểm tra Terraform và bảo vệ apply. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo workflow chạy fmt, init -backend=false, validate và test mock theo từng root.
2. Ghim Terraform và provider lockfile đã kiểm tra.
3. Phân quyền workflow chỉ đọc ở pull request và thiết kế Workload Identity Federation cho plan tin cậy nếu triển khai.
4. Lưu nội dung plan đã loại thông tin nhạy cảm, apply chỉ từ môi trường được phê duyệt.

## Kiểm chứng

- Chạy các lệnh CI tại local, sau đó xác nhận workflow summary khi có repo

**Bàn giao** Workflow và ma trận quyền CI.

**Đạt khi** Thay đổi format sai làm job fail, sửa format làm job pass và pull request ngoài không được cấp cloud credentials.

## Xử lý khi gặp lỗi

Kiểm tra terraform test có mock provider trước khi cho workflow chạy không credential.

## Tự đánh giá

Vì sao file plan cần bảo vệ tương tự state?

[Tài liệu tham khảo](https://docs.cloud.google.com/iam/docs/workload-identity-federation-with-deployment-pipelines)
