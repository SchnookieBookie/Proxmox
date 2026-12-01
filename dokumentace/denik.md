# Deník projektu

---

## 30.11.2026: Zavedení verzování (GitHub) a snímek stavu konfigurace

**Co se udělalo**
- Dokončení GitHub repozitáře se strukturou pro dokumentaci, diagramy, konfigurace a výukové úlohy, včetně `.gitignore` proti nahrání citlivých dat.
- Proveden export, sanitizace (nahrazení hesel, hashů, klíčů a otisků slovem `REDACTED`) a uložení kompletního stavu infrastruktury do složky `konfigurace/` pod datem `30.11.2026` jako výchozího bodu (baseline) pro další vývoj.

**Co funguje (k 30. 11. 2026)**
- Proxmox VE, PBS (VM 120), dvě pfSense (VM 101, 102), šest stálých LXC (`201–203`, `211–213`) a dočasný testovací CT `204`.
- VLAN a SDN VNety, trunky, izolovaná transitní síť `vmbr3` (`10.255.0.0/29`).
- DHCP, DNS a firewall pravidla na všech šesti VLAN, otestováno z kontejnerů.
- Plánovaný Backup Job v Proxmoxu, Prune Job (denně 3:00; 7 denních, 4 týdenní, 3 měsíční) a Garbage Collection (soboty 4:00) v PBS.
- Snapshoty VM 101 a 102, export a sanitizace konfigurací v GitHub repozitáři.
- Vzdálený přístup přes Tailscale pro demonstraci projektu při kontrolních bodech.

**Co nefunguje nebo zbývá (k 30. 11. 2026)**
- Site-to-site VPN tunel WireGuard mezi pobočkami B1 a B2 (pravidla mezi pobočkami zatím nepřenášejí provoz).
- Monitoring přes LibreNMS (plánováno jako VM 103) a protokol SNMP.
- Verification Job v PBS (pravidelná kontrola integrity záloh).
- Úložiště ZFS (rozdělení 1TB SSD na logické oddíly pro PBS a ZFS pool).
- Proxmox Firewall, RBAC a API tokeny (zabezpečení hypervizoru).
- Úlohy a návody pro studenty 3. a 4. ročníku SŠ, studijní materiál a video.

---

## 20.11.2026 až 24.11.2026: Návrh dokumentu, diagramy, příprava

**Co se udělalo**
- Sepsán dokument návrhu (architektura, adresace, technologie a zdůvodnění, firewall politika, zálohování, monitoring, cvičení, stav realizace).
- Rozpracovány diagramy: topologie a povolené toky mezi VLAN.

**Co funguje (k 24. 11. 2026)**
- Kompletní architektura obou poboček (Proxmox VE, PBS VM 120, pfSense B1/B2, LXC kontejnery `201–204` a `211–213`).
- Plně izolovaná segmentace všech 6 VLAN podsítí ověřená testy (`ping`, `curl`, `nslookup`).
- Funkční zálohování VM a kontejnerů do PBS (`PBS-Backup`).
- Dokumentace návrhu řešení a rozpracovaná schémata topologie a toků.

**Co nefunguje nebo zbývá (k 24. 11. 2026)**
- Plánované automatické zálohování (Backup Job), retenční politika (Prune) a Garbage Collection v PBS.
- Verzování a sanitizovaný export konfigurací na GitHubu.
- Site-to-site VPN tunel WireGuard mezi pobočkami B1 a B2.
- Monitoring přes LibreNMS (VM 103) + SNMP, Verification Job v PBS, úložiště ZFS.
- Proxmox Firewall, RBAC a API tokeny.
- Výukové úlohy a návody pro studenty SŠ.

---

## 20.11.2026: LXC kontejnery a testy segmentace

**Co se udělalo**
- Stažena šablona `debian-12-standard`. Vytvořen CT 201, dočasně na `vmbr0` kvůli instalaci balíčků. Nainstalováno: `nginx`, `curl`, `iperf3`, `iputils-ping`, `dnsutils` (`iperf3` jako démon: ne).
- Kontejner 201 naklonován na 202, 203, 211, 212, 213 (a dočasný testovací CT 204). Každému nastaven VNet, statická IP, brána a DNS (pfSense). Stránka `nginx` vrací hostname stroje.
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

**Zálohování:** ruční běh Backup Job (Run now): obě pfSense a všechny kontejnery jsou v PBS (datastore `PBS-Backup`). Vzájemný ping transitních WAN adres pfSense funguje.

**Co funguje (k 20. 11. 2026)**
- Virtualizační infrastruktura Proxmox VE, pfSense B1 (VM 101) a B2 (VM 102), PBS (VM 120).
- Všechny testovací LXC kontejnery (`201–204`, `211–213`) s lokálním webovým serverem `nginx`.
- Segmentace a pravidla firewallu mezi VLAN uvnitř jednotlivých poboček (ověřeno testy).
- Vzájemná dosažitelnost WAN rozhraní pfSense v transitní síti `10.255.0.0/29` (`vmbr3`).
- První ruční záloha všech VM a CT do PBS.

**Co nefunguje nebo zbývá (k 20. 11. 2026)**
- Automatické plánování záloh (Backup Job), Prune Job, Garbage Collection a Verification Job v PBS.
- Dokument návrhu řešení a síťové diagramy.
- Site-to-site VPN tunel WireGuard mezi pobočkami B1 a B2.
- Monitoring LibreNMS + SNMP, úložiště ZFS, Proxmox Firewall + RBAC + API.
- GitHub repozitář se snímkem konfigurací a úlohy pro studenty SŠ.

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

**Co funguje (k 19. 11. 2026)**
- Základní síťová vrstva Proxmoxu (`vmbr0–vmbr3`, SDN zóny `b1` a `b2`, VNety).
- Obě instance pfSense (VM 101, 102) se správným pořadím pravidel firewallu (`default deny`, aliasy, zabezpečený management přístup na `OPT1`).
- DHCP servery (pro `USERS10` a `GUESTS20`) a lokální DNS Resolver (`lab.internal`).

**Co nefunguje nebo zbývá (k 19. 11. 2026)**
- Testovací LXC kontejnery pro reálné ověření pravidel provozu mezi VLAN.
- Konfigurace zálohování na Proxmox Backup Serveru (VM 120).
- Site-to-site VPN tunel WireGuard mezi pobočkami B1 a B2.
- Monitoring LibreNMS + SNMP, úložiště ZFS, Proxmox Firewall + RBAC + API.
- Dokumentace, diagramy, GitHub repozitář a úlohy pro studenty SŠ.

---

## 18.11.2026: VLAN, DHCP, DNS, SDN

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
| `apt update` visí na `Ign` | v kontejneru na `vmbr0` nefungoval DNS | změna DNS v kontejneru |

**Co funguje (k 18. 11. 2026)**
- Linux bridges `vmbr0–vmbr3` (s podporou VLAN-aware na `vmbr1` a `vmbr2`).
- SDN zóny `b1` a `b2` a všech šest VNetů (`b1v10–30`, `b2v110–130`).
- VLAN rozhraní na obou pfSense (`vtnet1.10` až `vtnet1.130`), DHCP servery a lokální DNS Resolver (`lab.internal`).

**Co nefunguje nebo zbývá (k 18. 11. 2026)**
- Kompletní firewall politika na pfSense (aliasy, `default deny`, omezení managementu na `OPT1`).
- Vytvoření testovacích LXC kontejnerů.
- Konfigurace zálohování na PBS (VM 120).
- Site-to-site VPN tunel WireGuard mezi pobočkami B1 a B2.
- Monitoring LibreNMS + SNMP, úložiště ZFS, Proxmox Firewall + RBAC + API.
- Dokumentace, diagramy, GitHub repozitář a úlohy pro studenty SŠ.

---

## Plán na únor (dokončení a výstupy)

1. Finalizace studijního materiálu, metodiky a výukového videa pro studenty SŠ.
2. Zátěžové testy a optimalizace sítě na základě dat z LibreNMS.
3. Finální revize dokumentace, export finálních konfigurací (tag `2027-02`) a příprava k obhajobě.

## Plán na leden

1. Zabezpečení Proxmox VE (Proxmox Firewall, RBAC role a API token) a nasazení monitoringu LibreNMS (VM 103) + SNMP.
2. Vytvoření sady praktických úloh a návodů pro studenty 3. a 4. ročníku SŠ.
3. Průběžná aktualizace dokumentace a snímku stavu konfigurace (tag `2027-01`).

## Plán na prosinec

1. Nasazení WireGuard tunelu mezi B1 a B2, úprava směrování a pravidel na rozhraní tunelu, otestování komunikace mezi pobočkami.
2. Nastavení Verification Jobu v PBS a vytvoření ZFS poolu na vyčleněném oddílu 1TB disku.
3. Aktualizace dokumentace a snímku stavu konfigurace (tag `2026-12`).
