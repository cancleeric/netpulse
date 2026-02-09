# NetPulse 🫀

**Layered network resilience toolkit for always-on Linux hosts.**

NetPulse keeps your services online by monitoring and self-healing network connectivity at every layer — from WiFi association (L2) to ARP (L3) to DNS and TCP. Designed for headless machines on flaky WiFi where downtime is unacceptable.

## Architecture

Three-layer defense — fast fix first, escalate only if needed:

| Layer | Component | Interval | Scope |
|-------|-----------|----------|-------|
| L2/L3 | `netpulse-guardian` | 3s | ARP probe, DHCP renew, fast reconnect |
| L3/L4 | `netpulse-watchdog` | 15s | WiFi SSID rotation, NM restart |
| L3+ | `netpulse-recovery` | 30s | Full reset: rfkill, driver reload, OpenClaw restart |

Most blips are resolved at the guardian layer within seconds — upper layers never notice.

## Features

- **ARP-level detection** — faster than ICMP ping, catches L2 issues earlier
- **Sub-5s recovery** — DHCP renew + nmcli reconnect before TCP times out
- **WiFi SSID failover** — rotates through configured networks
- **Kernel tuning** — TCP keepalive, retransmit, RTS/CTS for weak signals
- **Preventive maintenance** — periodic ARP flush, route check, DNS validation
- **Systemd integration** — auto-start, auto-restart, proper logging
- **Zero credentials in code** — config file with `600` permissions

## Quick Start

```bash
# Install
sudo ./install.sh

# Configure
sudo cp /etc/netpulse/netpulse.conf.example /etc/netpulse/netpulse.conf
sudo vi /etc/netpulse/netpulse.conf    # Edit WiFi SSIDs, gateway, etc.
sudo chmod 600 /etc/netpulse/netpulse.conf

# Start
sudo systemctl enable --now netpulse-guardian
sudo systemctl enable --now netpulse-watchdog
sudo systemctl enable --now netpulse-recovery

# Monitor
sudo journalctl -u netpulse-guardian -f
netpulse-status
```

## Configuration

All settings in `/etc/netpulse/netpulse.conf`:

```ini
[network]
interface = wlp2s0b1
gateway = 192.168.50.1
dns_servers = 8.8.8.8,1.1.1.1

[wifi]
ssids = MyNetwork5G,MyNetwork
# Passwords are read from NetworkManager saved connections
# Do NOT put WiFi passwords here

[guardian]
check_interval = 3
arp_timeout = 1

[watchdog]
check_interval = 15
ping_count = 2

[recovery]
check_interval = 30
max_fail = 2

[kernel]
tcp_keepalive_time = 60
tcp_keepalive_intvl = 10
tcp_keepalive_probes = 3
tcp_retries2 = 5
rts_threshold = 256
frag_threshold = 512
```

## Requirements

- Linux with NetworkManager
- `iw`, `arping` (iputils-arping), `nmcli`
- systemd
- Root privileges (for kernel tuning and network ops)

## License

MIT

## Author

Samantha @ HurricaneSoft
