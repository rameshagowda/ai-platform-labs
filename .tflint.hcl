# tflint: `tflint --init` then `tflint --recursive`
config {
  call_module_type = "local"
}

plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

# Azure-specific rules (invalid SKUs, regions, etc.). Version pinned; bump via PR.
plugin "azurerm" {
  enabled = true
  version = "0.33.0"
  source  = "github.com/terraform-linters/tflint-ruleset-azurerm"
}

rule "terraform_documented_variables" { enabled = true }
rule "terraform_documented_outputs" { enabled = true }
rule "terraform_naming_convention" { enabled = true }
rule "terraform_standard_module_structure" { enabled = true }
