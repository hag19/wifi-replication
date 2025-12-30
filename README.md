# Projet Rogue AP / Evil Twin

**Projet de Sécurité WiFi - Test d'intrusion**

## Objectifs (Page 57 du cours)

1. ✅ **Créer un point d'accès WiFi** - `run.sh` avec hostapd
2. ✅ **Capturer les paquets** - TCPDump intégré
3. ✅ **Modifier les paquets** - NFQueue (`nfqueue_modifier.py`)
4. ✅ **Rediriger les requêtes vers Internet** - NAT/iptables
5. ✅ **Voler les cookies** - Injection JavaScript + Cookie Capture Server

## Fichiers du Projet

| Fichier | Description |
|---------|-------------|
| `run.sh` | Script principal - Crée l'AP, lance TCPDump et Ettercap |
| `nfqueue_modifier.py` | Modification de paquets HTTP + Injection JS |
| `cookie_capture_server.py` | Serveur de réception des cookies volés |
| `rogue_ap_complet.py` | Version Python complète (alternative) |
| `setup.sh` | Installation des dépendances |

## Outils Utilisés (Requis par le cours)

- **Ettercap** - ARP poisoning / MITM
- **TCPDump** - Capture de paquets (.pcap)
- **NFQueue** - Modification de paquets en temps réel

## Installation

```bash
# Installer les dépendances
sudo ./setup.sh

# Pour NFQueue:
# Arch Linux:
sudo pacman -S libnetfilter_queue
pip3 install NetfilterQueue scapy --break-system-packages

# Debian/Ubuntu:
sudo apt install libnetfilter-queue-dev
sudo pip3 install NetfilterQueue scapy
```

## Utilisation

### Méthode Complète (3 terminaux)

**Terminal 1 - Rogue AP:**
```bash
sudo ./run.sh wlan1 "Free_WiFi" 6 enp6s0 ettercap
```

**Terminal 2 - Injection JS + Modification Paquets:**
```bash
sudo python3 nfqueue_modifier.py
```

**Terminal 3 - Serveur Capture Cookies:**
```bash
sudo python3 cookie_capture_server.py
```

### Vérifier les Captures

```bash
# Voir les fichiers de capture
ls -la /var/log/rogue_ap/

# Voir les cookies volés
cat /var/log/rogue_ap/stolen_data.log

# Analyser les paquets
tcpdump -r /var/log/rogue_ap/capture_*.pcap | head -50
```

## Architecture de l'Attaque

```
┌─────────────┐         ┌──────────────────────────────┐         ┌──────────────┐
│   Victime   │  WiFi   │         Rogue AP             │   NAT   │   Internet   │
│  (téléphone)│ ──────> │        (wlan1)               │ ──────> │   (enp6s0)   │
└─────────────┘         │                              │         └──────────────┘
       │                │  ┌────────────────────────┐  │
       │                │  │ hostapd    (AP)        │  │
       │                │  │ dnsmasq    (DHCP/DNS)  │  │
       │                │  │ TCPDump    (Capture)   │  │
       │                │  │ Ettercap   (MITM)      │  │
       │                │  │ NFQueue    (Injection) │  │
       │                │  └────────────────────────┘  │
       │                │              │               │
       │   Cookies      │              ▼               │
       │   localStorage │     Cookie Capture Server   │
       │   ──────────────────> (port 8888)            │
       │                │              │               │
       │                │              ▼               │
       │                │   /var/log/rogue_ap/         │
       │                │   ├── capture_*.pcap         │
       │                │   ├── stolen_data.log  ←─────┘
       │                │   └── ettercap_*.log         │
       │                └──────────────────────────────┘
```

## Vol de Cookies - Comment ça marche

1. La victime visite un site **HTTP** (non HTTPS)
2. NFQueue intercepte la réponse HTTP
3. JavaScript malveillant est injecté dans la page
4. Le script extrait: cookies, localStorage, sessionStorage
5. Les données sont envoyées au Cookie Capture Server (port 8888)
6. Tout est enregistré dans `/var/log/rogue_ap/stolen_data.log`

### Données Capturées

| Type | Description |
|------|-------------|
| `cookies` | Cookies de session, authentification |
| `localStorage` | Tokens, préférences persistantes |
| `sessionStorage` | Données de session temporaires |
| `URL` | Page visitée |
| `User-Agent` | Navigateur de la victime |

### Limitations

| Fonctionne ✅ | Ne fonctionne pas ❌ |
|--------------|---------------------|
| Sites HTTP | Sites HTTPS (chiffré) |
| Cookies sans flag `Secure` | Cookies avec flag `Secure` |
| Cookies sans flag `HttpOnly` | Cookies `HttpOnly` |

## Captures Générées

| Fichier | Description |
|---------|-------------|
| `/var/log/rogue_ap/capture_*.pcap` | Paquets réseau (Wireshark) |
| `/var/log/rogue_ap/stolen_data.log` | Cookies et données volées |
| `/var/log/rogue_ap/ettercap_*.log` | Logs MITM |
| `/var/log/rogue_ap/nfqueue_*.log` | Paquets modifiés |

## Démonstration Vidéo

La vidéo `demo_rogue_ap.mp4` montre:
1. Lancement du Rogue AP
2. Connexion d'une victime
3. Injection JavaScript dans les pages
4. Capture des cookies en temps réel
5. Analyse des fichiers de capture

## Auteur

Projet réalisé dans le cadre du cours de Sécurité WiFi.

**⚠️ Usage éducatif uniquement - Ne pas utiliser sans autorisation**
