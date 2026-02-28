data "azurerm_management_group" "platform_ccoe" {
  name = "identity"
}

output "display_name" {
  value = data.azurerm_management_group.platform_ccoe.display_name
}