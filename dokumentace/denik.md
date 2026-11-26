# Deník projektu

---

## 20.11.2026 až 24.11.2026: Návrh dokumentu, diagramy, příprava

**Co se udělalo**
- Sepsán dokument návrhu (architektura, adresace, technologie a zdůvodnění, firewall politika, zálohování, monitoring, cvičení, stav realizace).
- Rozpracovány diagramy: topologie a povolené toky mezi VLAN.

---

## 20.11.2026: LXC kontejnery a testy segmentace

**Co se udělalo**
- Stažena šablona `debian-12-standard`. Vytvořen CT 201, dočasně na `vmbr0` kvůli instalaci balíčků. Nainstalováno: nginx, curl, iperf3, iputils-ping, dnsutils (iperf3 jako démon: ne).
- Kontejner 201 naklonován na 202, 203, 211, 212, 213. Každému nastaven VNet, statická IP, brána a DNS (pfSense). Stránka nginx vrací hostname stroje.
- Kontejnery 201 a 202 přepnuty na DHCP, dostaly `10.1.10.100` a `10.1.20.100`.

**Testy**

| Test | Výsledek |
|---|---|
| 211: ping brány, ping na 212 a 213, `curl` na 212 | prošlo |
| 212: `curl` na 213 | prošlo |
| 201: `curl` na 203 | nejdřív timeout, po opravě pravidla prošlo |
| 201: ping na bránu jiné VLAN | prošel (chyba, opraveno pomocí systémových logů v pfSense) |
| 202: ping vlastní brány prošel, `curl` na 203 blokován | podle návrhu |
| 203: ping brány, `nslookup b1-users.lab.internal` | prošlo |

**Zálohování:** ruční běh Backup Job (Run now): obě pfSense a všechny kontejnery jsou v PBS (datastore `pbs-backup`). Vzájemný ping WAN adres pfSense funguje.

---

## 19.11.2026: Firewall pfSense

**Co se udělalo**
- Aliasy (hosty, sítě, porty) na obou pfSense.
- Pravidla na management rozhraní OPT1: GUI jen z `ADMIN_PC`, ICMP z `ADMIN_PC`, SNMP z LibreNMS, Block s logem na konci.
- Pravidla WAN (WireGuard od protějšku, ICMP), smazány výchozí pravidla na LAN.
- Pravidla na všech šesti VLAN rozhraních (DNS a ICMP na vlastní bránu, povolené toky podle návrhu, Block na konci).

**Problém:** po zapnutí firewallu nešlo otevřít GUI ani jedné pfSense (timeout) a pomáhalo jen `pfctl -d`.
- **Příčina:** Block pravidlo Cleanup stálo na OPT1 nad pass pravidly. Pravidla s `quick` platí shora dolů, první shoda vyhrává.
- **Řešení:** Cleanup přesunut na konec. Ověřeno výpisem `pfctl -sr`.
- **Poučení:** u každého rozhraní kontrolovat pořadí.

---

## 18.11.2026 : VLAN, DHCP, DNS, SDN

**Co se udělalo**
- Bridge `vmbr1` a `vmbr2` nastaveny jako VLAN-aware. SDN zóny `b1` a `b2` (VLAN) a šest VNetů (`b1v10`, `b1v20`, `b1v30`, `b2v110`, `b2v120`, `b2v130`).
- Na pfSense vytvořena VLAN zařízení nad `vtnet1` a přiřazena jako rozhraní s IP `.1`. B1 má VLAN 10, 20, 30, B2 má 110, 120, 130.
- DHCP server jen na USERS10 a GUESTS20 (`.100–.199`), ostatní VLAN mají statické adresy. Zůstal ISC DHCP (varování o ukončení podpory je jen upozornění).
- DNS Resolver (unbound), doména `lab.internal`, Host Overrides pro testovací stroje.

**Problém:** DNS Lookup na `192.168.0.1` z pfSense selhával, přestože z notebooku `nslookup` fungoval a ping prošel.
- Přidána IPv4 brána `InternetGateway` (OPT1, `192.168.0.1`) jako výchozí.
- Příčina selhání přímého dotazu nezjištěna.
- **Rozhodnutí:** pro projekt stačí DNS Resolver na `127.0.0.1`, externí DNS není potřeba.

**Další chyby a řešení**

| Problém | Příčina | Řešení |
|---|---|---|
| `curl` z USERS10 na SERVICES30 timeout | cíl pravidla byl adresa rozhraní `10.1.30.1`, ne síť | cíl změněn na alias `NET_SERVICES30` |
| Ping na bránu jiné VLAN prošel | cíl `This firewall` zahrnuje všechny adresy firewallu | cíl změněn na `<VLAN> address` |
| Pravidla vytvořená na záložce LAN | LAN je rodič trunku a nic nepřijímá | přesunuta na záložky VLAN |
| V kontejneru nefunguje `ping` | minimální šablona Debian 12 | `apt install iputils-ping` |
| `apt update` visí na `Ign` | v kontejneru na `vmbr0` nefungoval DNS | změna DNS v kontejneru

---

## Co funguje (k 26. 11. 2026)

- Proxmox VE, PBS (VM 120), dvě pfSense (VM 101, 102), šest LXC.
- VLAN a SDN VNety, trunky, izolovaná transit síť `vmbr3`.
- DHCP, DNS a firewall pravidla na všech šesti VLAN, otestováno z kontejnerů.
- Ruční záloha všech VM a kontejnerů do PBS, Prune Job a Garbage Collection vytvořeny.
- Plánovaný Backup Job (denní, týdenní, třítýdenní)
- Snapshoty VM 101 a 102 a export XML z pfSense.
- Vzdálený přístup přes Tailscale.

## Co nefunguje nebo zbývá

- WireGuard mezi pobočkami (pravidla do druhé pobočky zatím nic nedělají).
- SNMP a LibreNMS.
- Verification Job. Hodnoty retence nejsou nastaveny.
- ZFS mirror v PBS (plán).
- Úlohy a návody pro studenty 3. a 4. ročníku SŠ, studijní materiál a video.

## Plán na prosinec

1. WireGuard, pravidla na rozhraní tunelu, test mezi pobočkami.
2. Plánovaný Backup Job, retence, Verification Job.
3. Rozhodnutí o technologiích s vedoucím, první úloha pro SŠ.
4. Aktualizace dokumentace a značka `2026-12`.
