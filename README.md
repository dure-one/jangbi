[English](README.md) | [한국어](README.ko.md)

# JANGBI

![Debian](https://img.shields.io/badge/Debian-D70A53?style=for-the-badge&logo=debian&logoColor=white)
![Shell Script](https://img.shields.io/badge/shell_script-%23121011.svg?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![License](https://img.shields.io/badge/license-MIT%2FApache--2.0-blue?style=for-the-badge)

> ⚠️ **WORK IN PROGRESS** — Running this script may break your system.

JANGBI is a security-focused network appliance framework written in pure Bash — a poor man's [Firewalla](https://firewalla.com/) alternative. It runs on Debian mainline (forky / trixie / sid) and combines iptables, dnsmasq, minmon, auditd, AIDE, and other security tools into a plugin-driven system that turns commodity hardware into a hardened network device.

**Similar projects**: [pi-hole](https://pi-hole.net/) · [technitium](https://technitium.com/dns/) · [AdGuardHome](https://github.com/AdguardTeam/AdGuardHome) · [blocky](https://github.com/0xERR0R/blocky) · [portmaster](https://github.com/safing/portmaster)

---

## Features

### OS Hardening
- Kernel module disabling and sysctl hardening (following [Madaidan's guide](https://madaidans-insecurities.github.io/guides/linux-hardening.html))
- Disable dangerous system binaries
- File integrity monitoring via AIDE
- System auditing via auditd

### Network Security
- iptables / nftables with advanced ruleset (anti-spoofing, invalid TCP flag drop, cast drop, MSS clamping)
- MAC whitelisting and ARP table control via arptables
- IP blocklist via ipset fed from public threat feeds
- Port knocking via knockd
- SSH hardening

### DNS & DHCP
- DNS blocking with dnsmasq and Steven Black host list
- DNSCrypt-proxy for encrypted upstream DNS
- DHCP server with per-host options

### Traffic Analysis
- Network bandwidth monitoring via darkstat
- CDN detection via cdn-lookup
- Process monitoring via minmon

### Networking Services
- Wi-Fi access point via hostapd
- Random WAN MAC address rotation via macchanger
- Network bandwidth reporting via wactws

---

## Operating Modes

### Gateway (Blacklist Mode)
Traditional NAT router with WAN/LAN separation.

| Component | Role |
|---|---|
| dnsmasq | DNS / DHCP / DNS blocking |
| ipset + iptables | IP blocklist enforcement |
| darkstat + cdn-lookup | CDN traffic identification |
| dnscrypt-proxy | Encrypted upstream DNS |

### Tunnel-Only (Whitelist Mode)
No NAT routing. All client traffic must pass through a tunnel application.

| Component | Role |
|---|---|
| dnsmasq | DNS / DHCP (no masquerade) |
| iptables | Packet filtering |

### Client
Single-interface mode for endpoint protection — host-based firewall, local hardening, and monitoring only.

---

## Prerequisites

| Requirement | Detail |
|---|---|
| OS | Debian forky / trixie / sid |
| RAM | 1 GB minimum |
| Storage | 8 GB minimum |
| Network | At least one network interface |
| Tools | `ipcalc-ng`, `git`, `patch` |
| Access | root |

---

## Installation

```bash
# Install dependencies
apt install -qy ipcalc-ng git patch

# Clone repository
git clone https://github.com/dure-one/jangbi.git /opt/jangbi
cd /opt/jangbi

# Copy a sample config
cp .config.gateway.sample .config   # for gateway mode
# cp .config.client.sample .config  # for client mode

# Identify your interfaces
ip a
# Assign WAN / LAN / WLAN interfaces and IPs in .config
nano .config

# Run
./init.sh
```

### Key config variables

```bash
JB_WANINF=eth0            # WAN interface
JB_WAN="dhcp"             # WAN IP — "dhcp" or CIDR e.g. 192.168.1.2/24
JB_LANINF=eth1            # LAN interface (gateway mode)
JB_LAN="192.168.79.1/24"
JB_WLANINF=wlan0          # WLAN interface (optional)
JB_WLAN="192.168.100.1/24"
JB_ROLE="gateway"         # gateway | client | tunnelonly
```

---

<details>
<summary>Todos</summary>

## Todos

### Before Next Release
- WAN MAC randomisation on each boot (macchanger — plugin present, rotation interval config needed)
- TCP SYN flood protection ([reference](https://superuser.com/a/1852992))
- Wake-on-LAN settings

### Later
- QoS / speed limit by IP, MAC, hostname
- Host search by MAC address
- Stress tests (iperf)
- Automatic WAN interface detection
- Smurf attack mitigation when ICMP is on
- ARP spoofing mitigation (arptables limitation documented [here](https://superuser.com/questions/1532095/how-to-block-arp-spoofing-with-arptables))
- Dynamic DNS via [ddclient](https://github.com/ddclient/ddclient)
- Policy-based / source IP static routing
- usbguard integration
- Automated functional tests
- TOTP integration with knockd (later: YubiKey / tokenkey)
- AIDE malware hash check mode
- Multicast forwarding / IGMP proxy
- VPN server configuration
- TCP/UDP/ICMP connection timeout tuning (SYN, ESTAB)
- Config backup and restore
- LKRG / kernel hardening patch integration
- Online malware hash lookup ([Team Cymru MHR](https://www.team-cymru.com/mhr))
- Headless / TUI mode (disable logind, autologin tty, vlock)
- Hide sensitive values in config log output
- pstrap integration ([pstrap](https://github.com/shishouyuan/pstrap))
- DNS-over-Tor
- DNS-over-cloudflared
- URLhaus DNS blocklist ([urlhaus.abuse.ch](https://urlhaus.abuse.ch/api/#hostfile))
- Structured log pipeline: rsyslog → syslog / auditd / aide / auth / dpkg / dnsmasq / redis
- Remote log and debug submission
- Buha Android/Windows client application
- Windows setup builder (GitHub Actions → buha)
- Network connection status TUI ([reference](https://github.com/Lissy93/AdGuardian-Term/tree/main))
- System metrics collection with rsyslog
- Link status monitoring TUI
- Buha SD card flash helper (eflasher / imgwrite)
- Hysteria server configuration (with/without domain)
- Persist last applied config to `/etc/jangbi`
- Interactive setup wizard for `.config`
- Configuration manager rewrite in Rust
- Pre-condition check runner for all plugins

### Known Unfixed
- `dbus-broker.service` fails after `wpasupplicant` removal in `os-systemd` plugin (environment side-effect, no clean fix identified)
- `INTERNET_AVAIL=0` for prenet plugins (`os-aide`, `os-auditd`) — internet check in `init.sh` runs after both prenet and postnet loops, so these plugins always install offline; requires either moving the check earlier or splitting the init loop
- `aide` and `auditd` binaries not present until a successful offline deb install; auto-download added but requires internet reachable at install time

</details>

---

## License

Dual-licensed under [MIT](LICENSE-MIT) and [Apache 2.0](LICENSE-Apache-2.0). See [CREDITS.md](CREDITS.md) for third-party attributions.
