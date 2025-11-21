#!/bin/bash

CONTAINER_ID=$(docker ps --filter "ancestor=localstack/localstack" --format "{{.ID}}" | head -n 1)

if [ -z "$CONTAINER_ID" ]; then
  echo "Error: No running LocalStack container found"
  exit 1
fi

echo "VPCs:"
docker exec -e AWS_ACCESS_KEY_ID=test -e AWS_SECRET_ACCESS_KEY=test -e AWS_DEFAULT_REGION=us-east-1 $CONTAINER_ID \
  aws --endpoint-url=http://localhost:4566 --region=us-east-1 ec2 describe-vpcs \
  --query 'Vpcs[*].[VpcId,CidrBlock,Tags[?Key==`Name`].Value|[0]]' --output table

echo ""
echo "Subnets:"
docker exec -e AWS_ACCESS_KEY_ID=test -e AWS_SECRET_ACCESS_KEY=test -e AWS_DEFAULT_REGION=us-east-1 $CONTAINER_ID \
  aws --endpoint-url=http://localhost:4566 --region=us-east-1 ec2 describe-subnets \
  --query 'Subnets[*].[SubnetId,VpcId,CidrBlock,AvailabilityZone,Tags[?Key==`Name`].Value|[0]]' --output table

echo ""
echo "Internet Gateways:"
docker exec -e AWS_ACCESS_KEY_ID=test -e AWS_SECRET_ACCESS_KEY=test -e AWS_DEFAULT_REGION=us-east-1 $CONTAINER_ID \
  aws --endpoint-url=http://localhost:4566 --region=us-east-1 ec2 describe-internet-gateways \
  --query 'InternetGateways[*].[InternetGatewayId,Tags[?Key==`Name`].Value|[0]]' --output table

echo ""
echo "Route Tables:"
docker exec -e AWS_ACCESS_KEY_ID=test -e AWS_SECRET_ACCESS_KEY=test -e AWS_DEFAULT_REGION=us-east-1 $CONTAINER_ID \
  aws --endpoint-url=http://localhost:4566 --region=us-east-1 ec2 describe-route-tables \
  --query 'RouteTables[*].[RouteTableId,VpcId,Tags[?Key==`Name`].Value|[0]]' --output table

echo ""
echo "EC2 Instances:"
docker exec -e AWS_ACCESS_KEY_ID=test -e AWS_SECRET_ACCESS_KEY=test -e AWS_DEFAULT_REGION=us-east-1 $CONTAINER_ID \
  aws --endpoint-url=http://localhost:4566 --region=us-east-1 ec2 describe-instances \
  --query 'Reservations[*].Instances[*].[InstanceId,InstanceType,State.Name,PublicIpAddress,PrivateIpAddress,Tags[?Key==`Name`].Value|[0]]' --output table

echo ""
echo "Security Groups:"
docker exec -e AWS_ACCESS_KEY_ID=test -e AWS_SECRET_ACCESS_KEY=test -e AWS_DEFAULT_REGION=us-east-1 $CONTAINER_ID \
  aws --endpoint-url=http://localhost:4566 --region=us-east-1 ec2 describe-security-groups \
  --query 'SecurityGroups[*].[GroupId,GroupName,Description,VpcId]' --output table

echo ""
echo "SNS Topics:"
docker exec -e AWS_ACCESS_KEY_ID=test -e AWS_SECRET_ACCESS_KEY=test -e AWS_DEFAULT_REGION=us-east-1 $CONTAINER_ID \
  aws --endpoint-url=http://localhost:4566 --region=us-east-1 sns list-topics --output table

echo ""
echo "CloudWatch Alarms:"
docker exec -e AWS_ACCESS_KEY_ID=test -e AWS_SECRET_ACCESS_KEY=test -e AWS_DEFAULT_REGION=us-east-1 $CONTAINER_ID \
  aws --endpoint-url=http://localhost:4566 --region=us-east-1 cloudwatch describe-alarms \
  --query 'MetricAlarms[*].[AlarmName,MetricName,Threshold,StateValue]' --output table

echo ""
echo "SNS Subscriptions:"
docker exec -e AWS_ACCESS_KEY_ID=test -e AWS_SECRET_ACCESS_KEY=test -e AWS_DEFAULT_REGION=us-east-1 $CONTAINER_ID \
  aws --endpoint-url=http://localhost:4566 --region=us-east-1 sns list-subscriptions --output table

