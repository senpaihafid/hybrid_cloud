#!/usr/bin/env python3
"""
Wazuh Active Response Script: Block Malicious IP
This script is triggered by Wazuh Manager when an attack is detected on cloud nodes.
It uses an API or local iptables command to block the offending IP.
For the PFE project, this demonstrates cross-environment "Automated Security Orchestration".
"""

import sys
import json
import subprocess
import os
import requests
import datetime

# Log file for Active Response actions
LOG_FILE = "/var/ossec/logs/active-responses.log"

def log_action(message):
    timestamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    with open(LOG_FILE, "a") as f:
        f.write(f"{timestamp} - {message}\n")

def block_ip_iptables(ip):
    """Blocks an IP locally using iptables."""
    try:
        subprocess.run(["iptables", "-I", "INPUT", "-s", ip, "-j", "DROP"], check=True)
        log_action(f"Successfully blocked {ip} via local iptables.")
    except subprocess.CalledProcessError as e:
        log_action(f"Failed to block {ip} via iptables. Error: {e}")

def block_ip_pfsense(ip):
    """(Optional) Calls pfSense API to block an IP on the edge firewall."""
    # Note: Requires a pfSense API package like 'pfsense-api' or FauxAPI to be configured
    pfsense_url = "https://192.168.1.1/api/v1/firewall/alias/entry"
    api_key = os.environ.get("PFSENSE_API_KEY", "your-api-key")
    api_secret = os.environ.get("PFSENSE_API_SECRET", "your-api-secret")
    
    headers = {"Authorization": f"Bearer {api_key}"}
    payload = {
        "alias": "Blocked_IPs_Wazuh",
        "address": ip,
        "detail": "Blocked via Wazuh Active Response"
    }
    
    try:
        response = requests.post(pfsense_url, json=payload, headers=headers, verify=False)
        if response.status_code == 200:
            log_action(f"Successfully pushed {ip} block to pfSense firewall.")
        else:
            log_action(f"Failed to push {ip} to pfSense. Code: {response.status_code}")
    except Exception as e:
        log_action(f"Error communicating with pfSense: {e}")

def main():
    # Wazuh passes JSON alerting data via sys.stdin
    try:
        alert_input = sys.stdin.read()
        alert = json.loads(alert_input)
    except json.JSONDecodeError:
        log_action("Error decoding JSON from Wazuh alert")
        sys.exit(1)

    # Extract the source IP from the alert
    # The structure depends on the rule, but usually it's under data.srcip or similar
    parameters = alert.get("parameters", {})
    alert_data = parameters.get("alert", {})
    source_ip = alert_data.get("data", {}).get("srcip")

    if not source_ip:
        log_action("No source IP found in the alert data. Aborting.")
        sys.exit(0)

    command = parameters.get("command")
    
    if command == "add":
        log_action(f"Received block command for IP: {source_ip}")
        # Defaulting to local iptables block for the Ubuntu Server
        block_ip_iptables(source_ip)
        
        # Uncomment to enable pfSense integration
        # block_ip_pfsense(source_ip)
        
    elif command == "delete":
        # Usually Wazuh sends a 'delete' command after a timeout to unblock
        log_action(f"Received unblock command for IP: {source_ip}. Unblocking logic goes here.")
        try:
            subprocess.run(["iptables", "-D", "INPUT", "-s", source_ip, "-j", "DROP"], check=True)
        except subprocess.CalledProcessError as e:
            log_action(f"Failed to unblock {source_ip} via iptables.")

if __name__ == "__main__":
    main()
