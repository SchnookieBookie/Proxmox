# Konfigurace Proxmox Backup Server (VM 120)

Nastavení dedikovaného zálohovacího serveru běžícího ve virtuálním stroji **VM 120** s připojeným 1TB SSD úložištěm (`PBS-Backup`), uložené v podsložkách podle data pořízení (`30.11.2026/`).

## Přehled souborů
* **`datastore.cfg`** – definice zálohovacího úložiště (cesta k disku) a plánu úlohy **Garbage Collection (GC)** (spouští se každou sobotu ve 04:00).
* **`prune.cfg`** – konfigurace retenční politiky (**Prune Job**), která běží denně v 03:00 a uchovává zálohy v rozsahu: **7 denních (`keep-daily 7`), 4 týdenní (`keep-weekly 4`) a 3 měsíční (`keep-monthly 3`)**.

## Stav funkcí k 30. 11. 2026
* **Implementováno:** Datastore (`PBS-Backup`), automatické Backup Joby (řízené z Proxmox VE), Prune Job (denně 03:00), Garbage Collection (soboty 04:00).
* **Plánováno v další fázi:** Verify Job (pravidelná kontrola integrity záloh) a případná synchronizace (Sync Job).

*Poznámka: Uživatelské účty, tokeny a šifrovací klíče (`/etc/proxmox-backup/user.cfg`, `shadow.json`, `*.key`) nejsou do repozitáře nahrávány.*
