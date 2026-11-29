# TPL-10 · Artifact Registry và container health app

**Thời lượng dự kiến** 1.5 giờ  
**Điều kiện trước khi bắt đầu** [TPL-06](TPL-06.md)

Tách Terraform tạo registry khỏi build và push image. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_artifact_registry_repository ở chế độ Docker. Sau TPL-11, cấp quyền đọc repository cho node service account trước khi làm TPL-12.

   Trong root registry, tạo `google_artifact_registry_repository.lab` với `location = var.region`, `repository_id = "tpl-images"` và `format = "DOCKER"`. Bật `artifactregistry.googleapis.com`, lập plan và apply đúng project. Repository là nơi lưu image đã build. Sau TPL-11, khi có email node service account, viết thêm `google_artifact_registry_repository_iam_member` với đúng `project`, `location`, `repository`, vai trò `roles/artifactregistry.reader` và member `serviceAccount:<email-node>`.

2. Chạy server.py và kiểm tra 200, 503 trước khi build.

   Từ gốc repo, chạy `python3 starter/health-app/server.py` trong terminal thứ nhất. Ở terminal thứ hai, chạy `curl -i http://127.0.0.1:8080/healthz` và `curl -i http://127.0.0.1:8080/demo-error`. Dòng trạng thái tương ứng là 200 và 503. So `request_id` trong phản hồi 503 với dòng JSON in ở terminal thứ nhất. Bấm Ctrl+C ở terminal chạy ứng dụng khi xong.

3. Cấu hình gcloud auth configure-docker cho host region.

   Đặt `REPO=tpl-images` theo mã và cấu hình Docker dùng cùng hostname với region. Chạy `gcloud auth configure-docker "$REGION-docker.pkg.dev"`. Lệnh cấu hình cách Docker lấy credential. Tài khoản dùng push cần quyền ghi repository. Quyền đọc của node chỉ cần lúc GKE pull image sau này.

4. Build linux/amd64 nếu node dùng amd64, push và ghi image digest.

   Thay biến môi trường bằng giá trị đã xác nhận rồi build và push từ gốc repo. Dùng `linux/amd64` khi node là amd64, đặc biệt nếu máy build là Apple Silicon. Tag `v1` là nhãn có thể trỏ sang image khác. Digest là định danh nội dung, nên ghi chính xác `IMAGE@sha256:...` để Deployment lặp lại cùng bản build.

   ```bash
   export IMAGE="$REGION-docker.pkg.dev/$PROJECT_ID/$REPO/health"
   docker build --platform linux/amd64 -t "$IMAGE:v1" starter/health-app
   docker push "$IMAGE:v1"
   gcloud artifacts docker images list "$REGION-docker.pkg.dev/$PROJECT_ID/$REPO" --include-tags
   ```

## Kiểm chứng

- gcloud artifacts docker images list "$REGION-docker.pkg.dev/$PROJECT_ID/$REPO" --include-tags

**Bàn giao** Terraform repository và tham chiếu image theo digest.

**Đạt khi** Image tồn tại trong Artifact Registry và fixture trả đúng mã phản hồi ở local.

## Xử lý khi gặp lỗi

ImagePullBackOff → kiểm tra repo, digest, kiến trúc và quyền của danh tính node.

## Tự đánh giá

Tại sao push image không nằm trong terraform apply?

[Tài liệu tham khảo](https://docs.cloud.google.com/artifact-registry/docs/docker/pushing-and-pulling)
