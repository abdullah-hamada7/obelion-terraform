# Terraform Infrastructure with Terragrunt

This directory contains infrastructure code for provisioning AWS resources using Terraform and Terragrunt on LocalStack.

## Context

This infrastructure was developed for a DevOps assessment. Due to AWS account suspension from payment restrictions and inability to create Azure/GCP accounts without a credit card, this implementation uses LocalStack free version for local testing.

## LocalStack Limitations

The free version of LocalStack has limited service support:

**Available services:**

- EC2, VPC, Subnets, Internet Gateway, Route Tables, Security Groups
- SNS, CloudWatch

**Not available:**

- RDS (requires LocalStack Pro subscription)

**Workaround:** The RDS database is represented as a `null_resource` placeholder. For actual database testing, you can run MySQL in a Docker container as shown in the database module output.

## Infrastructure Components

### Networking Module

Located in `modules/networking/`:

- VPC with CIDR 10.0.0.0/16
- Internet Gateway
- 1 Public subnet (10.0.1.0/24) in us-east-1b
- 2 Private subnets (10.0.2.0/24, 10.0.3.0/24) in us-east-1a and us-east-1b
- Route table with internet gateway route for public subnet

### Compute Module

Located in `modules/compute/`:

**Frontend Server:**

- Instance type: m5.large
- Public IP enabled
- Security group allows: SSH (22), HTTP (80), HTTPS (443), port 3001

**Backend Server:**

- Instance type: m5.large
- Public IP enabled
- Security group allows: SSH (22), HTTP (80)

Note: Uses dummy AMI ID `ami-12345` for LocalStack. In production, query for actual Ubuntu AMI.

### Database Module

Located in `modules/database/`:

- Security group allowing MySQL (3306) from backend security group only
- RDS instance configuration commented out (not available in LocalStack free tier)
- `null_resource` placeholder with local MySQL Docker setup instructions

Database configuration:

- Engine: MySQL 8.0
- Database name: obeliondb

### Monitoring Module

Located in `modules/monitoring/`:

**CloudWatch Alarms:**

- Frontend CPU utilization threshold: 50%
- Backend CPU utilization threshold: 50%
- Evaluation: 2 periods of 120 seconds each
- Metric: Average CPU utilization

**Notifications:**

- SNS topic for alerts
- Email subscription endpoint

## Usage

### Start LocalStack

```bash
docker run -d \
  --name localstack \
  -p 4566:4566 \
  -p 4571:4571 \
  -e SERVICES=ec2,rds,iam,sts,s3,sns,cloudwatch \
  localstack/localstack
```

### Deploy Infrastructure

```bash
cd terraform
terragrunt run-all apply
```

Terragrunt will:

1. Generate provider configuration pointing to LocalStack endpoints
2. Create local backend for state files
3. Apply modules in dependency order: networking → compute → database → monitoring

### Verify Resources

```bash
chmod +x show-localstack-resources.sh
./show-localstack-resources.sh
```

This script displays all created resources including VPCs, subnets, EC2 instances, security groups, SNS topics, and CloudWatch alarms.

## Configuration Details

### Provider Configuration

The root `terragrunt.hcl` generates provider configuration with:

- Fake credentials (access_key: "test", secret_key: "test")
- All service endpoints pointing to <http://localhost:4566>
- Credential validation and metadata checks disabled

### State Management

Uses local backend instead of S3 because Terragrunt's S3 backend implementation has issues with LocalStack endpoints.

State files are stored in each module directory as `terraform.tfstate`.

### Module Dependencies

Terragrunt automatically enforces these dependencies:

```
networking → compute → database → monitoring
```

## Monitoring Implementation

The monitoring module uses CloudWatch for CPU utilization tracking:

1. CloudWatch monitors CPUUtilization metric for each EC2 instance
2. Alarm triggers if CPU exceeds 50% for 2 consecutive 2-minute evaluation periods
3. SNS topic receives alarm notification
4. Email subscriber receives notification

## Cleanup

```bash
terragrunt run-all destroy
docker stop localstack
docker rm localstack
```

![image](snapshots/1)
![image](snapshots/2)
![image](snapshots/3)
![image](snapshots/4)

