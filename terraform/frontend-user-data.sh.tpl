#!/bin/bash

docker_image="${docker_image}"
backend_ip="${backend_ip}"

echo "Starting Docker installation..."
sudo apt-get update -qq
sudo apt-get install -qq -y apt-transport-https ca-certificates curl software-properties-common
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo apt-key add -
sudo add-apt-repository -y "deb [arch=amd64] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable"
sudo apt-get update -qq
sudo apt-get install -qq -y docker-ce

echo "Starting frontend container with backend IP: ${backend_ip}"
sudo docker pull ${docker_image}
sudo docker run -d \
  -p 8080:80 \
  --name frontend-app \
  -e BACKEND_IP=${backend_ip} \
  ${docker_image}

echo "Current running containers:"
sudo docker ps