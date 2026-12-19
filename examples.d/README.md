# Examples

This directory contains various examples demonstrating how to use the Azure Networking Terraform module.

## Available Examples

### [Simple](./simple)
A basic networking setup with:
- 2 subnets
- Minimal NSG rules
- No route tables
- Good for development/testing environments

### [Complete](./complete)
A three-tier architecture with:
- Web, App, and Data subnets
- Comprehensive NSG rules for each tier
- Route tables routing through firewall/NVA
- Service endpoints
- Proper network segmentation

### [With Delegation](./with-delegation)
Examples of subnet delegation for Azure managed services:
- Azure SQL Managed Instance
- Azure Container Instances (ACI)
- App Service VNet Integration
- Required NSG rules for delegated subnets

### [Kubernetes](./kubernetes)
Starter network for Kubernetes clusters:
- Single subnet optimized for K8s
- Pre-configured NSG rules for:
  - Kubernetes API Server (6443)
  - HTTP/HTTPS ingress (80/443)
  - Kubelet, NodePorts, SSH
- Service endpoints for ACR, Storage, Key Vault
- Works with AKS or self-managed Kubernetes
- Large address space (10.224.0.0/12) for pods/services
- **Perfect for getting started quickly!**

## Usage

Each example directory contains:
- `main.tf` - Main configuration
- `outputs.tf` - Output definitions
- `providers.tf` - Provider configuration
- `README.md` - Specific example documentation

To use any example:

1. Navigate to the example directory:
   ```bash
   cd examples.d/simple
   ```

2. Set `TF_VAR_subscription_id` to your Azure subscription ID. The resource group module is already pinned.

3. Initialize and apply:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

## Notes

- All examples use the public pinned resource group module.
- Adjust IP ranges, rules, and configurations as needed for your use case
- Examples use placeholder values - replace with your actual values before applying
