[Interface]
# Private IP of the AWS VPN Gateway in the WireGuard subnet
Address = 10.200.0.1/24
ListenPort = 51820
PrivateKey = ${aws_private_key}

# PostUp / PostDown rules for forwarding traffic between eth0 and wg0
PostUp = iptables -A FORWARD -i %i -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE

[Peer]
# The On-Premise Ubuntu Server
PublicKey = ${home_public_key}
AllowedIPs = 10.200.0.2/32, 192.168.1.0/24 # Assuming Home Subnet is 192.168.1.0/24
Endpoint = ${duckdns_domain}:51820
PersistentKeepalive = 25
