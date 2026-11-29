# TPL-01 · Nền tảng và thuật ngữ

**Thời lượng dự kiến** 1 giờ  
**Điều kiện trước khi bắt đầu** Bắt đầu tại đây.

Giải thích khai báo, trạng thái và đồ thị Terraform. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Đọc docs/glossary.md.

   Mở [docs/glossary.md](../docs/glossary.md). Đọc trước sáu mục: cấu hình `.tf`, provider, resource, plan, apply và state. Ghi một ví dụ bên cạnh mỗi mục. Chẳng hạn, tệp `.tf` nói *tôi muốn một bucket riêng tư*, plan liệt kê việc Terraform định làm, apply thực hiện việc đó, còn state ghi Terraform đang quản lý bucket nào. Bài này chỉ dùng giấy hoặc Markdown, chưa cần tài khoản cloud hay lệnh Terraform.

2. Vẽ biến → resource → output cho hai thành phần API và worker.

   Vẽ ba cột **Đầu vào → Đối tượng Terraform → Kết quả**. Ở cột đầu ghi môi trường `lab` và danh sách `api`, `worker`. Cột giữa vẽ hai ô, mỗi ô nhận một tên cùng môi trường. Cột cuối ghi `lab-api`, `lab-worker`. Trong các bài sau, đối tượng ở giữa gọi là *resource* và giá trị xuất ra từ root module gọi là *output*.

3. Dự đoán plan khi thêm một thành phần, đổi thứ tự và đổi khóa.

   Giả sử anh đã tạo hai thành phần một lần. Trong vở, lập ba hàng rồi điền dự đoán *thêm / sửa / xóa* trước khi xem đáp án bên dưới. Ở mỗi hàng, bắt đầu lại từ cặp `api`, `worker`: **A** thêm `scheduler`, **B** đảo thứ tự hai tên, **C** đổi khóa `worker` thành `async-worker`. Giả sử Terraform dùng `for_each` trên tập tên, mỗi tên là khóa của một đối tượng.

4. Giải thích lý do việc đổi khóa có thể tạo địa chỉ state mới.

   So với đáp án dưới đây. Đọc địa chỉ `terraform_data.component["worker"]` từ trái qua phải: kiểu resource, tên khối, rồi khóa của một đối tượng. Ghi hai câu giải thích vì sao *đổi vị trí trong danh sách* khác với *đổi khóa*. Sau đó giải thích *drift* bằng ví dụ đổi nhãn một bucket thủ công trong Console sau lần apply.

   | Tình huống | Kỳ vọng |
   |---|---|
   | A. Thêm scheduler | Thêm 1 đối tượng |
   | B. Đảo thứ tự | Không có thay đổi |
   | C. Đổi khóa worker | Dự kiến thêm 1 và xóa 1 nếu chưa khai báo `moved` |

## Kiểm chứng

- Đối chiếu bảng đáp án trong issue sau khi tự trả lời

**Bàn giao** Sơ đồ và ba dự đoán plan.

**Đạt khi** Giải thích đúng resource address, plan, apply, state và drift bằng ví dụ trên.

## Xử lý khi gặp lỗi

Nhầm file .tf với state → mô tả lần lượt mong muốn và liên kết đến đối tượng thật.

## Tự đánh giá

Ai quyết định thứ tự tạo khi tên bucket xuất hiện trong tham chiếu?

[Tài liệu tham khảo](https://developer.hashicorp.com/terraform/language)
