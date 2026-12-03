# OCI VCN & Compute Provisioning with Terraform

Infrastructure as Code (IaC) proof of concept that provisions a complete public network topology and an automated Oracle Linux web server on **Oracle Cloud Infrastructure (OCI)** using **Terraform**.

## Architecture Overview

This project automates the deployment of the following OCI resources:

* **Virtual Cloud Network (`oci_core_vcn`):** Isolated network (`vcn-isv-lab`) configured with CIDR block `10.0.0.0/16` and internal DNS resolution.
* **Internet Gateway (`oci_core_internet_gateway`):** Enables outbound and inbound internet connectivity for the VCN.
* **Public Route Table (`oci_core_route_table`):** Routes default external traffic (`0.0.0.0/0`) directly to the Internet Gateway.
* **Security List (`oci_core_security_list`):** Stateful perimeter firewall allowing inbound TCP traffic on ports **22** (SSH) and **80** (HTTP), plus unrestricted outbound traffic for package updates.
* **Public Subnet (`oci_core_subnet`):** Regional subnet (`10.0.1.0/24`) configured to assign public IPv4 addresses to attached VNICs.
* **Compute Instance (`oci_core_instance`):** Always-Free eligible `VM.Standard.E2.1.Micro` running **Oracle Linux 8**, bootstrapped via **Cloud-Init (`user_data`)** to install Nginx, enable the service, configure `firewalld`, and serve a validation page.

## Repository Structure

```text
├── main.tf          # OCI provider, data sources, VCN networking, and Compute VM
├── variables.tf     # Input declarations (compartment OCID and SSH public key)
├── outputs.tf       # Post-deployment outputs (instance public IP and HTTP URL)
├── .gitignore       # Excludes local state files, provider binaries, and .tfvars
└── README.md        # Architecture documentation and deployment guide