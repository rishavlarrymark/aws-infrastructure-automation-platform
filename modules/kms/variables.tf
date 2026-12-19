# --------------------
# APPLICATION NAME
# --------------------

variable "name" {
  description = "Application and environment name"
  type        = string
}


# RESOURCE TAGS

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}