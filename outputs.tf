resource "azurerm_resource_group" "rg" {
  name     = "rg-fortigate"
  location = "ukwest"
}

resource "azurerm_virtual_network" "vnet" {
  name                = "fortigate-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "subnet" {
  name                 = "fortigate-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "pip" {
  name                = "fortigate-pip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "nic" {
  name                = "fortigate-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }
}

resource "azurerm_linux_virtual_machine" "fortigate" {
  name                = "FortiGate-VM04"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = var.vm_size
  admin_username      = "azureuser"
  admin_password      = "ChangeMe123!#"

  network_interface_ids = [azurerm_network_interface.nic.id]

  source_image_reference {
    publisher = var.publisher
    offer     = var.fgtoffer
    sku       = var.fgtsku[var.arch][var.license_type]
    version   = "latest"
  }

   plan {
    name      = var.fgtsku[var.arch][var.license_type]
    publisher = var.publisher
    product   = var.fgtoffer
  }

  os_disk {
    name                 = "fortigate-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  disable_password_authentication = false

   # Custom data to configure FortiManager if enabled
  custom_data = var.fortimanager == "yes" ? <<-EOT
    config system central-management
      set type fortimanager
      set fmg ${var.fortimanager_ip}
      set serial-number ${var.fortimanager_serial}
    end

    config system interface
      edit port1
        append allowaccess fgfm
      end
      edit port2
        append allowaccess fgfm
      end
    end
  EOT : ""
}