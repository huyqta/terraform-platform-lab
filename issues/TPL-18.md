# TPL-18 · Filestore và volume chia sẻ

**Thời lượng dự kiến** 2.5 giờ  
**Điều kiện trước khi bắt đầu** [TPL-17](TPL-17.md)

Viết volume ReadWriteMany cho hai workload. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Xác nhận quota, mức dung lượng tối thiểu và giá tier ở region.

   Trong project lab, kiểm tra Filestore API, quota của region/zone và bảng giá tier trước khi tạo. Ghi ba thông tin: tier hợp lệ, dung lượng tối thiểu và thời gian dự định giữ instance. Filestore tính theo dung lượng cấp phát, vì vậy chỉ tạo ít dữ liệu test vẫn có chi phí của cả instance. Kiểm tra thêm quota node thứ hai nếu muốn chứng minh nhiều node dùng chung tệp.

2. Cấu hình Filestore CSI rồi tạo Filestore với google_filestore_instance.

   Bật Filestore CSI driver của GKE, kiểm tra bằng `kubectl get csidriver filestore.csi.storage.gke.io`. Trong root Filestore, viết `google_filestore_instance` với tên lab, location phù hợp tier, cấu hình `file_shares` gồm tên share và dung lượng hợp lệ, và `networks` dùng VPC của cluster. Đọc plan và xác nhận đúng tier/region trước khi apply. Xem địa chỉ nội bộ của instance bằng Console hoặc `gcloud filestore instances list --project="$PROJECT_ID"`. Ghi chính xác endpoint và tên share để mount.

3. Gắn static PersistentVolume và PVC ReadWriteMany, match VPC và share metadata.

   Theo mẫu chính thức về instance có sẵn ở cuối bài, viết một PersistentVolume tĩnh với `csi.driver = "filestore.csi.storage.gke.io"`, `volumeHandle` đúng định dạng mode instance và các thuộc tính IP/share của instance. Đặt `accessModes: [ReadWriteMany]`, dung lượng tương ứng và `persistentVolumeReclaimPolicy: Retain`. PVC cùng namespace workload dùng `storageClassName: ""`, `volumeName` là tên PV và cùng access mode. Kubernetes bind được thì `kubectl -n lab get pvc` báo Bound. Với volume tĩnh, instance Filestore vẫn có vòng đời do Terraform Google provider quản lý.

4. Cho Pod A ghi rồi Pod B trên node khác đọc, thêm node tạm nếu cần.

   Tạo hai Pod với cùng claim mount ở `/shared`, đặt tên `filestore-a` và `filestore-b`. Dùng hai node riêng (có thể chọn bằng `nodeSelector` theo nhãn hostname) và xác nhận bằng `kubectl -n lab get pods -o wide`. Dùng shell trong Pod A ghi tệp `/shared/marker.txt`, rồi dùng shell trong Pod B đọc. Nếu cả hai Pod nằm trên một node, kết quả chỉ chứng minh chia sẻ giữa Pod. Thêm node tạm hoặc ghi rõ giới hạn của phép thử.

5. Dọn Pod, PVC/PV, instance và node bổ sung.

   Xóa hai Pod trước, rồi PVC và PV. Xác nhận đã tháo mount, lập destroy plan riêng cho Filestore và đọc đúng tên instance trước khi apply. Nếu đã tăng node count cho bài, đưa về một node bằng Terraform. Chạy `gcloud filestore instances list --project="$PROJECT_ID"` và `kubectl get nodes` để kiểm tra. Tài nguyên Retain của Kubernetes cần được đối chiếu riêng với instance Google Cloud.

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
