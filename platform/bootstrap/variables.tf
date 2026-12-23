variable "subscription_id" { type = string }
variable "location" {
  type    = string
  default = "canadaeast"
}
variable "resource_group_name" {
  type    = string
  default = "rg-ai-labs-bootstrap"
}
variable "github_repo" {
  type    = string
  default = "rameshagowda/ai-platform-labs"
}
variable "github_environments" {
  type    = list(string)
  default = ["platform", "domain"] # protect "platform" with a required reviewer in GitHub
}
variable "grant_github_owner" {
  type    = bool
  default = true
}
