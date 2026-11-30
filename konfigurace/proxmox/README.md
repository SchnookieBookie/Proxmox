# Konfigurace Proxmox VE (`pve`)

Export nastavení hlavního virtualizačního uzlu (Proxmox VE), síťové vrstvy a definic virtuálních instancí, uložený v podsložkách podle data pořízení (`30.11.2026/`).

## Přehled souborů
* **`interfaces.txt`** – konfigurace síťových rozhraní a Linux Bridge (`vmbr0` až `vmbr3`) včetně podpory VLAN-aware.
* **`sdn-zones.cfg`** – definice Software-Defined Networking (SDN) zón pro pobočky `b1` a `b2`.
* **`sdn-vnets.cfg`** – konfigurace virtuálních sítí (VNetů) pro izolaci jednotlivých VLAN podsítí.
* **`qemu101.conf`** – hardwarová konfigurace VM **101** (pfSense pobočka **B1**).
* **`qemu102.conf`** – hardwarová konfigurace VM **102** (pfSense pobočka **B2**).
* **`qemu120.conf`** – hardwarová konfigurace VM **120** (Proxmox Backup Server).
* **`lxc-201.conf` až `lxc-203.conf`** – konfigurace stálých testovacích LXC kontejnerů v podsítích pobočky **B1** (`Users10`, `Guests20`, `Services30`), plus dočasný testovací kontejner **`lxc-204.conf`**.
* **`lxc-211.conf` až `lxc-213.conf`** – konfigurace testovacích LXC kontejnerů v podsítích pobočky **B2** (`MGMT110`, `Services120`, `Servers130`).
* **`zalohy-joby.cfg`** – definice automatických plánovaných úloh zálohování (Backup Jobs) z PVE na PBS.
* **`storage.cfg`** – konfigurace připojených úložišť (`local`, `local-lvm`, `PBS-Backup`) s odstraněným otiskem certifikátu (`REDACTED`).
* **`uloziste-stav.txt`** – výstup příkazu `pvesm status` dokládající stav a kapacitu úložišť.

## Jak byly soubory získány
Konfigurační soubory byly staženy přímo z adresářů `/etc/network/` a `/etc/pve/` přes SSH/SCP. Soubory z adresáře `/etc/pve/priv/` nejsou z bezpečnostních důvodů součástí repozitáře.
