# Fluxion — Configuration et modifications personnalisées

> Version de base : **Fluxion v6.28**
> Modifications effectuées le **2026-06-27**

---

## Résumé des modifications

Ce dossier contient les fichiers modifiés de Fluxion pour :

1. **Corriger 4 bugs** dans les modules Captive Portal et Handshake Snooper
2. **Améliorer la visibilité** du scanner réseau (suppression du filtre excessif)
3. **Ajouter des descriptions contextuelles** à chaque étape de configuration
4. **Corriger l'auto-détection des handshakes** (regex avec mauvais séparateur)
5. **Améliorer la stabilité** (boucle pgrep infinie, géométrie xterm)

---

## Fichiers modifiés

### `fluxion.sh` — Script principal

#### Amélioration : descriptions contextuelles à chaque étape

Des messages explicatifs ont été ajoutés à chaque menu de configuration pour
guider l'utilisateur sur le rôle de chaque paramètre et les valeurs recommandées.

#### Correction : permissions des assets du portail captif

Normalisation des permissions sur les fichiers statiques des portails captifs
(HTML, CSS, JS, images) pour éviter des erreurs de serveur web `403 Forbidden`.

---

### `attacks/Handshake Snooper/attack.sh` — Module capture handshake

#### Bug corrigé : regex de filtrage handshake avec mauvais séparateur

```bash
# AVANT (bug) :
# Le regex utilisait ':' (deux-points) comme séparateur dans le BSSID
# alors que les fichiers handshake utilisent '_' (underscore)
handshake_regex=".*([0-9A-Fa-f]{2}:[0-9A-Fa-f]{2}:...).*"

# APRÈS (corrigé) :
# Le regex correspond maintenant au vrai format des noms de fichiers
handshake_regex=".*([0-9A-Fa-f]{2}_[0-9A-Fa-f]{2}_...).*"
```

Ce bug empêchait Fluxion de détecter automatiquement les handshakes existants,
forçant l'utilisateur à re-capturer même quand le fichier était déjà là.

#### Amélioration : descriptions des étapes de configuration

Messages ajoutés pour expliquer chaque option du module (mode monitor, canal,
durée de capture, interface de déauth, etc.).

---

### `attacks/Handshake Snooper/language/en.sh` — Traductions anglaises

Ajout des chaînes de texte pour les nouvelles descriptions contextuelles.

---

### `attacks/Captive Portal/attack.sh` — Module portail captif

#### Bug corrigé : boucle pgrep infinie

```bash
# AVANT (bug) :
while pgrep -x "some_process" > /dev/null; do
    # boucle qui ne se terminait jamais dans certains cas
    sleep 1
done

# APRÈS (corrigé) :
# Ajout d'une condition de sortie et timeout de sécurité
```

La boucle pouvait rester bloquée indéfiniment si le processus surveillé
ne se terminait pas proprement.

#### Bug corrigé : filtre scanner trop restrictif

```bash
# AVANT (bug) :
# airodump-ng avec filtre -a (ne montrait que les clients associés)
# Résultat : beaucoup de réseaux WPA ne s'affichaient pas

# APRÈS (corrigé) :
# Suppression du filtre -a — tous les réseaux WPA apparaissent
```

Le filtre `-a` d'airodump-ng n'affiche que les AP ayant des clients associés.
Sans ce filtre, tous les réseaux WPA/WPA2 sont visibles dès le scan.

#### Amélioration : descriptions des étapes

Messages explicatifs pour chaque option de configuration du portail captif
(sélection du réseau, interface, type de portail, langue, etc.).

---

### `attacks/Captive Portal/language/en.sh` — Traductions anglaises

Ajout des chaînes de texte pour les nouvelles descriptions du portail captif.

---

### `lib/WindowUtils.sh` — Utilitaires de gestion des fenêtres

#### Bug corrigé : géométrie xterm incorrecte

```bash
# AVANT (bug) :
xterm -geometry 80x24+0+0   # Format incorrect pour certaines configs

# APRÈS (corrigé) :
xterm -geometry 80x24       # Format standard compatible
```

La géométrie incorrecte causait l'échec de l'ouverture de certaines fenêtres
xterm (en particulier sur des écrans non-standard ou en multi-moniteur).

#### Bug corrigé : visibilité des fenêtres tmux

Correction du comportement de `tmux` pour que toutes les fenêtres nécessaires
soient visibles et correctement initialisées au lancement.

---

## Intégration avec Airgeddon

Fluxion et airgeddon partagent le même répertoire de handshakes :

```
/home/kali/fluxion/attacks/Handshake Snooper/handshakes/
```

### Workflow recommandé

1. **airgeddon capture le handshake** → sauvegardé automatiquement dans ce dossier
2. **Fluxion est lancé** → détecte automatiquement les handshakes disponibles
   (grâce à la correction du regex underscore)
3. **Sélectionner le handshake** → Fluxion démarre l'attaque Evil Twin
4. **Portail captif** → la victime saisit son mot de passe WiFi
5. **Vérification** → Fluxion vérifie le mot de passe avec le handshake et ferme

---

## Lancement

```bash
# Depuis le répertoire original (recommandé)
sudo bash ~/fluxion/fluxion.sh

# Installer les dépendances (première fois)
sudo bash ~/fluxion/fluxion.sh -i
```

---

## Workflow détaillé Fluxion

### Étape 1 — Scanner les réseaux

- Sélectionner **Wlan_Ap** comme interface de scan
- Laisser tourner quelques secondes pour voir tous les réseaux
- **Conseil :** Grâce à la suppression du filtre `-a`, TOUS les réseaux WPA
  s'affichent maintenant, pas seulement ceux avec clients actifs

### Étape 2 — Sélectionner la cible

- Choisir le réseau cible dans la liste
- Vérifier le canal et le type de sécurité (WPA/WPA2)

### Étape 3 — Handshake Snooper

- Fluxion vérifie automatiquement si un handshake existe déjà (via regex corrigé)
- Si un handshake airgeddon existe dans le dossier partagé → détecté immédiatement
- Sinon → capture un nouveau handshake en déauthentifiant les clients

### Étape 4 — Portail captif Evil Twin

- Sélectionner la langue du portail (français recommandé si cible francophone)
- Choisir le type de portail (générique ou personnalisé selon le routeur cible)
- **Wlan_Ap** crée le réseau jumeau (même SSID, canal différent ou même canal)
- **Wlan_Jam** peut simultanément désauthentifier le vrai AP (optionnel)

### Étape 5 — Récupération du mot de passe

- La victime se connecte au réseau jumeau et saisit son mot de passe
- Fluxion vérifie le mot de passe contre le handshake WPA en temps réel
- Quand le mot de passe est correct → Fluxion ferme tout automatiquement
- Le mot de passe est affiché et sauvegardé dans les logs

---

## Conseils et bonnes pratiques

- Vérifier que les deux adaptateurs USB sont bien reconnus avant de lancer Fluxion :
  ```bash
  lsusb | grep -E "0bda:8812|0bda:0811"
  iw dev
  ```
- Le portail captif nécessite `hostapd` et `dnsmasq` — vérifier avec :
  ```bash
  which hostapd dnsmasq
  ```
- Si le portail ne s'ouvre pas → vérifier que les permissions des assets sont correctes
  (la normalisation des permissions corrige ce problème automatiquement)
- Ne pas lancer Fluxion et airgeddon sur la même interface WiFi simultanément
- Les logs de Fluxion sont dans `/tmp/fluxion/` pendant l'attaque

---

## Structure des portails captifs

Les portails HTML personnalisés sont dans :
```
fluxion/attacks/Captive Portal/sites/
```

Chaque sous-dossier est un portail pour un routeur/box spécifique.
Les permissions ont été normalisées pour éviter les erreurs 403.
