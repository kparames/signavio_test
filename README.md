# Kubernetes Setup with Port Forwarding

This project demonstrates deploying two simple applications (`app1` and `app2`) into a Kubernetes cluster (tested with **minikube** on macOS).  
Applications are containerized, pushed to a private Docker registry, and deployed to Kubernetes.

---

## Prerequisites

- Docker installed and running
- Minikube installed (`brew install minikube`)
- kubectl installed (`brew install kubectl`)
- A Docker Hub (or private registry) account for pushing images
 

---

## Quick Setup

Clone this repo and run the setup script:

```bash
chmod +x script.sh
./script.sh



This will:

1. Start Minikube (if not running).

2. Build Docker images for app1 and app2.

3. Push them into Minikube's Docker environment.

4. Deploy Kubernetes manifests (app1, app2 + Services).

5. Port-forward services for testing.

6. Call app1, which internally calls app2.


Cleanup

To delete everything:

kubectl delete -f k8s/
minikube stop



Manual Step: 

## Steps

### 1. Build and Push Images

Build Docker images locally and push them to your registry.

```bash
# Build images
docker build -t <your-dockerhub-username>/app1:latest ./app1
docker build -t <your-dockerhub-username>/app2:latest ./app2

# Push to registry
docker push <your-dockerhub-username>/app1:latest
docker push <your-dockerhub-username>/app2:latest


2. Deploy to Minikube

Apply Kubernetes manifests:

kubectl apply -f k8s/app1-deployment.yaml
kubectl apply -f k8s/app1-service.yaml

kubectl apply -f k8s/app2-deployment.yaml
kubectl apply -f k8s/app2-service.yaml


Verify: 
kubectl get pods
kubectl get svc


3. Port Forwarding (Local Access)

Since LoadBalancer/Ingress is not used here, access services via port forwarding.

Forward App1

kubectl port-forward service/app1-service 5001:5000

Access:
curl http://localhost:5001


Forward App2

Open a new terminal:

kubectl port-forward service/app2-service 5002:5000

Access:

curl http://localhost:5002


4. Testing Communication

If App1 calls App2 internally (cluster DNS):

Inside App1 pod, call App2:

kubectl exec -it <app1-pod-name> -- curl http://app2-service:5000



5. Cleanup

Delete deployments and services:

kubectl delete -f k8s/app1-deployment.yaml
kubectl delete -f k8s/app1-service.yaml
kubectl delete -f k8s/app2-deployment.yaml
kubectl delete -f k8s/app2-service.yaml


Notes

In production, Ingress or LoadBalancer would be used instead of port-forward.

For local testing on minikube, you can also explore:

minikube service <service-name> (opens in browser)

minikube tunnel (for LoadBalancer support)
