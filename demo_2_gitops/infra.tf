resource "aci_tenant" "myTenant" {
  name = var.tenant_name
}

resource "aci_vrf" "myVrf" {
  parent_dn = aci_tenant.myTenant.id
  name      = var.vrf_name
}

resource "aci_application_profile" "myApp" {
  parent_dn = aci_tenant.myTenant.id
  name      = var.app_name
}

resource "aci_bridge_domain" "myBd" {
  parent_dn = aci_tenant.myTenant.id
  name      = "VLAN${var.vlan_id}_BD"
  relation_to_vrf = {
    vrf_name = aci_vrf.myVrf.name
  }
}

resource "aci_application_epg" "myEpg" {
  parent_dn = aci_application_profile.myApp.id
  name      = "VLAN${var.vlan_id}_EPG"
  relation_to_bridge_domain = {
    bridge_domain_name = aci_bridge_domain.myBd.name
  }
}

resource "aci_subnet" "myBdSubent" {
  for_each  = toset(var.subnet_gws)
  parent_dn = aci_bridge_domain.myBd.id
  ip        = each.value
}
