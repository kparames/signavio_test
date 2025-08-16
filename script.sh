#!/bin/bash
set -e

# CONFIG
DOCKER_USER="kparames"
APP1_NAME="app1"
APP2_NAME="app2"
TAG=$(date +%Y%m%d%H%M%S) # unique tag based on timestamp

# 1️⃣ Start Minikube if not running
if ! minikube status >/dev/null 2>&1; then
    echo "🚀 Starting Minikube..."
    minikube start
fi

# 2️⃣ Build and push to Docker Hub
echo "🔨 Building and pushing images with tag: $TAG"

docker build -t $DOCKER_USER/$APP1_NAME:$TAG ./app1
docker push $DOCKER_USER/$APP1_NAME:$TAG

docker build -t $DOCKER_USER/$APP2_NAME:$TAG ./app2
docker push $DOCKER_USER/$APP2_NAME:$TAG

# 3️⃣ Update Kubernetes manifests with new tags
echo "📝 Updating manifests with new tags..."
sed -i.bak "s|image: $DOCKER_USER/$APP1_NAME:.*|image: $DOCKER_USER/$APP1_NAME:$TAG|g" k8s/app1-deployment.yaml
sed -i.bak "s|image: $DOCKER_USER/$APP2_NAME:.*|image: $DOCKER_USER/$APP2_NAME:$TAG|g" k8s/app2-deployment.yaml

# Ensure imagePullPolicy is Always
sed -i.bak "s|imagePullPolicy:.*|imagePullPolicy: Always|g" k8s/app1-deployment.yaml
sed -i.bak "s|imagePullPolicy:.*|imagePullPolicy: Always|g" k8s/app2-deployment.yaml

# 4️⃣ Delete old deployments to ensure clean pull
echo "🧹 Cleaning old deployments..."
kubectl delete deployment $APP1_NAME --ignore-not-found
kubectl delete deployment $APP2_NAME --ignore-not-found

# 5️⃣ Deploy updated versions
echo "🚢 Deploying new versions..."
kubectl apply -f k8s/app1-deployment.yaml
kubectl apply -f k8s/app2-deployment.yaml

# 6️⃣ Wait for pods
echo "⏳ Waiting for pods to be ready..."
kubectl wait --for=condition=ready pod -l app=$APP1_NAME --timeout=60s
kubectl wait --for=condition=ready pod -l app=$APP2_NAME --timeout=60s

echo "🌐 Calling App1..."
kubectl port-forward service/app1-service 5001:5000 &
PF1_PID=$!
curl -s http://localhost:5000

# 7️⃣ Test App2 by port-forwarding
echo "🌐 Testing App2..."
kubectl port-forward service/app2-service 5002:5000 &
PF2_PID=$!
sleep 3

echo "Calling App2:"
curl -s http://localhost:5001
curl -s http://localhost:5002
kill $PF1_PID $PF2_PID
