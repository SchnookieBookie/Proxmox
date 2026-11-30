# Konfigurace firewallů pfSense (B1 a B2)

Konfigurace dvou virtuálních instancí pfSense reprezentujících oddělené pobočky (**B1** a **B2**), které jsou propojeny přes izolovaný segment `vmbr3` (`10.255.0.0/29`) připravený pro budoucí šifrovaný site-to-site VPN tunel WireGuard. Soubory jsou členěny do podsložek podle data pořízení (`30.11.2026/`).

## Síťové rozdělení poboček
* **Pobočka B1 (VM 101):** `Users10` (`10.1.10.0/24`), `Guests20` (`10.1.20.0/24`), `Services30` (`10.1.30.0/24`).
* **Pobočka B2 (VM 102):** `MGMT110` (`10.2.110.0/24` – správcovská síť), `Services120` (`10.2.120.0/24`), `Servers130` (`10.2.130.0/24`).

## Přehled souborů
* **`b1-pravidla-pfctl.txt` / `b2-pravidla-pfctl.txt`** – kompletní výpis aktivních pravidel paketového filtru získaný příkazem `pfctl -sr`.
* **`b1-routy.txt` / `b2-routy.txt`** – výpis routovacích tabulek (`netstat -rn`) zachycující výchozí směrování před nasazením WireGuard tunelu.
* **`b1-aliasy-vlan-dhcp-dns.sanitized.xml` / `b2-aliasy-vlan-dhcp-dns.sanitized.xml`** – částečný export konfigurace (Aliases, VLANs, Interfaces, DHCP Server, DNS Resolver, Firewall Rules) očištěný od hesel, klíčů a certifikátů (`REDACTED`).
