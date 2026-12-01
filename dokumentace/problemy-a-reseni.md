# Problémy a řešení

---

## 30.11.2026: Verzování a commit historie v GitHub repozitáři

- **Problém:** Velké množství drobných commitů v historii repozitáře (např. opakované *Create file x*, *Specify file x*, *Delete file x* a následné sjednocení).
- **Příčina:** Postupné ladění struktury repozitáře, názvů souborů, `.gitignore` a sanitizace citlivých údajů (`REDACTED`) přímo v rozhraní/pracovním toku GitHubu před ustálením finálního stavu.
- **Řešení:** Ustálení finální adresářové struktury a uložení sanitizovaného snímku konfigurací do složky `konfigurace/` pod datem `30.11.2026` jako výchozího bodu (baseline) pro další vývoj.

---

## 20.11.2026 až 24.11.2026: Vzdálený přístup přes Tailscale a síťové/balíčkové problémy

- **Problém:** Zprovoznění vzdáleného přístupu přes Tailscale (např. při připojení přes mobilní hotspot při demonstraci kontrolních bodů a přípravě na obhajobu).
  - **Poznámka k dalšímu vývoji:** Pro samotnou obhajobu jde o dočasné řešení; do budoucna se zvažuje čistší varianta (např. druhý notebook se vzdáleným přístupem přes TeamViewer na administrační notebook nebo zprovoznění SSH mezi notebooky).
- **Příčina:** Tailscale používá vlastní adresní rozsah (CGNAT `100.64.0.0/10`) namísto běžné lokální sítě, takže bez správně nastaveného směrování a povolení přístupu na správném rozhraní se provoz do lokální infrastruktury neuplatní nebo narazí na pravidla firewallu. Při instalaci na Proxmox VE se navíc musela vyřešit správa repozitářů a povolení IP forwardingu.
- **Řešení:**
  - V Proxmox VE web UI (*pve node → Updates → Repositories*) byly zakázány repozitáře vyžadující předplatné Enterprise, aby bylo možné nainstalovat balíčky přes shell.
  - V shellu Proxmoxu bylo povoleno směrování paketů (`net.ipv4.ip_forward = 1` v konfiguraci `sysctl` a aplikace změn) a inzerování podsítí přes `tailscale` (`--advertise-routes=...`), se schválením rout v Tailscale Admin Console.
  - Na klientském zařízení byla zapnuta volba *Use Tailscale subnets* (přijímání inzerovaných podsítí).
  - Na obou pfSense (B1 i B2) bylo upraveno/doplněno *Pass* pravidlo se zdrojem aliasu `ADMIN_PC` a cílem rozhraní `OPT1` (protokol `Any`), aby přístup přes rozhraní managementu fungoval konzistentně na obou pobočkách.

- **Problém:** Pravidla firewallu vytvořená na záložce `LAN` nefungovala podle očekávání.
- **Příčina:** Rozhraní `LAN` slouží jako rodičovské rozhraní trunku a nepřijímá přímo provoz zamýšlený pro jednotlivé VLAN.
- **Řešení:** Pravidla byla přesunuta na záložky jednotlivých VLAN rozhraní.

- **Problém:** V LXC kontejneru chyběl příkaz `ping` (`command not found`).
- **Příčina:** Šablona `debian-12-standard` je minimální a balíček `iputils-ping` v ní není předinstalován. Nešlo o problém pfSense ani Proxmoxu.
- **Řešení:** Po zprovoznění sítě byl nainstalován balíček `iputils-ping` (ověřeno `ping -V`) v CT 201 a přenesen do klonů (`201–203`, `211–213`).

- **Problém:** Příkaz `apt update` v LXC kontejneru visel na `Ign`.
- **Příčina:** Při dočasném připojení kontejneru na `vmbr0` nefungoval v kontejneru překlad názvů (DNS).
- **Řešení:** Upraveno nastavení DNS v kontejneru a následně dokončena instalace potřebných balíčků.

---

## 20.11.2026: LXC kontejnery, segmentace a cíle pravidel firewallu

- **Problém:** Ping na bránu jiné VLAN prošel, přestože měl být zablokován.
- **Příčina:** Pravidlo pro ICMP mělo nastaven cíl `This firewall`, který zahrnuje všechny IP adresy samotného firewallu napříč rozhraními.
- **Řešení:** Cíl pravidla byl změněn na `<Konkrétní VLAN> address` (a ověřeno pomocí systémových logů v pfSense).

---

## 19.11.2026: Pravidla firewallu mezi VLAN

- **Problém:** `curl` z `USERS10` na `SERVICES30` končil na timeout.
- **Příčina:** Cíl pravidla byl nastaven pouze na IP adresu rozhraní (`10.1.30.1`), nikoli na celou cílovou síť.
- **Řešení:** Cíl pravidla byl změněn na alias podsítě `NET_SERVICES30`.

---

## 18.11.2026: Základní konfigurace pfSense, gateway a DNS

- **Problém:** Po zapnutí firewallu nešlo otevřít webové GUI pfSense (timeout), pomohlo pouze dočasné vypnutí přes `pfctl -d`.
- **Příčina:** *Block* pravidlo (`default deny` / *Cleanup*) bylo umístěno nad *Pass* pravidly; pravidla s `quick` se vyhodnocují shora dolů a vyhrává první shoda.
- **Řešení:** *Block* pravidlo bylo přesunuto na konec seznamu pravidel, stav ověřen výpisem `pfctl -sr` a provoz na `ADMIN_PC` (`192.168.0.110` a dočasně `192.168.0.200`) dohledáván v *Status → System Logs*.
- **Poučení:** U každého rozhraní vždy kontrolovat pořadí pravidel shora dolů.

- **Problém:** Nefunkční vzájemný ping mezi pfSense pobočkami B1 a B2 z web UI (*Diagnostics → Ping*) přes rozhraní `OPT1` (`vtnet2`: B1 `192.168.0.202/24`, B2 `192.168.0.203/24`), přestože obě pfSense měly přístup k internetu a fungoval překlad `8.8.8.8` i `google.com`.
- **Příčina:** Obě pobočky používaly stejný název i IP adresu výchozí brány (`InternetGateway` / `192.168.0.1`), ale stav/monitoring brány nebyl u poboček sjednocen.
- **Řešení:** Na pobočce B2 byl zapnut monitoring výchozí brány `InternetGateway` (`192.168.0.1`) a brány byly řešeny individuálně pro jednotlivé pobočky.

- **Problém:** Selhání přímého DNS Lookup na `192.168.0.1` z pfSense (přestože z administrativního notebooku `nslookup` fungoval a ping prošel).
- **Příčina:** Chybějící výchozí brána pro odchozí dotazy z pfSense / nejasné chování při přímém dotazu na `192.168.0.1`.
- **Řešení:** Přidána výchozí brána `InternetGateway` (`192.168.0.1`) a pro provoz v labu se používá lokální DNS Resolver (`127.0.0.1` / `lab.internal`).
