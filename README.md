# oyd-exercise-3-3 — Módulo EKS

Clúster Amazon EKS aprovisionado con Terraform, ejecutando una API de health-check en Python desplegada mediante manifiestos de Kubernetes.

## Prerrequisitos

- Terraform CLI >= 1.8
- AWS CLI v2 configurado con credenciales (región: us-west-2)
- kubectl instalado
- Docker Desktop corriendo
- Cuenta de Docker Hub

## Configuración

### 1. Construir y subir la imagen Docker

```bash
docker buildx build --platform linux/arm64 \
  -t sandras26/ex33-health-api:1.0.0 \
  --push app/
```

### 2. Inicializar Terraform

```bash
cd infra/
terraform init
```

### 3. Planificar

```bash
terraform plan -var-file=envs/dev/dev.tfvars
```

### 4. Aplicar (crea el clúster EKS — tarda ~15 minutos)

```bash
terraform apply -var-file=envs/dev/dev.tfvars
```

### 5. Conectar kubectl al clúster

```bash
aws eks update-kubeconfig \
  --region us-west-2 \
  --name $(terraform output -raw cluster_name)
```

### 6. Verificar que los nodos están listos

```bash
kubectl get nodes -o wide
```

### 7. Desplegar la aplicación

```bash
kubectl apply -f k8s/
```

### 8. Esperar los pods y obtener la URL del Load Balancer

```bash
kubectl get pods -n ex33 -w
kubectl get svc -n ex33
```

### 9. Probar los endpoints

```bash
NLB="ad1384550c8234b4b8d273f2c84495be-24c5bad719a54a7a.elb.us-west-2.amazonaws.com"

curl http://${NLB}/health
# Esperado: {"status":"ok","compute":"eks"}

curl -X POST http://${NLB}/echo \
  -H "Content-Type: application/json" \
  -d '{"message":"hello"}'
# Esperado: {"compute":"eks","message":"hello"}
```

## Destruir (importante — evitar cargos)

```bash
# 1. Eliminar recursos de Kubernetes primero (elimina el NLB)
kubectl delete -f k8s/

# 2. Destruir la infraestructura de Terraform
cd infra/
terraform destroy -var-file=envs/dev/dev.tfvars
```

> ⚠️ Siempre elimina los recursos de Kubernetes ANTES de correr terraform destroy.
> Si el NLB existe cuando se corre destroy, el VPC puede quedarse colgado.
## Evidence

### Nodos del clúster — kubectl get nodes -o wide
![EKS Nodes](infra/evidence/eks-nodes.png)

### curl output — both endpoints
![EKS Nodes](infra/evidence/endpoint_get.png)
![EKS Nodes](infra/evidence/endpoint_post.png)

VER **[infra/evidence/curl-output.txt](infra/evidence/curl-output.txt)**