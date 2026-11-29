# TPL-23 · Import, moved blocks và phát hiện drift

**Thời lượng dự kiến** 2.5 giờ  
**Điều kiện trước khi bắt đầu** [TPL-05](TPL-05.md), [TPL-08](TPL-08.md)

Refactor Terraform mà không tạo lại tài nguyên. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo một bucket giả dùng riêng để thực hành import.

   Trong project lab, chọn tên bucket duy nhất và tạo bằng gcloud/Console để nó tồn tại **ngoài Terraform**. Dùng cùng thuộc tính riêng tư như TPL-04 và chạy `gcloud storage buckets describe "gs://$LAB_BUCKET"` để ghi tên/vùng. Tạo một root mới để thao tác riêng với bucket này, chỉ dùng dữ liệu giả. Tình huống mô phỏng là anh tiếp nhận tài nguyên đã tồn tại trước khi đội dùng Terraform.

2. Viết import block và resource tương ứng, lập plan trước apply.

   Viết resource `google_storage_bucket.lab` với thuộc tính khớp bucket thật, rồi thêm block `import` dưới đây và thay ID. Chạy `terraform init`, `terraform validate`, `terraform plan -out=import.tfplan`. Mục tiêu là thấy Terraform nhập đúng một đối tượng, không tạo thêm hay xóa bucket. Nếu có thay đổi ngoài dự kiến, sửa cấu hình cho khớp trước khi apply plan. Kiểm tra `terraform state list` sau đó.

   ```hcl
   import {
     to = google_storage_bucket.lab
     id = "ten-bucket-da-ton-tai"
   }
   ```

3. Chuyển địa chỉ vào module với moved block.

   Tạo module con, chuyển resource bucket vào đó và gọi `module "storage"` từ root bằng input tương đương. Xóa block import đã hoàn thành hoặc cập nhật đích của nó, rồi thêm block `moved` ở root với `from = google_storage_bucket.lab`, `to = module.storage.google_storage_bucket.lab`. Đọc plan. Kỳ vọng Terraform báo địa chỉ di chuyển và không tạo/xóa đối tượng. Sau apply, đối chiếu địa chỉ state mới với cùng tên bucket.

4. Tạo drift bằng thay đổi label có kiểm soát, so sánh plan thường và plan -refresh-only.

   Dùng Console hoặc `gcloud storage buckets update "gs://$LAB_BUCKET" --update-labels=lesson=drift` để đổi một nhãn. Đặt nhãn quản lý tương ứng trong Terraform trước phép thử để đối chiếu cụ thể. Chạy `terraform plan` và `terraform plan -refresh-only` riêng. Plan thường trả lời cần làm gì để cấu hình và hạ tầng khớp nhau. Refresh-only trình bày thay đổi ghi nhận state nếu áp dụng, không đổi bucket thật. Ghi phần diff của hai plan.

5. Đưa cấu hình và tài nguyên về trạng thái nhất quán.

   Chọn một cách: sửa code để giữ nhãn mới, hoặc giữ code và apply plan thường để trả nhãn về giá trị cũ. Sau đó chạy plan lại và xác nhận **No changes**. Viết một dòng nêu ai sở hữu thuộc tính label và vì sao anh chọn cách đó. Lập plan dọn riêng bucket giả khi kết thúc, sau khi kiểm tra không còn đối tượng cần giữ.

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
