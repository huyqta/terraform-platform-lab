# TPL-23 · Import, moved blocks và phát hiện drift

**Thời lượng dự kiến** 2.5 giờ  
**Điều kiện trước khi bắt đầu** [TPL-05](TPL-05.md), [TPL-08](TPL-08.md)

Refactor Terraform mà không tạo lại tài nguyên. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo một bucket giả dùng riêng để thực hành import.
2. Viết import block và resource tương ứng, lập plan trước apply.
3. Chuyển địa chỉ vào module với moved block.
4. Tạo drift bằng thay đổi label có kiểm soát, so sánh plan thường và plan -refresh-only.
5. Đưa cấu hình và tài nguyên về trạng thái nhất quán.

## Kiểm chứng

- terraform show -no-color tfplan
- terraform plan -refresh-only

**Bàn giao** Bản ghi ba plan import, moved và drift.

**Đạt khi** Refactor không có create/destroy và giải thích được thao tác xử lý drift.

## Xử lý khi gặp lỗi

Replacement xuất hiện → dừng và kiểm tra immutable fields, địa chỉ cũ và ID thật.

## Tự đánh giá

Khi nào chấp nhận drift thay vì luôn áp cấu hình cũ lên tài nguyên?

[Tài liệu tham khảo](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring)
