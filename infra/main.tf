data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

data "oci_core_images" "ubuntu" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "24.04"
  shape                    = "VM.Standard.A1.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

resource "oci_core_vcn" "awg" {
  compartment_id = var.compartment_ocid
  display_name   = "awg-free-vcn"
  cidr_blocks    = ["10.20.0.0/16"]
  dns_label      = "awgfree"
}

resource "oci_core_internet_gateway" "awg" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.awg.id
  display_name   = "awg-free-igw"
  enabled        = true
}

resource "oci_core_route_table" "awg" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.awg.id
  display_name   = "awg-free-route-table"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.awg.id
  }
}

resource "oci_core_security_list" "awg" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.awg.id
  display_name   = "awg-free-security-list"

  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
  }

  ingress_security_rules {
    protocol    = "6"
    source      = var.ssh_ingress_cidr
    description = "SSH"

    tcp_options {
      min = 22
      max = 22
    }
  }

  ingress_security_rules {
    protocol    = "17"
    source      = "0.0.0.0/0"
    description = "AmneziaWG"

    udp_options {
      min = 443
      max = 443
    }
  }
}

resource "oci_core_subnet" "awg" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.awg.id
  display_name               = "awg-free-public-subnet"
  cidr_block                 = "10.20.1.0/24"
  route_table_id             = oci_core_route_table.awg.id
  security_list_ids          = [oci_core_security_list.awg.id]
  prohibit_public_ip_on_vnic = false
  dns_label                  = "public"
}

resource "oci_core_instance" "awg" {
  compartment_id      = var.compartment_ocid
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[var.availability_domain_number - 1].name
  display_name        = "awg-free-server"
  shape               = "VM.Standard.A1.Flex"

  shape_config {
    ocpus         = 1
    memory_in_gbs = 6
  }

  source_details {
    source_type             = "image"
    source_id               = data.oci_core_images.ubuntu.images[0].id
    boot_volume_size_in_gbs = 50
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.awg.id
    assign_public_ip = true
    hostname_label   = "awgserver"
  }

  metadata = {
    ssh_authorized_keys = var.ssh_public_key
    user_data           = base64encode(file("${path.module}/cloud-init.yaml"))
  }

  freeform_tags = {
    Project = "awg-free"
    Managed = "terraform"
  }
}

data "oci_core_vnic_attachments" "awg" {
  compartment_id = var.compartment_ocid
  instance_id    = oci_core_instance.awg.id
}

data "oci_core_vnic" "awg" {
  vnic_id = data.oci_core_vnic_attachments.awg.vnic_attachments[0].vnic_id
}

output "public_ip" {
  value       = data.oci_core_vnic.awg.public_ip_address
  description = "Public IPv4 of the AWG server"
}

output "ssh_command" {
  value = "ssh ubuntu@${data.oci_core_vnic.awg.public_ip_address}"
}
