# Proxmox VE – Experimentální síťové a virtualizační prostředí

Výukový a experimentální maturitní projekt zaměřený na prozkoumání možností virtualizační platformy **Proxmox VE** v oblasti síťové infrastruktury, bezpečnosti, zálohování a monitoringu, doplněný o praktické úlohy pro vzdělávací účely.

## Struktura repozitáře
* **`dokumentace/`** – průběžný vývojový deník (`denik.md`), návrh řešení a přehled řešených problémů.
* **`diagramy/`** – schémata síťové topologie a komunikačních toků (`.drawio` a `.png`).
* **`konfigurace/`** – exportované a očištěné konfigurační soubory (`proxmox/`, `pbs/`, `pfsense/`, `librenms/`) členěné podle data pořízení.
* **`snimky-obrazovky/`** – obrazové důkazy stavu konfigurace a testování.
* **`ulohy/`** – praktické laboratorní úlohy a návody pro studenty SŠ.

## Co jednotlivé uložené soubory zachycují (průvodce pro čtenáře)

### `konfigurace/proxmox/`
* **`interfaces.txt`, `sdn-zones.cfg`, `sdn-vnets.cfg`** – definice fyzických bridge rozhraní (`vmbr0–vmbr3`), VLAN-aware trunků a SDN zón/VNetů pro obě pobočky (`B1` a `B2`).
* **`qemu101.conf`, `qemu102.conf`, `qemu120.conf`** – hardwarová konfigurace virtuálních strojů (pfSense B1, pfSense B2 a PBS) včetně přiřazení VirtIO síťových karet do příslušných bridge sítí.
* **`lxc-201.conf` až `lxc-203.conf` a `lxc-211.conf` až `lxc-213.conf`** – konfigurace stálých testovacích kontejnerů v podsítích B1 a B2 (plus dočasný testovací kontejner `lxc-204.conf` pro ověřování firewall pravidel).
* **`storage.cfg`, `uloziste-stav.txt`, `zalohy-joby.cfg`** – přehled připojených úložišť (`local`, `local-lvm`, `PBS-Backup`), jejich aktuální kapacity a nastavení automatického zálohování z Proxmoxu.

### `konfigurace/pbs/`
* **`datastore.cfg`, `prune.cfg`** – konfigurace zálohovacího úložiště na VM 120, plán pravidelného úklidu uvolňujícího místo na disku (Garbage Collection každou sobotu ve 4:00) a retenční politika (Prune denně ve 3:00: 7 denních, 4 týdenní a 3 měsíční zálohy).

### `konfigurace/pfsense/`
* **`b1-pravidla-pfctl.txt`, `b2-pravidla-pfctl.txt`** – surový výpis aktivních pravidel paketového filtru (`pfctl -sr`) ukazující reálné pořadí vyhodnocování pravidel na všech rozhraních.
* **`b1-routy.txt`, `b2-routy.txt`** – výpis routovacích tabulek (`netstat -rn`) dokládající výchozí směrování lokálních VLAN a transitní sítě `10.255.0.0/29`.
* **`b1-aliasy-vlan-dhcp-dns.sanitized.xml`, `b2-aliasy-vlan-dhcp-dns.sanitized.xml`** – očištěná hlavní konfigurace obou firewallů. Klíčové sekce pro orientaci v souboru jsou:
  * `<interfaces>` – přiřazení portů a IP adres,
  * `<vlans>` – definice VLAN tagů,
  * `<dhcpd>` – rozsahy DHCP serverů,
  * `<unbound>` – DNS Resolver a lokální záznamy *Host Overrides*,
  * `<aliases>` – vlastní skupiny adres a portů,
  * `<filter>` – pravidla firewallu s popisky a směrem provozu.

## Průběh a stav projektu
Aktuální stav implementace a chronologický záznam postupu prací najdete v souboru **[`dokumentace/denik.md`](dokumentace/denik.md)** (nejnovější záznamy jsou vždy nahoře).
