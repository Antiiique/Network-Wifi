# Airgeddon — Configuration et modifications personnalisées

> Version de base : **airgeddon v12.0**
> Modifications effectuées le **2026-06-27**

---

## Résumé des modifications

Ce dossier contient **airgeddon.sh** et **.airgeddonrc** modifiés pour :

1. **Protéger la carte internet PCI** (`eth0`) — jamais proposée dans les menus
2. **Partager le répertoire de handshakes avec Fluxion** — même dossier pour les deux outils
3. **Corriger 3 bugs** présents dans la version originale
4. **Commenter intégralement `.airgeddonrc`** — chaque variable expliquée en français
5. **Adapter le comportement aux adaptateurs RTL8812AU** (Alfa AWUS036ACH + AWUS036ACS)

---

## Fichiers modifiés

### `airgeddon.sh`

#### 1. Constante de répertoire partagé (ligne ~149)

```bash
# Répertoire partagé avec Fluxion pour stocker les handshakes capturés
fluxion_handshakes_dir="/home/kali/fluxion/attacks/Handshake Snooper/handshakes"
```

Tous les handshakes WPA capturés par airgeddon sont sauvegardés ici par défaut.
Fluxion retrouve ces captures sans aucune manipulation manuelle.

**Important :** Le chemin dans Fluxion lui-même n'a PAS été modifié.

---

#### 2. Protection eth0 — Interface principale `select_interface` (ligne ~3455)

```bash
# Exclut lo (loopback), eth0 (carte internet PCI), nordlynx (VPN) — interfaces non-WiFi
ifaces=$(ip link | grep -E "^[0-9]+" | cut -d ':' -f 2 | awk '{print $1}' \
    | grep -Ev "^lo$|^eth[0-9]+$|^en[opsx][0-9]|^nordlynx$")
```

La carte réseau PCI (`eth0`) et le VPN NordVPN (`nordlynx`) ne seront JAMAIS
proposés dans le menu de sélection d'interface. Seuls `Wlan_Ap` et `Wlan_Jam`
apparaissent.

Le regex couvre toutes les conventions de nommage ethernet courantes :
- `eth0`, `eth1`... (nommage classique)
- `enp3s0`, `ens3`, `enx...` (nommage prévisible systemd)

---

#### 3. Protection eth0 — Interface secondaire `select_secondary_interface` (ligne ~3308)

```bash
# Exclut lo, eth0 (carte PCI protégée), et les interfaces WiFi déjà sélectionnées
readarray -t secondary_ifaces < <(ip link | grep -E "^[0-9]+" | cut -d ':' -f 2 \
    | awk '{print $1}' | grep -Ev "^lo$|^eth[0-9]+$|^en[opsx][0-9]" \
    | grep "${interface}" -v | grep "${secondary_wifi_interface}" -v)
```

Même protection pour l'interface secondaire (interface de jamming/déauth).

---

#### 4. Chemin de sauvegarde des handshakes (lignes ~15169 et ~16175)

Aux deux endroits où airgeddon propose le chemin de sauvegarde du handshake :

```bash
# Défaut : répertoire partagé Fluxion/airgeddon pour centraliser les handshakes
handshakepath="${fluxion_handshakes_dir}/"
handshakefilename="handshake-${bssid}.cap"
handshakepath="${handshakepath}${handshakefilename}"
```

Le répertoire avec espaces est géré correctement — toutes les utilisations
de `fluxion_handshakes_dir` sont entre guillemets doubles.

---

### Bugs corrigés

#### Bug 1 — `popd` avec argument chemin (WEP Besside-ng, ligne ~4872)

```bash
# AVANT (bug) :
popd "${tmpdir}" > /dev/null 2>&1

# APRÈS (corrigé) :
popd > /dev/null 2>&1
```

`popd` ne prend pas d'argument chemin — uniquement `+N` ou `-N` (position dans
la pile). Avec un argument chemin, la commande échoue silencieusement et le
répertoire de travail n'est pas restauré.

---

#### Bug 2 — `popd` dans le heredoc WEP (ligne ~5495)

```bash
# AVANT (bug) :
popd "${tmpdir}${wepdir}" > /dev/null 2>&1

# APRÈS (corrigé) :
popd > /dev/null 2>&1
```

Même bug dans le script WEP généré dynamiquement (heredoc). Le script généré
avait donc aussi le mauvais comportement à l'exécution.

---

#### Bug 3 — Ordre inversé de la commande `service` sur Wifislax (ligne ~18861)

```bash
# AVANT (bug) :
networkmanager_cmd="service restart networkmanager"

# APRÈS (corrigé) :
networkmanager_cmd="service networkmanager restart"
```

La syntaxe correcte de la commande `service` est :
`service <nom_service> <action>` — et non l'inverse.

---

### `.airgeddonrc` — Commentaires complets

Chaque variable de configuration est documentée avec :
- Son rôle dans le fonctionnement d'airgeddon
- Les valeurs possibles (0/1 ou chaînes)
- Les effets sur le comportement de l'outil
- Des notes spécifiques pour le matériel RTL8812AU et la configuration NordVPN

Voir le fichier `.airgeddonrc` directement pour tous les détails.

---

## Adaptateurs WiFi — Comportement RTL8812AU

### Pourquoi airmon-ng ne fonctionne pas

```
iw phy info | grep "interface combinations are not supported"
```

Les chipsets RTL8812AU de cette configuration retournent
"interface combinations are not supported", ce qui signifie qu'airmon-ng
ne peut pas créer d'interface monitor virtuelle.

### Comment airgeddon gère cela automatiquement

airgeddon détecte cette incompatibilité et positionne `interface_airmon_compatible=0`.
Il utilise ensuite la fonction interne `set_mode_without_airmon()` qui bascule
l'interface directement avec `iw dev <iface> set type monitor`.

**Aucune configuration manuelle requise** — la détection est automatique.

### Interfaces disponibles

| Interface | Chipset | Rôle recommandé |
|-----------|---------|-----------------|
| `Wlan_Ap` | RTL8812AU (0bda:8812) | AP factice, injection, capture |
| `Wlan_Jam` | RTL8812AU (0bda:0811) | Déauthentification, jamming |

---

## Lancement

```bash
# Depuis le répertoire original (recommandé — dossiers relatifs corrects)
sudo bash ~/airgeddon/airgeddon.sh

# Vérifier les dépendances
sudo bash ~/airgeddon/airgeddon.sh --check-deps
```

---

## Workflow typique

1. **Lancer airgeddon** → sélectionner `Wlan_Ap` comme interface principale
2. **Scanner les réseaux** → choisir la cible
3. **Capturer le handshake WPA** → le fichier `.cap` est sauvegardé automatiquement dans
   `/home/kali/fluxion/attacks/Handshake Snooper/handshakes/`
4. **Lancer Fluxion** → le handshake est déjà disponible, Fluxion le détecte automatiquement
5. **Attaque Evil Twin + portail captif** → récupérer le mot de passe

---

## Conseils et bonnes pratiques

- Toujours vérifier que `Wlan_Ap` et `Wlan_Jam` sont bien reconnus :
  ```bash
  lsusb | grep -E "0bda:8812|0bda:0811"
  iw dev
  ```
- Si un adaptateur n'apparaît pas : vérifier USB 3.0 dans VirtualBox
  (la boucle de reconnexion RTL8812AU est liée au port USB 2.0 vs 3.0)
- Ne jamais lancer airgeddon ET Fluxion sur la même interface simultanément
- Le VPN `nordlynx` n'est JAMAIS proposé dans les menus (filtré automatiquement)
- `eth0` (carte PCI internet) n'est JAMAIS proposé dans les menus (protégé)
