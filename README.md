# Network-Wifi — Suite d'audit WiFi personnalisée

> **Configuration personnalisée pour Kali Linux + adaptateurs RTL8812AU**
> Dépôt maintenu par Antiiique

---

## ⚠️ Avertissement légal

Ces outils sont destinés **exclusivement à l'audit de réseaux vous appartenant ou pour lesquels vous avez une autorisation écrite explicite**. L'utilisation de ces outils sur des réseaux tiers sans autorisation est illégale dans la plupart des pays. L'auteur décline toute responsabilité en cas d'utilisation abusive.

---

## Contenu du dépôt

```
Network-Wifi/
├── airgeddon/              ← Outil d'audit WiFi multi-attaques
│   ├── airgeddon.sh        ← Script principal (modifié)
│   └── .airgeddonrc        ← Configuration commentée en détail
│
└── fluxion/                ← Outil de phishing WiFi / portail captif
    ├── fluxion.sh          ← Script principal (modifié)
    ├── attacks/
    │   ├── Captive Portal/ ← Module portail captif (corrigé + amélioré)
    │   └── Handshake Snooper/ ← Module capture handshake (corrigé)
    └── lib/
        └── WindowUtils.sh  ← Utilitaires fenêtres (corrigé)
```

---

## Matériel utilisé

| Rôle | Adaptateur | Chipset | Interface | ID USB |
|------|-----------|---------|-----------|--------|
| **Access Point / Injection** | Alfa AWUS036ACH | RTL8812AU | `Wlan_Ap` | 0bda:8812 |
| **Jamming / Déauth** | Alfa AWUS036ACS | RTL8812AU | `Wlan_Jam` | 0bda:0811 |
| **Internet (PCI — NE PAS TOUCHER)** | Carte réseau PCI | — | `eth0` | — |
| **VPN** | NordVPN WireGuard | — | `nordlynx` | — |

### Points importants pour le matériel RTL8812AU

- **airmon-ng est INCOMPATIBLE** avec les RTL8812AU sur ce système
  (message : "interface combinations are not supported")
- airgeddon détecte cela automatiquement et utilise `iw set type monitor/managed`
  via la fonction interne `set_mode_without_airmon()`
- Les deux adaptateurs passent correctement en mode moniteur

---

## Intégration Airgeddon ↔ Fluxion

Les handshakes capturés par airgeddon sont automatiquement sauvegardés dans le
répertoire des handshakes de Fluxion :

```
/home/kali/fluxion/attacks/Handshake Snooper/handshakes/
```

Cela permet à Fluxion de retrouver immédiatement les handshakes capturés par
airgeddon, sans copie manuelle. Les deux outils partagent le même répertoire.

---

## Configuration système

| Paramètre | Valeur |
|-----------|--------|
| OS | Kali Linux |
| Kernel | 6.19.14+kali-amd64 (figé — driver WiFi out-of-tree) |
| Clavier | FR (setxkbmap fr via ~/.xprofile) |
| VPN | NordVPN auto-connect France (`nordlynx`) |
| VM anti-veille | sleep/suspend/hibernate **masqués** (systemd) |
| Sudo | NOPASSWD actif (`/etc/sudoers.d/kali-nopasswd`) |

---

## Lancement rapide

### Airgeddon
```bash
sudo bash ~/airgeddon/airgeddon.sh
# ou depuis ce dépôt :
sudo bash ~/Network-Wifi/airgeddon/airgeddon.sh
```

### Fluxion
```bash
sudo bash ~/fluxion/fluxion.sh
# ou depuis ce dépôt :
sudo bash ~/Network-Wifi/fluxion/fluxion.sh
```

---

## Outils installés requis

```bash
# Vérifier les dépendances airgeddon
sudo bash ~/airgeddon/airgeddon.sh --check-deps

# Installer les dépendances fluxion
sudo bash ~/fluxion/fluxion.sh -i
```

Outils essentiels : `iw`, `iwconfig`, `aircrack-ng`, `mdk4`, `hostapd`, `dnsmasq`,
`hcxdumptool`, `hcxtools`, `hashcat`, `reaver`, `bully`, `pixiewps`, `macchanger`

---

## Voir aussi

- [README Airgeddon](airgeddon/README.md) — détails des modifications et utilisation
- [README Fluxion](fluxion/README.md) — détails des corrections et utilisation
