# Konfigurace infrastruktury

Tato složka obsahuje exportované a očištěné konfigurační soubory jednotlivých prvků virtualizační a síťové infrastruktury. Konfigurace jsou členěny do podsložek podle data pořízení snímku stavu (např. `30.11.2026/`), což umožňuje přímé porovnání vývoje infrastruktury v čase.

## Struktura podsložek
* **`proxmox/`** – síťová konfigurace hypervizoru (Linux Bridges, SDN zóny a VNety), definice virtuálních strojů (QEMU) a LXC kontejnerů, nastavení úložišť a plánovaných záloh.
* **`pbs/`** – konfigurace úložiště (Datastore), retenční politiky (Prune) a úklidu dat (Garbage Collection) na Proxmox Backup Serveru (VM 120).
* **`pfsense/`** – výpisy pravidel firewallu (`pfctl`), routovacích tabulek (`netstat`) a očištěné XML konfigurace pro obě virtuální pobočky (**B1** a **B2**).
* **`librenms/`** – připravená složka pro konfiguraci monitoringu (SNMP, alerty) v další fázi projektu.

## Bezpečnostní pravidlo
Všechny soubory před nahráním do repozitáře procházejí kontrolou a sanitizací. Hesla, privátní klíče, tokeny, hashe a citlivé identifikátory jsou nahrazeny řetězcem `REDACTED`.
