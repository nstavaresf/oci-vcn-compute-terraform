terraform {
  required_providers {
    oci = {
      source = "oracle/oci"
    }
  }
}

provider "oci" {}

data "oci_identity_availability_domains" "ads" {
  compartment_id = var.compartment_ocid
}

data "oci_core_images" "ol9" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Oracle Linux"
  operating_system_version = "9"
  shape                    = "VM.Standard.E4.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

resource "oci_core_vcn" "lab_vcn" {
  cidr_block     = "10.0.0.0/16"
  compartment_id = var.compartment_ocid
  display_name   = "vcn-isv-lab"
  dns_label      = "ivslabvcn"
}

resource "oci_core_internet_gateway" "lab_igw" {
  compartment_id = var.compartment_ocid
  display_name   = "igw-isv-lab"
  enabled        = true
  vcn_id         = oci_core_vcn.lab_vcn.id
}

resource "oci_core_route_table" "lab_rt" {
  compartment_id = var.compartment_ocid
  display_name   = "rt-public-isv-lab"
  vcn_id         = oci_core_vcn.lab_vcn.id

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.lab_igw.id
  }
}

resource "oci_core_security_list" "lab_sl" {
  compartment_id = var.compartment_ocid
  display_name   = "sl-public-isv-lab"
  vcn_id         = oci_core_vcn.lab_vcn.id

  egress_security_rules {
    protocol         = "all"
    destination      = "0.0.0.0/0"
    destination_type = "all"
  }

  ingress_security_rules {
    protocol = "6"
    source   = "0.0.0.0/0"
    tcp_options {
      max = 22
      min = 22
    }
  }


  ingress_security_rules {
    protocol = "6"
    source   = "0.0.0.0/0"
    tcp_options {
      max = 80
      min = 80
    }
  }
}

resource "oci_core_subnet" "lab_subnet" {
  cidr_block                 = "10.0.1.0/24"
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.lab_vcn.id
  display_name               = "subnet-public-isv-lab"
  dns_label                  = "pubsubnet"
  route_table_id             = oci_core_route_table.lab_rt.id
  security_list_ids          = [oci_core_security_list.lab_sl.id]
  prohibit_public_ip_on_vnic = false
}

resource "oci_core_instance" "lab_vm" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.compartment_ocid
  display_name        = "vm-nginx-isv-lab"
  shape               = "VM.Standard.E4.Flex"

  shape_config {
    ocpus         = 1
    memory_in_gbs = 2
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.lab_subnet.id
    assign_public_ip = true
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ol9.images[0].id
  }

  metadata = {
    ssh_authorized_keys = var.ssh_public_key
    user_data = base64encode(<<-EOF
      #!/bin/bash
      dnf install -y nginx
      systemctl enable --now nginx
      firewall-offline-cmd --add-service=http
      systemctl restart firewalld
      echo "<h1>OCI ISV Environment - Provisioned via Terraform</h1>" > /usr/share/nginx/html/index.html
    EOF
    )
  }
}