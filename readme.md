EC2 Monitoring Stack with Prometheus, Grafana & Loki
Overview:
This project sets up an AWS EC2 instance running a monitoring stack to track system metrics and logs, with dashboards for visualization.
Architecture
Copy code

AWS EC2 (t2.micro)
├── Node Exporter → Metrics (CPU, Memory, Disk, Network)
├── Prometheus → Collects metrics
├── Loki → Collects logs
├── Promtail → Ships logs to Loki
└── Grafana → Dashboards & visualization
Features
Real-time metrics: CPU, memory, disk, network
Centralized logging via Loki
Interactive dashboards in Grafana
Alerts configuration ready
Stack & Ports
Service
Port
Description
SSH
22
Remote login
Grafana
3000
Dashboard UI
Prometheus
9090
Metrics collection
Node Exporter
9100
System metrics
Loki
3100
Log aggregation
Terraform Deployment
Configure variables:
Copy code
Hcl
variable "ami_id" {}
variable "instance_type" {}
variable "key_name" {}
Apply Terraform:
Copy code
Bash
terraform init
terraform apply
Terraform provisions:
Security group
EC2 instance
User-data script to deploy Docker containers for the monitoring stack
Access
Grafana → http://<EC2_PUBLIC_IP>:3000
Prometheus → http://<EC2_PUBLIC_IP>:9090
Node Exporter → http://<EC2_PUBLIC_IP>:9100
Loki → http://<EC2_PUBLIC_IP>:3100
Notes
Use your own IP in the security group for ingress.
Docker containers run with host networking to simplify service connectivity.
Promtail reads /var/log to ship system logs to Loki.
Grafana dashboards can be exported/imported as JSON for reuse.


How to get started:
1. Terraform init - initiallise that backend
2. Terraform validate - check syntax is correct
3. Terraform plan - Check ato assertain resources are ec2
4. Terraform output - this will render the ec2 public IP addres that youll use to ssh int the ec2
5. ssh -i monitoring-key.pem ec2-user@<EC2_PUBLIC_IP>
6. docker ps once inside the EC2 you should see : grafana, prometheus, node-exporter, loki-promtail
7. acces grafana over this url <hhtp://<EC2_PUBLIC_IP>3000>
