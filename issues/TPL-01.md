# TPL-01 · Nền tảng và thuật ngữ

**Thời lượng dự kiến** 1 giờ  
**Điều kiện trước khi bắt đầu** Bắt đầu tại đây.

Giải thích khai báo, trạng thái và đồ thị Terraform. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Đọc docs/glossary.md.
2. Vẽ biến → resource → output cho hai thành phần API và worker.
3. Dự đoán plan khi thêm một thành phần, đổi thứ tự và đổi khóa.
4. Giải thích lý do việc đổi khóa có thể tạo địa chỉ state mới.

## Kiểm chứng

- Đối chiếu bảng đáp án trong issue sau khi tự trả lời

**Bàn giao** Sơ đồ và ba dự đoán plan.

**Đạt khi** Giải thích đúng resource address, plan, apply, state và drift bằng ví dụ trên.

## Xử lý khi gặp lỗi

Nhầm file .tf với state → mô tả lần lượt mong muốn và liên kết đến đối tượng thật.

## Tự đánh giá

Ai quyết định thứ tự tạo khi tên bucket xuất hiện trong tham chiếu?

[Tài liệu tham khảo](https://developer.hashicorp.com/terraform/language)
