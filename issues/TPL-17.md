# TPL-17 · Persistent Disk và vòng đời PersistentVolume

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-12](TPL-12.md)

Viết PVC dùng CSI và kiểm tra tính bền vững qua Pod replacement. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Xác nhận Compute Engine PD CSI driver trên GKE.

   Trong root cluster, kiểm tra add-on Compute Engine Persistent Disk CSI trong mẫu TPL-11. CSI (Container Storage Interface) cho phép Kubernetes gọi driver lưu trữ. Kiểm tra bằng `kubectl get csidriver pd.csi.storage.gke.io` và `kubectl get storageclass`. Nếu thiếu driver, chỉnh cấu hình cluster và apply root đó trước khi lập plan cho volume. Ghi zone của node vì Persistent Disk zonal cần gắn vào node ở cùng zone.

2. Viết StorageClass với WaitForFirstConsumer và reclaim policy đã chọn.

   Trong root lưu trữ, viết `kubernetes_storage_class_v1` tên `tpl-pd`, đặt `storage_provisioner = "pd.csi.storage.gke.io"`, `parameters = { type = "pd-standard" }`, `volume_binding_mode = "WaitForFirstConsumer"` và `reclaim_policy = "Delete"` để dọn tự động ở bài này. StorageClass nói cách tạo disk. Chế độ chờ consumer giúp chọn vị trí sau khi Kubernetes biết Pod được xếp ở đâu.

3. Viết PVC ReadWriteOnce và Pod writer, ghi marker rồi tạo lại Pod cùng claim.

   Viết resource `kubernetes_persistent_volume_claim_v1` ở namespace `lab` với `storage_class_name = "tpl-pd"`, `access_modes = ["ReadWriteOnce"]` và yêu cầu `storage = "10Gi"`. Nếu Terraform chờ claim Bound trước khi tạo Pod, đặt `wait_until_bound = false` ở resource PVC. Tạo Pod hoặc Deployment với image lab đã kéo được, mount claim vào `/data`, rồi dùng `kubectl exec` ghi marker. Xóa và tạo lại **Pod** với cùng claim, giữ nguyên PVC. So tên Pod cũ/mới và nội dung marker. PVC (PersistentVolumeClaim) là yêu cầu lưu trữ. ReadWriteOnce cho phép đọc/ghi từ một node, có thể có nhiều Pod trên node đó.

4. Dọn binding và đối chiếu disk Compute Engine tương ứng.

   Trước khi dọn, chạy `kubectl -n lab get pvc -o wide`, xem PV tương ứng bằng `kubectl get pv <tên-PV> -o yaml` và ghi `spec.csi.volumeHandle` để nhận diện đúng disk. Xóa workload trước, sau đó claim qua Terraform. Dùng `gcloud compute disks list --project="$PROJECT_ID"` kiểm tra disk biến mất với policy Delete. Nếu dùng Retain để so sánh, disk còn lại là hành vi dự kiến; ghi lại và dọn đúng disk của bài sau khi đã kiểm tra dữ liệu.

## Kiểm chứng

- kubectl -n lab get pvc
- gcloud compute disks list --project="$PROJECT_ID"

**Bàn giao** Terraform PVC, marker và bằng chứng dọn disk.

**Đạt khi** Marker vẫn tồn tại sau Pod replacement và disk được xử lý đúng reclaim policy.

## Xử lý khi gặp lỗi

PVC Pending trước khi có Pod là hành vi dự kiến với WaitForFirstConsumer.

## Tự đánh giá

Vì sao ReadWriteOnce không đồng nghĩa với chỉ một Pod?

[Tài liệu tham khảo](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/persistent-volumes/gce-pd-csi-driver)
