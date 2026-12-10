#!/bin/bash
# Usage: ./docker-nuke.sh zucker

if [ -z "$1" ]; then
  echo "Usage: $0 <container-name>"
  exit 1
fi

NAME=$1

echo "[*] Nuking container: $NAME"

# 1. Get image ID and volume names BEFORE deleting container
IMAGE_ID=$(docker inspect $NAME --format='{{.Image}}' 2>/dev/null)
VOLUMES=$(docker inspect $NAME --format '{{ range .Mounts }}{{ if eq .Type "volume" }}{{ .Name }} {{ end }}{{ end }}' 2>/dev/null)

# 2. Stop & remove container + anonymous volumes
echo "[*] Removing container..."
docker stop $NAME
docker rm -f $NAME --volumes 2>/dev/null || echo "Container not found or already removed"

# 3. Remove image
if [ ! -z "$IMAGE_ID" ]; then
  echo "[*] Removing image: $IMAGE_ID"
  docker rmi -f $IMAGE_ID 2>/dev/null
fi
# Also try by name
docker rmi -f $NAME 2>/dev/null

# 4. Remove named volumes
if [ ! -z "$VOLUMES" ]; then
  echo "[*] Removing volumes: $VOLUMES"
  docker volume rm $VOLUMES 2>/dev/null
fi
docker volume rm $NAME

# 5. Try compose down if compose file exists in current dir
if [ -f "docker-compose.yml" ] || [ -f "compose.yml" ]; then
  echo "[*] Found compose file, running compose down..."
  docker compose down --volumes --rmi all --remove-orphans 2>/dev/null
fi

# 6. Cleanup leftovers for that name
docker network rm ${NAME}_default 2>/dev/null
docker network rm ${NAME} 2>/dev/null

echo "[*] Verify:"
docker ps -a | grep $NAME || echo "No container"
docker images -a | grep $NAME || echo "No image"
docker volume ls | grep $NAME || echo "No volume"

echo "[✓] Done. $NAME completely removed."
