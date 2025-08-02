#!/bin/bash

set -e

# Configuration
DOCKER_USERNAME="shivam19431"
BACKEND_IMAGE="${DOCKER_USERNAME}/repair-backend:latest"
FRONTEND_IMAGE="${DOCKER_USERNAME}/repair-frontend:latest"

echo "=== Building and pushing Docker images ==="
cd app/backend
docker build -t ${BACKEND_IMAGE} .
docker push ${BACKEND_IMAGE}
cd ../frontend
docker build -t ${FRONTEND_IMAGE} .
docker push ${FRONTEND_IMAGE}
cd ../..

echo "=== Deploying Infrastructure ==="
cd terraform
terraform init
terraform apply -auto-approve

frontend_url=$(terraform output -raw frontend_url)
backend_ip=$(terraform output -raw backend_private_ip)

echo "=== Deployment Complete ==="
echo "Application URL: ${frontend_url}"
echo "Backend IP: ${backend_ip}"

echo "=== Testing Application ==="
echo "Testing frontend..."
curl -s ${frontend_url} | grep -q "Device Repair Ticket" && \
  echo "Frontend is working!" || echo "Frontend test failed"

echo "Testing backend API..."
curl -s -X POST -H "Content-Type: application/json" \
  -d '{"deviceName":"iPhone 12","brandName":"Apple","problem":"Screen not working"}' \
  "http://${backend_ip}:3000/repairs" && \
  echo "Backend API is working!" || echo "Backend API test failed"

cd ..