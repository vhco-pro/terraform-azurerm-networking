# Example: Network with subnet delegation for managed services

# Create the Resource Group first
module "resource_group" {
  source = "git::https://github.com/vhco-pro/terraform-azurerm-resource-group.git?ref=v0.1.0"

  project     = "delegated-network"
  environment = "production"
  location    = "westeurope"
  repo_name   = "terraform-azurerm-networking"
  repo_path   = "github.com/vhco-pro/terraform-azurerm-networking"
  contact     = "team@example.com"
}

# Network with delegated subnets for various Azure services
module "networking" {
  source = "../../"

  resource_group = module.resource_group
  environment    = "production"
  address_space  = ["10.2.0.0/16"]

  subnets = {
    # Subnet for Azure SQL Managed Instance
    sql-mi = {
      address_prefixes  = ["10.2.1.0/24"]
      service_endpoints = ["Microsoft.Sql"]

      delegation = {
        name = "sql-mi-delegation"
        service_delegation = {
          name = "Microsoft.Sql/managedInstances"
          actions = [
            "Microsoft.Network/virtualNetworks/subnets/join/action",
            "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action",
            "Microsoft.Network/virtualNetworks/subnets/unprepareNetworkPolicies/action"
          ]
        }
      }

      nsg_rules = {
        # Azure SQL Managed Instance provisions its service-managed rules.
      }
    }

    # Subnet for Azure Container Instances
    aci = {
      address_prefixes = ["10.2.2.0/24"]

      delegation = {
        name = "aci-delegation"
        service_delegation = {
          name = "Microsoft.ContainerInstance/containerGroups"
          actions = [
            "Microsoft.Network/virtualNetworks/subnets/action"
          ]
        }
      }
    }

    # Subnet for App Service Integration
    app-service = {
      address_prefixes  = ["10.2.3.0/24"]
      service_endpoints = ["Microsoft.Storage", "Microsoft.Sql"]

      delegation = {
        name = "app-service-delegation"
        service_delegation = {
          name = "Microsoft.Web/serverFarms"
          actions = [
            "Microsoft.Network/virtualNetworks/subnets/action"
          ]
        }
      }

      nsg_rules = {
        allow_https_outbound = {
          priority                   = 100
          direction                  = "Outbound"
          access                     = "Allow"
          protocol                   = "Tcp"
          source_port_range          = "*"
          destination_port_range     = "443"
          source_address_prefix      = "*"
          destination_address_prefix = "AzureCloud"
        }
      }
    }
  }

  # Add delegation-specific tags
  custom_tags = {
    has-delegations = "true"
  }
}
