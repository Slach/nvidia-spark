# curl https://installama.sh | sh
# Build the stock llama.cpp:spark-full image.
# Default: latest non-draft release tag (LLAMA_CPP_RELEASE).
#   LLAMA_CPP_RELEASE=b13465 ./build-llama.cpp-cuda13-docker.sh  # pin an explicit tag
#   LLAMA_CPP_MASTER=1 ./build-llama.cpp-cuda13-docker.sh        # build from master instead
# (new arch support, e.g. nemochonk PRs #35028/#35052, lands in master between releases)
CUR_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
source "${CUR_DIR}/.env"
mkdir -p ~/src/github.com/ggml-org/llama.cpp
git clone git@github.com:ggml-org/llama.cpp.git ~/src/github.com/ggml-org/llama.cpp || true
cd ~/src/github.com/ggml-org/llama.cpp
if [ -n "${LLAMA_CPP_MASTER}" ]; then
  git checkout master
  git pull
  echo "building from master: $(git log -1 --format='%h %ad')"
else
  # latest non-draft release tag if not pinned explicitly; tag scheme is mixed
  # (legacy bNNNNN + new vX.Y.Z), so pick by published_at, not by name
  LLAMA_CPP_RELEASE=${LLAMA_CPP_RELEASE:-$(curl -s -H "Accept: application/vnd.github+json" ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "https://api.github.com/repos/ggml-org/llama.cpp/releases?per_page=100" | jq -r '[.[] | select(.draft == false)] | sort_by(.published_at) | last | .tag_name')}
  echo "building release: ${LLAMA_CPP_RELEASE}"
  git checkout master
  git pull
  git checkout "${LLAMA_CPP_RELEASE}"
fi
CUDA_VERSION=13.3.1
UBUNTU_VERSION=$(grep 'VERSION_ID' /etc/os-release | cut -d'"' -f2)
CUDA_DOCKER_ARCH=121
docker build --progress=plain --platform=linux/arm64 -f "${CUR_DIR}/Dockerfile.llama.cpp.spark" --build-arg UBUNTU_VERSION=${UBUNTU_VERSION} --build-arg CUDA_VERSION=${CUDA_VERSION} --build-arg CUDA_DOCKER_ARCH=${CUDA_DOCKER_ARCH} --target full -t llama.cpp:spark-full .
cd -
