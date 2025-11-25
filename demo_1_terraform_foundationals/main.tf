terraform {
  required_providers {
    aci = {
      source  = "CiscoDevNet/aci"
      version = ">=2.18.0"
    }
    mso = {
      source  = "CiscoDevNet/mso"
      version = "1.6.0"
    }
  }
}

provider "aci" {
  username   = "admin"
  password   = var.apic_password
  url        = "https://10.122.18.27"
  annotation = ""
}

provider "mso" {
  username = "admin"
  password = var.apic_password
  url      = "https://10.122.18.28"
}

data "aci_tenant" "myTenant" {
  name = var.tenant_name
}

data "aci_vrf" "myVrf" {
  parent_dn = data.aci_tenant.myTenant.id
  name      = var.vrf_name
}

resource "aci_application_profile" "myApp" {
  parent_dn = data.aci_tenant.myTenant.id
  name      = var.app_name
}

resource "aci_bridge_domain" "myBd" {
  parent_dn = data.aci_tenant.myTenant.id
  name      = "VLAN${var.vlan_id}_BD"
  relation_to_vrf = {
    vrf_name = data.aci_vrf.myVrf.name
  }
}

resource "aci_application_epg" "myEpg" {
  parent_dn = aci_application_profile.myApp.id
  name      = "VLAN${var.vlan_id}_EPG"
  relation_to_bridge_domain = {
    bridge_domain_name = aci_bridge_domain.myBd.name
  }
}

resource "aci_epg_to_static_path" "mySps" {
  for_each           = toset(var.interface_ids)
  application_epg_dn = aci_application_epg.myEpg.id
  tdn                = "topology/pod-1/paths-101/pathep-[${each.value}]"
  encap              = "vlan-${var.vlan_id}"
}