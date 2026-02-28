

# We strongly recommend using the required_providers block to set the
# Azure Provider source and version being used
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>4.62.0"
    }
  }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {}
  tenant_id = "594a0721-e458-40cc-98d9-edb9135f9148"
}

# Aliased provider - explicitly targets your test subscription
provider "azurerm" {
  alias           = "CloudDevinsights"
  features {}
  tenant_id       = "594a0721-e458-40cc-98d9-edb9135f9148"
  subscription_id = "6baeb535-5ac9-402f-83c4-4aed96077df6"  # test subscription ID
}

### DEFINITIONS
module "inherit_resource_group_tags_modify" {
  source              = "..//modules/definition"
  policy_name         = "inherit_resource_group_tags_modify"
  display_name        = "Resources should inherit Resource Group Tags and Values with Modify Remediation"
  policy_category     = "Tags"
  policy_mode         = "Indexed"
  management_group_id = data.azurerm_management_group.platform_ccoe.id
}

module "require_resource_group_tags" {
  source              = "..//modules/definition"
  policy_name         = "require_resource_group_tags"
  display_name        = "ResourceGroups require specific tags to be present"
  policy_category     = "Tags"
  policy_mode         = "Indexed"
  management_group_id = data.azurerm_management_group.platform_ccoe.id
}

### INITIATIVE
module "resource_group_tags" {
  source                  = "..//modules/initiative"
  initiative_name         = "resource_group_tags"
  initiative_display_name = "[Tags]: Require & Inherit ResourceGroup Tags"
  initiative_description  = "Ensures ResourceGroup tags are inherited by its resources"
  initiative_category     = "Tags"
  management_group_id     = data.azurerm_management_group.platform_ccoe.id
  duplicate_members       = true  # this must be 'true' for the module to handle duplicate defs
  merge_parameters        = false # this must be 'false' for each occurance to have unique params and references

  # include the same policy as many time as needed
  # NOTE: be cautious when changing the position of members as these reflect the index numbers used in 'assignment_parameters' below
  member_definitions = [
    module.inherit_resource_group_tags_modify.definition,
    module.inherit_resource_group_tags_modify.definition,
    module.inherit_resource_group_tags_modify.definition,
    module.inherit_resource_group_tags_modify.definition,
    module.require_resource_group_tags.definition,
    module.require_resource_group_tags.definition,
    module.require_resource_group_tags.definition,
    module.require_resource_group_tags.definition,
  ]
}

### ASSIGNMENT
module "resource_group_tags_assignment" {
  source              = "..//modules/set_assignment"
  initiative          = module.resource_group_tags.initiative
  assignment_scope    = data.azurerm_management_group.platform_ccoe.id
  assignment_location = "australiaeast"

  # resource remediation options
  re_evaluate_compliance = var.re_evaluate_compliance
  skip_remediation       = var.skip_remediation
  skip_role_assignment   = var.skip_role_assignment

  assignment_parameters = {
    tagName_0_inherit_resource_group_tags_modify = "platform"
    tagName_1_inherit_resource_group_tags_modify = "applicationid"
    tagName_2_inherit_resource_group_tags_modify = "ProductCode"
    tagName_3_inherit_resource_group_tags_modify = "Environment"
    tagName_4_require_resource_group_tags        = "platform"
    effect_4_require_resource_group_tags         = "Deny"
    tagName_5_require_resource_group_tags        = "applicationid"
    effect_5_require_resource_group_tags         = "Deny"
    tagName_6_require_resource_group_tags        = "ProductCode"
    effect_6_require_resource_group_tags         = "Deny"
    tagName_7_require_resource_group_tags        = "Environment"
    effect_7_require_resource_group_tags         = "Deny"
  }

  non_compliance_messages = module.resource_group_tags.non_compliance_messages
}


resource "azurerm_resource_group" "example" {
  provider = azurerm.CloudDevinsights
  name     = "abc-test-tag-rg"
  location = "australiaeast"
}
