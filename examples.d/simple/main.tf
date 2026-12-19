variable "network_owner" {
  type        = string
  description = "Owner tag for the network resources."
  default     = "example-team"
}

# Example: Simple networking setup with basic subnets

# Create the Resource Group first
module "resource_group" {
  source = "git::https://github.com/vhco-pro/terraform-azurerm-resource-group.git?ref=v0.1.0"

  project     = "simple-network"
  environment = "production"
  location    = "westeurope"
  repo_name   = "terraform-azurerm-networking"
  repo_path   = "github.com/vhco-pro/terraform-azurerm-networking"
  contact     = "team@example.com"
}

# Create a simple network with basic subnets
module "networking" {
  source = "../../"

  resource_group = module.resource_group
  environment    = module.resource_group.environment
  address_space  = ["10.1.0.0/16"]

  subnets = {
    # Simple subnet with minimal configuration
    default = {
      address_prefixes = ["10.1.1.0/24"]

      nsg_rules = {
        allow_ssh = {
          priority                   = 100
          direction                  = "Inbound"
          access                     = "Allow"
          protocol                   = "Tcp"
          source_port_range          = "*"
          destination_port_range     = "22"
          source_address_prefix      = "10.0.0.0/8" # Internal only
          destination_address_prefix = "*"
        }
      }
    }

    # Subnet without any NSG rules (empty NSG will be created)
    management = {
      address_prefixes = ["10.1.2.0/24"]
    }
  }

  custom_tags = { owner = var.network_owner }
}
