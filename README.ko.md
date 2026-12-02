[English](README.md) | [한국어](README.ko.md)

# JANGBI (장비)

![Debian](https://img.shields.io/badge/Debian-D70A53?style=for-the-badge&logo=debian&logoColor=white)
![Shell Script](https://img.shields.io/badge/shell_script-%23121011.svg?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![License](https://img.shields.io/badge/license-MIT%2FApache--2.0-blue?style=for-the-badge)

> ⚠️ **개발 진행 중** — 이 스크립트를 실행하면 시스템이 손상될 수 있습니다.

JANGBI는 순수 Bash로 작성된 보안 중심 네트워크 어플라이언스 프레임워크입니다. [Firewalla](https://firewalla.com/)의 저렴한 대안으로 설계되었으며, Debian 메인라인(forky / trixie / sid) 위에서 iptables, dnsmasq, minmon, auditd, AIDE 등의 보안 도구를 플러그인 방식으로 통합하여 일반 하드웨어를 강화된 네트워크 보안 장치로 만들어 줍니다.

**유사 프로젝트**: [pi-hole](https://pi-hole.net/) · [technitium](https://technitium.com/dns/) · [AdGuardHome](https://github.com/AdguardTeam/AdGuardHome) · [blocky](https://github.com/0xERR0R/blocky) · [portmaster](https://github.com/safing/portmaster)

---

## 기능

### OS 강화
- 커널 모듈 비활성화 및 sysctl 강화 ([Madaidan 가이드](https://madaidans-insecurities.github.io/guides/linux-hardening.html) 기반)
- 위험한 시스템 바이너리 비활성화
- AIDE를 통한 파일 무결성 모니터링
- auditd를 통한 시스템 감사

### 네트워크 보안
- iptables / nftables 고급 규칙셋 (안티 스푸핑, 비정상 TCP 플래그 차단, 브로드캐스트 차단, MSS 클램핑)
- arptables를 통한 MAC 화이트리스트 및 ARP 테이블 제어
- 공개 위협 피드 기반 ipset IP 차단 목록
- knockd를 통한 포트 노킹
- SSH 강화

### DNS 및 DHCP
- dnsmasq와 Steven Black 호스트 목록을 이용한 DNS 차단
- 암호화된 업스트림 DNS를 위한 DNSCrypt-proxy
- 호스트별 옵션이 포함된 DHCP 서버

### 트래픽 분석
- darkstat를 통한 네트워크 대역폭 모니터링
- cdn-lookup을 통한 CDN 트래픽 식별
- minmon을 통한 프로세스 모니터링

### 네트워킹 서비스
- hostapd를 통한 Wi-Fi 액세스 포인트
- macchanger를 통한 WAN MAC 주소 무작위 변경
- wactws를 통한 네트워크 대역폭 리포팅

---

## 운영 모드

### 게이트웨이 (블랙리스트 모드)
WAN/LAN 분리가 있는 전통적인 NAT 라우터입니다.

| 구성 요소 | 역할 |
|---|---|
| dnsmasq | DNS / DHCP / DNS 차단 |
| ipset + iptables | IP 차단 목록 적용 |
| darkstat + cdn-lookup | CDN 트래픽 식별 |
| dnscrypt-proxy | 암호화된 업스트림 DNS |

### TunnelOnly (화이트리스트 모드)
NAT 라우팅 없음. 모든 클라이언트 트래픽은 터널 앱을 통해야 합니다.

| 구성 요소 | 역할 |
|---|---|
| dnsmasq | DNS / DHCP (마스커레이드 없음) |
| iptables | 패킷 필터링 |

### 클라이언트
단일 인터페이스 엔드포인트 보호 모드 — 호스트 기반 방화벽, 로컬 강화, 모니터링만 제공.

---

## 사전 요구사항

| 항목 | 내용 |
|---|---|
| 운영체제 | Debian forky / trixie / sid |
| RAM | 최소 1 GB |
| 저장공간 | 최소 8 GB |
| 네트워크 | 네트워크 인터페이스 최소 1개 |
| 도구 | `ipcalc-ng`, `git`, `patch` |
| 권한 | root |

---

## 설치

```bash
# 의존성 설치
apt install -qy ipcalc-ng git patch

# 저장소 복제
git clone https://github.com/dure-one/jangbi.git /opt/jangbi
cd /opt/jangbi

# 샘플 설정 파일 복사
cp .config.gateway.sample .config   # 게이트웨이 모드
# cp .config.client.sample .config  # 클라이언트 모드

# 인터페이스 확인
ip a
# .config에서 WAN / LAN / WLAN 인터페이스 및 IP 설정
nano .config

# 실행
./init.sh
```

### 주요 설정 변수

```bash
JB_WANINF=eth0            # WAN 인터페이스
JB_WAN="dhcp"             # WAN IP — "dhcp" 또는 CIDR (예: 192.168.1.2/24)
JB_LANINF=eth1            # LAN 인터페이스 (게이트웨이 모드)
JB_LAN="192.168.79.1/24"
JB_WLANINF=wlan0          # WLAN 인터페이스 (선택사항)
JB_WLAN="192.168.100.1/24"
JB_ROLE="gateway"         # gateway | client | tunnelonly
```

---

## 라이선스

[MIT](LICENSE-MIT) 및 [Apache 2.0](LICENSE-Apache-2.0) 이중 라이선스. 서드파티 출처는 [CREDITS.md](CREDITS.md)를 참고하세요.
