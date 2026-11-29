# TPL-10 · Artifact Registry và container health app

**Thời lượng dự kiến** 1.5 giờ  
**Điều kiện trước khi bắt đầu** [TPL-06](TPL-06.md)

Tách Terraform tạo registry khỏi build và push image. Xem [nền tảng và thuật ngữ](../docs/glossary.md).

## Thực hành

1. Viết google_artifact_registry_repository ở chế độ Docker. Sau TPL-11, cấp quyền đọc repository cho node service account trước khi làm TPL-12.
2. Chạy server.py và kiểm tra 200, 503 trước khi build.
3. Cấu hình gcloud auth configure-docker cho host region.
4. Build linux/amd64 nếu node dùng amd64, push và ghi image digest.

## Kiểm chứng

- gcloud artifacts docker images list "$REGION-docker.pkg.dev/$PROJECT_ID/$REPO" --include-tags

**Bàn giao** Terraform repository và tham chiếu image theo digest.

**Đạt khi** Image tồn tại trong Artifact Registry và fixture trả đúng mã phản hồi ở local.

## Xử lý khi gặp lỗi

ImagePullBackOff → kiểm tra repo, digest, kiến trúc và quyền của danh tính node.

## Tự đánh giá

Tại sao push image không nằm trong terraform apply?

[Tài liệu tham khảo](https://docs.cloud.google.com/artifact-registry/docs/docker/pushing-and-pulling)
