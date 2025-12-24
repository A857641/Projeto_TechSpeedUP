output "public_ip" {
  description = "Public IP of the IIS VM"
  value       = azurerm_public_ip.pip.ip_address
}
