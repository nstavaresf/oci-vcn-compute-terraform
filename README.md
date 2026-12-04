# OCI VCN & Compute Provisioning with Terraform

Infrastructure as Code (IaC) reference implementation that provisions a public Virtual Cloud Network (VCN) topology and an automated Oracle Linux web server on **Oracle Cloud Infrastructure (OCI)** using **Terraform**.

## Architecture Diagram

```text
                         Internet
                            │
                  ┌─────────▼─────────┐
                  │  Internet Gateway │
                  └─────────┬─────────┘
                            │ (0.0.0.0/0)
                  ┌─────────▼─────────┐
                  │ Public Route Table│
                  └─────────┬─────────┘
                            │
┌───────────────────────────▼───────────────────────────┐
│ VCN: vcn-isv-lab (10.0.0.0/16)                        │
│                                                       │
│  ┌─────────────────────────────────────────────────┐  │
│  │ Public Subnet (10.0.1.0/24)                     │  │
│  │ Security List: Inbound TCP 22 (SSH) & 80 (HTTP) │  │
│  │                                                 │  │
│  │  ┌───────────────────────────────────────────┐  │  │
│  │  │ Compute Instance (VM.Standard.E4.Flex)    │  │  │
│  │  │ OS: Oracle Linux 9                        │  │  │
│  │  │ Bootstrap: Cloud-Init -> Nginx + firewalld│  │  │
│  │  └───────────────────────────────────────────┘  │  │
│  └─────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────┘
```

## Architecture Overview

This project automates the deployment of the following OCI resources:

* **Virtual Cloud Network (`oci_core_vcn`):** Isolated network (`vcn-isv-lab`) configured with CIDR block `10.0.0.0/16` and internal DNS resolution.
* **Internet Gateway (`oci_core_internet_gateway`):** Enables outbound and inbound internet connectivity for the VCN.
* **Public Route Table (`oci_core_route_table`):** Routes default external traffic (`0.0.0.0/0`) directly to the Internet Gateway.
* **Security List (`oci_core_security_list`):** Stateful perimeter firewall allowing inbound TCP traffic on ports **22** (SSH) and **80** (HTTP), plus unrestricted outbound traffic for OS package updates.
* **Public Subnet (`oci_core_subnet`):** Regional subnet (`10.0.1.0/24`) configured to assign public IPv4 addresses to attached VNICs.
* **Compute Instance (`oci_core_instance`):** Flexible compute shape (`VM.Standard.E4.Flex`, 1 OCPU, 2 GB RAM) running **Oracle Linux 9**, bootstrapped via **Cloud-Init (`user_data`)** to install Nginx, enable the service, configure `firewalld`, and serve a validation page.

## Repository Structure

```text
├── main.tf                   # OCI provider, Oracle Linux 9 image lookup, VCN, and Compute VM
├── variables.tf              # Input declarations (compartment OCID, region, and SSH public key)
├── output.tf                 # Post-deployment outputs (instance public IP and HTTP URL)
├── terraform.tfvars.example  # Template for local variable configuration
├── .terraform.lock.hcl       # Provider dependency lock file for reproducible runs
├── .gitignore                # Excludes local state files, provider binaries, and .tfvars
├── schema.yaml               # OCI Resource Manager & Marketplace UI
└── README.md                 # Architecture documentation and deployment guide
```

## Prerequisites

* [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.5.0`
* An active OCI tenancy with an IAM user configured for API key authentication (`~/.oci/config`)
* An SSH key pair (`id_rsa.pub` or `id_ed25519.pub`) for instance access

## Deployment & Usage

1. **Clone the repository and configure local variables:**
   ```bash
   git clone [https://github.com/](https://github.com/)<your-username>/oci-vcn-compute-terraform.git
   cd oci-vcn-compute-terraform
   cp terraform.tfvars.example terraform.tfvars
   ```
   Edit `terraform.tfvars` with your target `compartment_ocid`, `region`, and `ssh_public_key`.

2. **Initialize Terraform and review the execution plan:**
   ```bash
   terraform init
   terraform plan
   ```

3. **Provision the infrastructure:**
   ```bash
   terraform apply
   ```
   Once completed, Terraform outputs `vm_public_ip` and `web_url`. Allow ~2 minutes for Cloud-Init to finish configuring Nginx before accessing `http://<vm_public_ip>`.

4. **Tear down resources to avoid unnecessary usage:**
   ```bash
   terraform destroy
   ```

## Security Practices

* **Zero Hardcoded Secrets:** Tenancy credentials, API private keys (`.pem`), `terraform.tfvars`, and state files (`*.tfstate`) are strictly excluded via `.gitignore`.
* **Least-Privilege Perimeter:** Ingress rules restrict public exposure exclusively to SSH (`22/TCP`) and HTTP (`80/TCP`).