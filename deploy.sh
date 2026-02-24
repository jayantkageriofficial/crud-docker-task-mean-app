#!/bin/bash
set -e

APP_DIR="/opt/mean-app"
cd "$APP_DIR"

echo "=== Starting safe deployment ==="
echo "Pulling latest images..."
docker compose pull

echo "Starting containers (zero-downtime update)..."
docker compose up -d --no-deps --build

echo "Waiting for services to be healthy..."
# Wait for backend health check
MAX_ATTEMPTS=30
ATTEMPTS=0
while [ $ATTEMPTS -lt $MAX_ATTEMPTS ]; do
  if docker compose exec -T backend wget --quiet --tries=1 --spider http://localhost:8080/ 2>/dev/null; then
    echo "✓ Backend is healthy"
    break
  fi
  ATTEMPTS=$((ATTEMPTS + 1))
  echo "Waiting for backend... ($ATTEMPTS/$MAX_ATTEMPTS)"
  sleep 2
done

if [ $ATTEMPTS -eq $MAX_ATTEMPTS ]; then
  echo "✗ Backend failed to become healthy in time"
  exit 1
fi

# Wait for frontend health check
ATTEMPTS=0
while [ $ATTEMPTS -lt $MAX_ATTEMPTS ]; do
  if docker compose exec -T frontend wget --quiet --tries=1 --spider http://localhost/ 2>/dev/null; then
    echo "✓ Frontend is healthy"
    break
  fi
  ATTEMPTS=$((ATTEMPTS + 1))
  echo "Waiting for frontend... ($ATTEMPTS/$MAX_ATTEMPTS)"
  sleep 2
done

if [ $ATTEMPTS -eq $MAX_ATTEMPTS ]; then
  echo "✗ Frontend failed to become healthy in time"
  exit 1
fi

echo "Cleaning up dangling images..."
docker image prune -f

echo "=== Deployment completed successfully ==="
