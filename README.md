# AWS Resource Usage & Cost Awareness Automation

Automated AWS resource usage reporting with cost-optimization visibility and proactive notifications.


## Overview

This project is a shell-based automation that generates a daily AWS resource usage report across multiple services and sends a notification once the report is generated.

The goal is to provide **clear visibility into active and unused AWS resources** so teams can take informed cost-optimization decisions.


## Key Capabilities

- Daily automated AWS resource inventory
- Identification of cost-optimization targets
- Centralized report generation
- Email notification using Amazon SNS
- Designed to run unattended via cron


## AWS Services Covered

- EC2 (Running & Stopped instances)
- EBS (Unattached volumes)
- Elastic IPs (Unused / not associated)
- S3 Buckets
- Lambda Functions
- IAM Users
- Elastic Load Balancers (ALB/NLB)
- RDS Instances


## Cost Optimization Visibility

The script explicitly highlights:
- Stopped EC2 instances
- Unattached EBS volumes
- Unused Elastic IP addresses

These resources are common sources of unnecessary AWS spend.


## Tech Stack

- Bash (Shell Scripting)
- AWS CLI
- Amazon SNS
- Linux
- Cron


## How It Works

1. AWS CLI queries resource metadata from the configured region
2. Output is formatted into a dated report file
3. Report is stored locally for audit and review
4. SNS notification is sent after successful execution



## Project Structure

aws-resource-usage-tracker/
├── scripts/
│ └── aws_resource_tracker.sh
├── reports/
│ ├── aws_resource_report_YYYY-MM-DD.txt
└── README.md



## Prerequisites

- AWS CLI installed and configured
- IAM permissions for:
  - EC2
  - S3
  - IAM
  - Lambda
  - ELB
  - RDS
  - SNS
- Linux or macOS environment


## Execution

Give execute permission:

chmod +x scripts/aws_resource_tracker.sh


Run manually:

./scripts/aws_resource_tracker.sh



## Automation (Cron)

Example cron entry to run daily at 6 PM:

0 18 * * * /path/to/aws_resource_tracker.sh




## Notifications

After report generation, an SNS email notification is sent with the report location.



## Future Enhancements

- Tag-based ownership mapping
- Multi-account support
- Optional automated cleanup with approval flags
- Export reports to S3
- Slack integration


## Author

Zaid Aftab  
DevOps Engineer

