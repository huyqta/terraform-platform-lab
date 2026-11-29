# TPL-18 · Filestore và volume chia sẻ

**Thời lượng dự kiến** 2.5 giờ  
**Điều kiện trước khi bắt đầu** [TPL-17](TPL-17.md)

Viết volume ReadWriteMany cho hai workload. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Xác nhận quota, mức dung lượng tối thiểu và giá tier ở region.
2. Cấu hình Filestore CSI rồi tạo Filestore với google_filestore_instance.
3. Gắn static PersistentVolume và PVC ReadWriteMany, match VPC và share metadata.
4. Cho Pod A ghi rồi Pod B trên node khác đọc, thêm node tạm nếu cần.
5. Dọn Pod, PVC/PV, instance và node bổ sung.

## Kiểm chứng

- kubectl -n lab get pods -o wide
- gcloud filestore instances list --project="$PROJECT_ID"

**Bàn giao** Root Filestore và log hai Pod trên hai node.

**Đạt khi** Hai Pod trên hai node dùng chung marker và instance được dọn.

## Xử lý khi gặp lỗi

Mount timeout → kiểm tra network, firewall, export options, IP và tên share.

## Tự đánh giá

Khi nào Cloud Storage phù hợp hơn Filestore?

[Tài liệu tham khảo](https://docs.cloud.google.com/filestore/docs/csi-driver)
