#!/bin/bash

###########################################
# Author: Zaid Aftab
# Version: v4
# Description: AWS Resource Usage & Cost Awareness Report
###########################################

# ---------- VARIABLES ----------
export AWS_DEFAULT_REGION="us-east-1"

DATE=$(date +"%Y-%m-%d")
REPORT_DIR="$HOME/Desktop/DevOps/aws-resource-usage-tracker/reports "
REPORT_FILE="$REPORT_DIR/aws_resource_report_$DATE.txt"

SNS_TOPIC_ARN="arn:aws:sns:us-east-1:214572253210:aws-resource-report"

# ---------- SETUP ----------
mkdir -p "$REPORT_DIR"

# ---------- REPORT HEADER ----------
echo "AWS RESOURCE USAGE REPORT" > "$REPORT_FILE"
echo "Date: $(date)" >> "$REPORT_FILE"
echo "Region: $AWS_DEFAULT_REGION" >> "$REPORT_FILE"
echo "----------------------------------------" >> "$REPORT_FILE"

# ---------- S3 ----------
echo -e "\nS3 Buckets:" >> "$REPORT_FILE"
aws s3 ls >> "$REPORT_FILE"

# ---------- EC2 ----------
echo -e "\nRunning EC2 Instances:" >> "$REPORT_FILE"
aws ec2 describe-instances \
--filters "Name=instance-state-name,Values=running" \
--query "Reservations[].Instances[].InstanceId" \
--output table >> "$REPORT_FILE"

echo -e "\nStopped EC2 Instances (Cost Optimization Target):" >> "$REPORT_FILE"
aws ec2 describe-instances \
--filters "Name=instance-state-name,Values=stopped" \
--query "Reservations[].Instances[].InstanceId" \
--output table >> "$REPORT_FILE"

# ---------- EBS ----------
echo -e "\nUnused EBS Volumes (Not Attached):" >> "$REPORT_FILE"
aws ec2 describe-volumes \
--filters "Name=status,Values=available" \
--query "Volumes[].VolumeId" \
--output table >> "$REPORT_FILE"

# ---------- Lambda ----------
echo -e "\nLambda Functions:" >> "$REPORT_FILE"
aws lambda list-functions \
--query "Functions[].FunctionName" \
--output table >> "$REPORT_FILE"

# ---------- IAM ----------
echo -e "\nIAM Users:" >> "$REPORT_FILE"
aws iam list-users \
--query "Users[].UserName" \
--output table >> "$REPORT_FILE"

# ---------- ELB ----------
echo -e "\nElastic Load Balancers:" >> "$REPORT_FILE"
aws elbv2 describe-load-balancers \
--query "LoadBalancers[].LoadBalancerName" \
--output table >> "$REPORT_FILE"

# ---------- RDS ----------
echo -e "\nRDS Instances:" >> "$REPORT_FILE"
aws rds describe-db-instances \
--query "DBInstances[].DBInstanceIdentifier" \
--output table >> "$REPORT_FILE"

# ---------- UNUSED ELASTIC IPs ----------
echo -e "\nUnused Elastic IPs (Not Associated):" >> "$REPORT_FILE"

UNUSED_EIPS=$(aws ec2 describe-addresses \
--query "Addresses[?AssociationId==null].PublicIp" \
--output text)

if [ -z "$UNUSED_EIPS" ]; then
  echo "No unused Elastic IPs found." >> "$REPORT_FILE"
else
  for ip in $UNUSED_EIPS; do
    echo "$ip" >> "$REPORT_FILE"
  done
fi


# ---------- SNS NOTIFICATION ----------
if aws sns publish \
--topic-arn "$SNS_TOPIC_ARN" \
--subject "Daily AWS Resource Usage Report - $DATE" \
--message "AWS resource usage report has been generated successfully.

Report location:
$REPORT_FILE"
then
  echo "SNS notification sent successfully."
else
  echo "SNS notification failed. Please check AWS CLI configuration."
fi

echo "Report generated successfully at $REPORT_FILE"

