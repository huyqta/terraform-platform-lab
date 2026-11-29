# TPL-12 · Pod, Deployment, Service và Lens

**Thời lượng dự kiến** 3 giờ  
**Điều kiện trước khi bắt đầu** [TPL-10](TPL-10.md), [TPL-11](TPL-11.md)

Viết workload Terraform ở root riêng và xác minh từ trong cluster. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo namespace, kubernetes_deployment_v1 và kubernetes_service_v1, dùng digest image và readiness/liveness /healthz.
2. Chạy rollout status và port-forward trước khi mở public.
3. Mở đúng kubeconfig trong Lens, đối chiếu Pod, events và logs với kubectl.
4. Dùng Pod thử để kiểm tra egress qua NAT bằng endpoint ngoài Google và đối chiếu IP với NAT.

Chọn port container 8080 và đặt tên container là `health` để khớp mẫu Cloud Logging. Nối selector của Service với nhãn Pod, rồi chạy `kubectl -n lab port-forward service/health 8080:80` trong cửa sổ riêng. Lens dùng cùng context đã kiểm chứng bằng kubectl.

## Kiểm chứng

- kubectl -n lab rollout status deployment/health
- curl -fsS http://127.0.0.1:8080/healthz

**Bàn giao** Root workload và ảnh Lens che thông tin nhạy cảm.

**Đạt khi** Deployment Ready, Service có endpoint và egress ra ngoài qua IP NAT.

## Xử lý khi gặp lỗi

Lens lỗi credential plugin → kiểm tra plugin trong PATH của ứng dụng và kubeconfig context.

## Tự đánh giá

Khi nào readiness sai làm Service mất endpoint dù Pod vẫn Running?

[Tài liệu tham khảo](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/cluster-access-for-kubectl)
