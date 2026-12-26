# Cow wisdom web server

## Prerequisites

    sudo apt install fortune-mod cowsay -y

## How to use?

1. Run `./wisecow.sh`
2. Point the browser to server port (default 4499)

## What to expect?
![wisecow](https://github.com/nyrahul/wisecow/assets/9133227/8d6bfde3-4a5a-480e-8d55-3fef60300d98)

---

# AccuKnox DevOps Trainee Practical Assessment — Wisecow

This repository contains my solution for the AccuKnox DevOps Trainee Practical Assessment:

1. **Problem Statement 1:** Containerizing and deploying **Wisecow** to Kubernetes (Minikube) with Ingress-NGINX, TLS/HTTPS, and a GitHub Actions CI/CD pipeline publishing to GitHub Container Registry (`ghcr.io`).
2. **Problem Statement 2:** Linux system health monitoring and HTTP/HTTPS application health checking scripts.

## Repository Structure

- `.github/workflows/ci-cd.yml` — GitHub Actions CI/CD pipeline (GHCR build/push + K8s deploy)
- `k8s/deployment.yaml` — 2-replica Deployment with probes and resource limits
- `k8s/service.yaml` — ClusterIP Service exposing port 80 -> 4499
- `k8s/ingress.yaml` — NGINX Ingress with TLS termination and SSL redirect
- `scripts/system_health_monitor.sh` — Bash script monitoring CPU, memory, disk, and processes
- `scripts/app_health_checker.py` — Python HTTP/HTTPS endpoint health checker
- `Dockerfile` — Ubuntu 22.04 image with `fortune-mod`, `fortunes`, `cowsay`, and `netcat-openbsd`
- `.gitignore` — Excludes TLS private keys, certs, and runtime logs
- `wisecow.sh` — Wisecow server script

## Problem Statement 1: Docker, Kubernetes & CI/CD

### 1. Dockerization
    docker build -t wisecow:latest .
    docker run -d -p 4499:4499 --name wisecow wisecow:latest
    curl http://localhost:4499

### 2. Kubernetes Deployment (Minikube) with TLS/HTTPS
    minikube start --driver=docker --memory=2200 --cpus=2
    minikube addons enable ingress
    minikube image load wisecow:latest

    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
      -keyout tls.key -out tls.crt \
      -subj "/CN=wisecow.local/O=wisecow"
    kubectl create secret tls wisecow-tls-secret --key tls.key --cert tls.crt

    kubectl apply -f k8s/
    kubectl get all,ingress

    echo "$(minikube ip) wisecow.local" | sudo tee -a /etc/hosts
    curl -k https://wisecow.local

### 3. CI/CD Pipeline (GitHub Actions)
- **CI (`build-and-push`):** Runs on push/PR to `main`, builds the Docker image, and pushes `latest` and `sha-*` tags to `ghcr.io/vishwajeet-gaikwad/wisecow-assessment/wisecow`.
- **CD (`deploy`):** Applies `k8s/` manifests and waits for rollout completion when a `KUBE_CONFIG` repository secret is configured.

## Problem Statement 2: Monitoring & Health Check Scripts

### 1. System Health Monitor (`scripts/system_health_monitor.sh`)
Monitors CPU, memory, `/` disk usage, and running process count against thresholds (80% for CPU/Memory/Disk, 300 processes) and logs alerts to `./system_health.log`.

    chmod +x scripts/system_health_monitor.sh
    ./scripts/system_health_monitor.sh

Sample output:

    [2026-12-26 09:47:42] System Health Check
    [2026-12-26 09:47:42] OK: CPU usage: 58%
    [2026-12-26 09:47:42] OK: Memory usage: 45%
    [2026-12-26 09:47:42] OK: Disk usage on /: 45%
    [2026-12-26 09:47:42] OK: Running processes: 278

### 2. Application Health Checker (`scripts/app_health_checker.py`)
Checks an HTTP/HTTPS endpoint, prints status (`UP`/`DOWN`), HTTP code, and latency, and exits `0` when healthy (`2xx`–`3xx`) or `1` otherwise. Use `--insecure` for self-signed TLS certificates.

    chmod +x scripts/app_health_checker.py
    python3 scripts/app_health_checker.py https://wisecow.local --insecure

Sample output:

    [2026-12-26 09:48:44] URL: https://wisecow.local | STATUS: UP | HTTP: 200 | LATENCY: 60.5ms | Healthy response
