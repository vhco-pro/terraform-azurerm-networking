mock_provider "azurerm" {
  mock_resource "azurerm_subnet" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/example-rg/providers/Microsoft.Network/virtualNetworks/lz-development-vnet/subnets/lz-development-app-subnet"
    }
  }
  mock_resource "azurerm_network_security_group" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/example-rg/providers/Microsoft.Network/networkSecurityGroups/lz-development-app-nsg"
    }
  }
  mock_resource "azurerm_route_table" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/example-rg/providers/Microsoft.Network/routeTables/lz-development-app-rt"
    }
  }
}

run "network_resources" {
  command = apply

  variables {
    resource_group = {
      id       = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/example-rg"
      name     = "example-rg"
      location = "westeurope"
      tags     = { owner = "example" }
    }
    environment   = "development"
    address_space = ["10.10.0.0/16"]
    custom_tags   = { owner = "example-network" }
    subnets = {
      app = {
        address_prefixes  = ["10.10.1.0/24"]
        service_endpoints = ["Microsoft.Storage"]
        nsg_rules = {
          internal = {
            priority                   = 100
            direction                  = "Inbound"
            access                     = "Allow"
            protocol                   = "Tcp"
            destination_port_range     = "443"
            source_address_prefix      = "10.10.0.0/16"
            destination_address_prefix = "*"
          }
        }
        route_table_routes = {
          internal = { address_prefix = "10.20.0.0/16", next_hop_type = "VnetLocal" }
        }
        delegation = {
          name               = "web-delegation"
          service_delegation = { name = "Microsoft.Web/serverFarms" }
        }
      }
    }
  }

  assert {
    condition     = output.vnet_name == "lz-development-vnet" && output.subnet_names["app"] == "lz-development-app-subnet"
    error_message = "The resource naming convention must be preserved."
  }
  assert {
    condition     = azurerm_virtual_network.main.tags.owner == "example-network" && azurerm_network_security_rule.nsg_rules["app-internal"].destination_port_range == "443"
    error_message = "Custom tags and configured security rules must be propagated."
  }
  assert {
    condition     = azurerm_route.routes["app-internal"].next_hop_type == "VnetLocal" && azurerm_subnet.subnets["app"].delegation[0].service_delegation[0].name == "Microsoft.Web/serverFarms" && azurerm_subnet.subnets["app"].service_endpoint[0].service == "Microsoft.Storage"
    error_message = "The requested route and service delegation must be configured."
  }
  assert {
    condition     = length(azurerm_subnet_network_security_group_association.subnets) == 1 && length(azurerm_subnet_route_table_association.subnets) == 1
    error_message = "The subnet must be linked to the configured security group and route table."
  }
}

run "ddos_validation" {
  command = plan
  variables {
    resource_group = {
      id       = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/example-rg"
      name     = "example-rg"
      location = "westeurope"
      tags     = {}
    }
    environment            = "production"
    address_space          = ["10.20.0.0/16"]
    enable_ddos_protection = true
  }
  expect_failures = [var.ddos_protection_plan_id]
}
