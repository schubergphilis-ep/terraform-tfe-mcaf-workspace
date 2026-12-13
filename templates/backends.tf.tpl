# This file is managed by Terraform.

terraform {
  cloud {
%{ if hostname != null ~}
    hostname     = "${hostname}"
%{ endif ~}
    organization = "${organization}"

    workspaces {
      name = "${workspace}"
    }
  }
}
