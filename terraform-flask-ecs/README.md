# Flask App on AWS ECS — Terraform

## Architecture

Reference: https://docs.aws.amazon.com/AmazonECS/latest/developerguide/networking-outbound.html

```
Internet
   │
   ▼
[ALB]  ← public subnets (AZ-a, AZ-c)
   │
   ▼
[ECS Tasks]  ← private subnets (AZ-a, AZ-c)
   │
   ▼
[NAT Gateway] → Internet (ECR pulls, CloudWatch, external APIs)
```

## File structure

```
.
├── main.tf               # root module, wires networking + ecs
├── variables.tf          # input variable declarations
├── outputs.tf            # useful outputs after apply
├── dev.tfvars            # dev environment values
├── modules/
│   ├── networking/       # VPC, subnets, IGW, NAT, route tables
│   └── ecs/              # ECR, ALB, ECS cluster/service, IAM, autoscaling
```

## Quick start

### 1. Build and push your Docker image

```bash
# Get ECR URL from first apply (chicken-and-egg: apply with a placeholder image first)
terraform init
terraform apply -var-file=dev.tfvars -var='container_image=nginx:latest'

# Then push your real image
ECR_URL=$(terraform output -raw ecr_repository_url)
aws ecr get-login-password --region ap-northeast-1 | \
  docker login --username AWS --password-stdin $ECR_URL

docker build --platform=linux/amd64 -t flask-app .
docker tag flask-app:latest 436685327287.dkr.ecr.ap-northeast-1.amazonaws.com/flask-app-dev:latest
docker push 436685327287.dkr.ecr.ap-northeast-1.amazonaws.com/flask-app-dev:latest
```

### 2. Apply with your real image

```bash
terraform apply -var-file=dev.tfvars \
  -var="container_image=436685327287.dkr.ecr.ap-northeast-1.amazonaws.com/flask-app-dev:latest"
```

### 3. Access your app

```bash
terraform output alb_url
# → http://flask-app-dev-alb-877782994.ap-northeast-1.elb.amazonaws.com
```

### 4. View logs

```bash
aws logs tail /ecs/flask-app-dev --follow
```

## Your Flask app must have a /health endpoint

The ALB health check hits `GET /health` and expects HTTP 200.

```python
@app.route("/health")
def health():
    return {"status": "ok"}, 200
```

## Switching environments

```bash
terraform apply -var-file=dev.tfvars
terraform apply -var-file=prod.tfvars
```

## Enable remote state (recommended)

1. Create S3 bucket + DynamoDB table (see state bootstrap example)
2. Uncomment the `backend "s3"` block in `main.tf`
3. Run `terraform init` to migrate state


![alt text](image.png)

