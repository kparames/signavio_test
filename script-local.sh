#!/bin/bash
set -e

# Start Minikube
minikube start

# Use Minikube’s Docker daemon
eval $(minikube docker-env)

# Build images locally
docker build -t app1:latest ./app1
docker build -t app2:latest ./app2



# Push images to registery 
# docker push kparames/app1:1.0
# docker push kparames/app2:1.0

# Apply Kubernetes manifests
kubectl apply -f k8s/app1-deployment.yaml
kubectl wait --for=condition=ready pod -l app=app1 --timeout=60s

kubectl apply -f k8s/app2-deployment.yaml
kubectl wait --for=condition=ready pod -l app=app2 --timeout=60s

# Wait for pods to be ready
echo "Waiting for pods..."
kubectl wait --for=condition=ready pod -l app=app1 --timeout=60s
kubectl wait --for=condition=ready pod -l app=app2 --timeout=60s

# # Get URL for app2
# APP2_URL=$(minikube service app2-service --url)

# # Call applications
# echo "Calling App1:"
# kubectl exec -it $(kubectl get pod -l app=app1 -o jsonpath="{.items[0].metadata.name}") -- curl -s http://localhost:5000

# echo "Calling App2:"
# curl -s $APP2_URL


# Port-forward app2-service to localhost:5001
kubectl port-forward service/app2-service 5001:5000 &
PF_PID=$!
sleep 3

# Call app2 via localhost
echo "Calling App2:"
curl -s http://localhost:5001
kill $PF_PID
