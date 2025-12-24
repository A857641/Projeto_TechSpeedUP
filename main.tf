resource "azurerm_resource_group" "rg" {
  name     = "rg-tsu-iis-gabriel"
  location = var.location
  tags     = local.global_tags
}

resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-iis-gabriel"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.0.0.0/16"]
  tags                = local.global_tags
}

resource "azurerm_subnet" "subnet" {
  name                 = "subnet-iis-gabriel"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "pip" {
  name                = "pip-iis-gabriel"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Dynamic"
  tags                = local.global_tags
}

resource "azurerm_network_interface" "nic" {
  name                = "nic-iis-gabriel"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.global_tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }
}

# NSG
resource "azurerm_network_security_group" "vm_nsg" {
  name                = "nsg-iis"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.global_tags
}

# Regra única para HTTP e RDP
resource "azurerm_network_security_rule" "allow_web_rdp" {
  name                        = "allow-web-rdp"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_ranges     = ["80", "3389"] # HTTP, RDP, WinRM("5985", "5986)
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.vm_nsg.name
}

# Associação do NSG à NIC da VM
resource "azurerm_network_interface_security_group_association" "vm_nsg_assoc" {
  network_interface_id      = azurerm_network_interface.nic.id
  network_security_group_id = azurerm_network_security_group.vm_nsg.id
}

resource "azurerm_windows_virtual_machine" "vm" {
  name                  = "vm-iis-gabriel"
  resource_group_name   = azurerm_resource_group.rg.name
  location              = azurerm_resource_group.rg.location
  size                  = var.vm_size
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  network_interface_ids = [azurerm_network_interface.nic.id]
  license_type          = "Windows_Server"

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-Datacenter"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  provision_vm_agent = true
  tags               = local.global_tags
}

# VM Extension para instalar IIS e criar site, diretorio virtual e pool
resource "azurerm_virtual_machine_extension" "iis_extension" {
  name                 = "configure-vm-iis-1"
  virtual_machine_id   = azurerm_windows_virtual_machine.vm.id
  publisher            = "Microsoft.Compute"
  type                 = "CustomScriptExtension"
  type_handler_version = "1.10"
  tags                 = local.global_tags

  settings = <<SETTINGS
{
  "fileUris": ["https://raw.githubusercontent.com/gabrielpass/repos-iis/main/configure-iis.ps1"],
  "commandToExecute": "powershell -ExecutionPolicy Unrestricted -File configure-iis.ps1"
}
SETTINGS
}






