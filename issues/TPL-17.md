# TPL-17 · Persistent Disk và vòng đời PersistentVolume

**Thời lượng dự kiến** 2 giờ  
**Điều kiện trước khi bắt đầu** [TPL-12](TPL-12.md)

Viết PVC dùng CSI và kiểm tra tính bền vững qua Pod replacement. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Xác nhận Compute Engine PD CSI driver trên GKE.
2. Viết StorageClass với WaitForFirstConsumer và reclaim policy đã chọn.
3. Viết PVC ReadWriteOnce và Pod writer, ghi marker rồi tạo lại Pod cùng claim.
4. Dọn binding và đối chiếu disk Compute Engine tương ứng.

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
