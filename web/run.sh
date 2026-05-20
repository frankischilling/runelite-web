#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

image="${RUNELITE_WEB_IMAGE:-runelite-web:local}"
container="${RUNELITE_WEB_CONTAINER:-runelite-web}"
volume="${RUNELITE_WEB_VOLUME:-runelite-web-home}"
host="${RUNELITE_WEB_HOST:-127.0.0.1}"
port="${WEB_PORT:-6080}"
credentials_file="${RUNELITE_CREDENTIALS_FILE:-}"

if ! command -v docker >/dev/null 2>&1
then
	echo "Docker is not installed or is not on PATH."
	exit 1
fi

docker_info_error="$(mktemp)"
if ! docker info >/dev/null 2>"$docker_info_error"
then
	docker_info_message="$(cat "$docker_info_error")"
	rm -f "$docker_info_error"

	if [[ "$docker_info_message" == *"permission denied"* ]] || [[ "$docker_info_message" == *"Permission denied"* ]]
	then
		cat >&2 <<'EOF'
Docker is running, but this user cannot access /var/run/docker.sock.

Run once with sudo:
  sudo bash web/run.sh

Or add your user to the docker group, then start a new login shell:
  sudo usermod -aG docker "$USER"
  newgrp docker
EOF
		exit 1
	fi

	cat >&2 <<EOF
Docker is installed, but the daemon is not reachable.

docker info reported:
$docker_info_message

On Arch with the system Docker service:
  sudo systemctl start docker

If that already returned successfully, inspect why the socket is still missing:
  sudo systemctl status docker --no-pager -l
  sudo journalctl -u docker -n 80 --no-pager

Also check whether your shell is pointing Docker at a nonstandard daemon:
  echo "\${DOCKER_HOST:-}"
  docker context ls

To start Docker automatically on boot:
  sudo systemctl enable docker

If you do not want to prefix Docker commands with sudo, add your user to the docker group, then start a new login shell:
  sudo usermod -aG docker "$USER"
  newgrp docker

Then rerun:
  bash web/run.sh
EOF
	exit 1
fi
rm -f "$docker_info_error"

docker build \
	-f "$repo_root/web/Dockerfile" \
	-t "$image" \
	"$repo_root"

docker volume create "$volume" >/dev/null

if docker ps -a --format '{{.Names}}' | grep -Fxq "$container"
then
	echo "Container '$container' already exists. Remove it with:"
	echo "  docker rm -f $container"
	exit 1
fi

docker_run_args=(
	--rm
	-it
	--name "$container"
	-p "$host:$port:6080"
	-e "SCREEN_WIDTH=${SCREEN_WIDTH:-1280}"
	-e "SCREEN_HEIGHT=${SCREEN_HEIGHT:-800}"
	-e "SCREEN_DEPTH=${SCREEN_DEPTH:-24}"
	-e "RUNELITE_ARGS=${RUNELITE_ARGS:---safe-mode --noupdate}"
	-e "JAVA_ARGS=${JAVA_ARGS:--Dsun.java2d.xrender=false}"
	-e "VNC_PASSWORD=${VNC_PASSWORD:-}"
	-v "$volume:/home/runelite/.runelite"
)

if [[ -n "$credentials_file" ]]
then
	if [[ ! -f "$credentials_file" ]]
	then
		echo "RUNELITE_CREDENTIALS_FILE does not exist: $credentials_file" >&2
		exit 1
	fi
	credentials_file="$(realpath "$credentials_file")"

	docker_run_args+=(
		-v "$credentials_file:/home/runelite/.runelite/credentials.properties"
	)
fi

docker run \
	"${docker_run_args[@]}" \
	"$image"
