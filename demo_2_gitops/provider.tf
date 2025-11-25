terraform {
  backend "http" {
    address                = "https://10.122.18.123/api/v4/projects/2/terraform/state/tfstate"
    lock_address           = "https://10.122.18.123/api/v4/projects/2/terraform/state/tfstate/lock"
    unlock_address         = "https://10.122.18.123/api/v4/projects/2/terraform/state/tfstate/lock"
    lock_method            = "POST"
    unlock_method          = "DELETE"
    username               = "lab"
    skip_cert_verification = true
  }
}

terraform {
  required_providers {
    aci = {
      source  = "CiscoDevNet/aci"
      version = ">=2.18.0"
    }
  }
}

provider "aci" {
  username   = "admin"
  password   = var.apic_password
  url        = "https://10.122.18.27"
  annotation = ""
}
