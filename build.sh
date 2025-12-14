#!/bin/bash
set -e

IMAGE_NAME="${IMAGE_NAME:-glm-asr}"
IMAGE_TAG="${IMAGE_TAG:-latest}"
PLATFORM="${PLATFORM:-linux/amd64}"

echo "Building ${IMAGE_NAME}:${IMAGE_TAG} for ${PLATFORM}..."

# Create buildx builder if not exists
if ! docker buildx inspect multiarch-builder &>/dev/null; then
    echo "Creating buildx builder..."
    docker buildx create --name multiarch-builder --use
fi

docker buildx use multiarch-builder

# Build and load to local docker (--load only works for single platform)
docker buildx build \
    --platform "${PLATFORM}" \
    --tag "${IMAGE_NAME}:${IMAGE_TAG}" \
    --load \
    .

echo "Done! Image: ${IMAGE_NAME}:${IMAGE_TAG}"
echo ""
echo "To push to registry, run:"
echo "  docker push ${IMAGE_NAME}:${IMAGE_TAG}"
