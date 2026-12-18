# ADR 0001: AWS network and NAT instance

## Context
AWS Learner Lab has budget and IAM restrictions. The assigned VPC CIDR is 10.103.0.0/16.

## Decision
Use Terraform for a public /24 subnet with a k3s server and a private /24 subnet with a worker. The public server also provides NAT using IP forwarding and iptables. Use the existing LabInstanceProfile and SSM for administration instead of opening SSH. The security group permits web ingress on 80/443 and internal node traffic.

## Alternatives
A managed NAT gateway would reduce maintenance but adds hourly and traffic costs. An all-public network would simplify networking but exposes the worker unnecessarily.

## Consequences
The worker has no public IP. The NAT/server is a single point of failure; the shared security group is broader than a production least-privilege design. Terraform state must remain private. Evidence: infra/main.tf and infra/compute.tf; VPC and two Ready nodes observed in the lab.
