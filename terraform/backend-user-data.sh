#!/bin/bash
set -e

docker_image="${docker_image}"
db_password="${db_password}"  # Changed here

# Install Docker
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg lsb-release

sudo mkdir -m 0755 -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | \
sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io

sudo usermod -aG docker ubuntu

# Wait for Docker daemon
sleep 10
while ! sudo docker info >/dev/null 2>&1; do
  sleep 1
done

# Docker setup
sudo docker network create repair-network
sudo docker volume create mysql_data

sudo docker run -d \
  --name mysql \
  --network repair-network \
  -p 3306:3306 \
  -e MYSQL_ROOT_PASSWORD=${db_password} \
  -e MYSQL_DATABASE=repairdb \
  -v mysql_data:/var/lib/mysql \
  mysql

# Wait for MySQL to be ready
sleep 30

sudo docker exec mysql mysql -uroot -p${db_password} -e \
"CREATE USER 'repair_user'@'%' IDENTIFIED BY '${db_password}'; \
 GRANT ALL PRIVILEGES ON repairdb.* TO 'repair_user'@'%'; \
 FLUSH PRIVILEGES;"

# Run backend app
sudo docker run -d \
  --name backend-app \
  --network repair-network \
  -p 3000:3000 \
  -e MYSQL_HOST=mysql \
  -e MYSQL_USER=repair_user \
  -e MYSQL_PASSWORD=${db_password} \
  -e MYSQL_DATABASE=repairdb \
  ${docker_image}
