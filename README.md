## Architecture

<p align="center">
  <img src="architecture.png" alt="Architecture View" width="500" />
</p>

## Prerequisites

- Git, Docker components, Terraform 1.11 or later, AWS CLI v2, kubectl, Helm 3 and jq

## Rehearsal on the AWS Emulator

## Deploy

## Pipeline

## Teardown

- kubectl delete -f k8s/ingress.yaml, then wait until the ALB is gone from the EC2 console.

- helm uninstall kps -n monitoring, helm uninstall onlineboutique -n online-boutique and helm uninstall aws-load-balancer-controller -n kube-system.

- terraform destroy.

# Bonus
