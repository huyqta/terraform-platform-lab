# TPL-12 · Pod, Deployment, Service và Lens

**Thời lượng dự kiến** 3 giờ  
**Điều kiện trước khi bắt đầu** [TPL-10](TPL-10.md), [TPL-11](TPL-11.md)

Viết workload Terraform ở root riêng và xác minh từ trong cluster. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Tạo namespace, kubernetes_deployment_v1 và kubernetes_service_v1, dùng digest image và readiness/liveness /healthz.

   Tạo root `work/tpl-12` sau khi kubectl đã truy cập được cluster. Cấu hình Kubernetes provider dùng kubeconfig, ví dụ `config_path = pathexpand("~/.kube/config")`, và chỉ định đúng context nếu máy có nhiều cluster. Tạo `kubernetes_namespace_v1` tên `lab`, rồi Deployment tên `health`, một replica, container `health`, image theo digest và port 8080. Lặp chính xác nhãn `app = "health"` ở selector và Pod template. Viết readiness/liveness probe HTTP đường dẫn `/healthz` cổng 8080. Service `ClusterIP` tên `health` chọn cùng nhãn, mở port 80 và chuyển tới target port 8080. ClusterIP cấp địa chỉ nội bộ ổn định dù Pod đổi.

2. Chạy rollout status và port-forward trước khi mở public.

   Sau apply, chạy `kubectl -n lab rollout status deployment/health --timeout=180s`, `kubectl -n lab get pods` và `kubectl -n lab get endpointslices -l kubernetes.io/service-name=health`. Nếu thấy Pod và endpoint, chạy lệnh port-forward ở cửa sổ riêng và curl từ cửa sổ khác. Kỳ vọng HTTP 200, rồi Ctrl+C để dừng port-forward. Tài nguyên vẫn chỉ truy cập qua mạng cluster.

   ```bash
   kubectl -n lab port-forward service/health 8080:80
   # Terminal khác
   curl -i http://127.0.0.1:8080/healthz
   ```

3. Mở đúng kubeconfig trong Lens, đối chiếu Pod, events và logs với kubectl.

   Mở Lens trên desktop và thêm đúng kubeconfig đã kiểm tra ở TPL-11. Xác nhận tên cluster bằng `kubectl config current-context`, rồi chọn namespace `lab` trong Lens. Mở Pod của Deployment health, so trạng thái Ready và dòng log cùng thời điểm với `kubectl -n lab logs deployment/health`. So tab Events với `kubectl -n lab describe pod <tên-pod>`. Nếu dùng WSL, Lens trên Windows cần plugin xác thực mà Windows cũng gọi được.

4. Dùng Pod thử để kiểm tra egress qua NAT bằng endpoint ngoài Google và đối chiếu IP với NAT.

   Chọn một image thử có curl đã được phép pull, ưu tiên dùng digest từ registry lab. Đặt `CURL_IMAGE` là tham chiếu đầy đủ rồi chạy ví dụ dưới. Ghi IP công cộng trả về từ **Pod**, sau đó đối chiếu dải IP đang được Cloud NAT cấp tự động bằng lệnh ở TPL-09. Nếu Pod không khởi động, đọc Events trước. Nếu Pod chạy mà không kết nối, xem NAT, firewall và route. Pod thử có thể được dọn thủ công nếu phiên chạy bị ngắt.

   ```bash
   kubectl -n lab run nat-check --image="$CURL_IMAGE" --restart=Never --rm -i --command -- curl -fsS https://api.ipify.org
   ```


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
