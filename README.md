# Next-Gen Hybrid Cloud Architecture: SD-WAN Integration & Automated Zero-Trust Security Orchestration

This repository contains the Infrastructure as Code (IaC) and Automation scripts for my Final Year Project (PFE). 

The project aims to build a highly resilient, scalable, and secure hybrid cloud infrastructure bridging an on-premise virtualized environment with a public cloud provider through a Software-Defined Wide Area Network (SD-WAN). At its core, the project adopts a "Security by Design" approach, implementing a Zero Trust architecture and an automated Security Information and Event Management (SIEM) system.

## Project Structure

*   **`terraform/`**: Infrastructure as Code scripts to provision AWS resources (VPC, Subnets, VPN Gateway) and configure WireGuard SD-WAN tunnels.
*   **`ansible/`**: Configuration management to set up the on-premise server (KVM/QEMU, Docker) and deploy security agents (Wazuh).
*   **`docker/`**: Docker Compose files to spin up the central SIEM (Wazuh Manager) on-premise.
*   **`scripts/`**: Automation scripts, including the Python script (`block_ip.py`) used by Wazuh Active Response to block malicious IPs upon intrusion detection.

## Prerequisites

*   **Terraform** (~> 5.0)
*   **Ansible** (>= 2.15)
*   **AWS CLI** configured with proper IAM credentials
*   Ubuntu Server (On-Premise)

## Architecture Highlights
- **Hybrid Cloud:** AWS VPC interconnected with an On-Premise Ubuntu Server.
- **SD-WAN:** Encrypted tunnels using WireGuard.
- **Virtualization:** Local KVM/QEMU hosting Windows Server 2022.
- **Security Orchestration (SIEM):** Wazuh with automated threat blocking via `iptables` / pfSense.

*Designed with 💻 and 🔒 for PFE 2026/2027 by senpai7afid.*
