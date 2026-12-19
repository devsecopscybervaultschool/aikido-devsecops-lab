resource "azurerm_resource_group" "app" {
  name     = "rg-aikido-lab-app"
  location = "eastus"
}

# LAB FLAW: SSH open to the whole internet
resource "azurerm_network_security_group" "app" {
  name                = "nsg-aikido-lab"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name

  security_rule {
    name                       = "allow-ssh-any"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "10.0.0.0/8"
    destination_address_prefix = "*"
  }
}

# LAB FLAW: public blobs allowed, open network access
resource "azurerm_storage_account" "app" {
  name                            = "staikidolabapp01"
  resource_group_name             = azurerm_resource_group.app.name
  location                        = azurerm_resource_group.app.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = true
}

# LAB FLAW: no purge protection, open network
resource "azurerm_key_vault" "app" {
  name                       = "kv-aikido-lab-01"
  location                   = azurerm_resource_group.app.location
  resource_group_name        = azurerm_resource_group.app.name
  tenant_id                  = "00000000-0000-0000-0000-000000000000"
  sku_name                   = "standard"
  purge_protection_enabled   = false
  public_network_access_enabled = true
}