# 🚴 Zwift Offline (zoffline)

> **Émulateur local et serveur autonome pour le simulateur de cyclisme virtuel Zwift.**  
> Permet de rouler dans tous les mondes (Watopia, Londres, Paris, etc.) hors-ligne sans abonnement ni connexion internet active, en redirigeant les requêtes du jeu vers un serveur Python local.

---

## 🎯 Architecture Technique & Fonctionnement

1. **Serveur d'API & Authentification Local (`zwift_offline.py` / `standalone.py`)** :
   - Émule les réponses HTTP/HTTPS et WebSocket des serveurs officiels de Zwift (`/api/auth`, profils de coureurs, physique, bots autonomes).
2. **Redirection Réseau (DNS Spoofing)** :
   - Redirection des domaines officiels Zwift vers `127.0.0.1` via le fichier `hosts` Windows (`C:\Windows\System32\drivers\etc\hosts`) ou via le script `fake_dns.py`.
3. **Chaîne de Confiance SSL (MitM)** :
   - Le jeu communique exclusivement en HTTPS sécurisé. Le certificat racine zoffline (`*.zwift.com`) doit impérativement être installé dans le magasin Windows (`Autorités de certification racines de confiance`) et concaténé à la fin du fichier `cacert.pem` situé dans les données de l'application Zwift.
4. **Synchronisation d'Entraînements** :
   - Intégration de workouts personnalisés, synchronisation avec Intervals.icu et TrainingPeaks.

---

## 🏗️ Structure du Dossier

```
Zwift/
├── Zwift.txt                          # Notes techniques et retour d'expérience sur les builds
├── ZwiftSetup.exe                     # Installateur officiel du client de jeu Zwift
├── zoffline_1.0.165303.exe            # Exécutable binaire standalone du serveur zoffline
├── storage/                           # Données persistantes des profils, mondes et segments
├── zwift-offline-master/              # Code source Python complet du serveur zoffline
│   └── zwift-offline-master/
│       ├── zwift_offline.py           # Moteur principal du serveur d'émulation
│       ├── standalone.py              # Point d'entrée pour la compilation PyInstaller
│       ├── fake_dns.py                # Résolveur DNS local
│       ├── ssl/                       # Scripts de génération et certificats CA
│       ├── protobuf/                  # Définitions Protobuf des paquets réseau Zwift
│       └── requirements.txt           # Dépendances Python
└── README.md                          # Documentation technique
```

---

## 🚀 Procédure d'Installation & Lancement

### 1. Installation du Client Zwift
Exécuter `ZwiftSetup.exe` pour installer le jeu.

### 2. Configuration des Certificats SSL
1. Lancer le script de génération SSL dans `zwift-offline-master/scripts/` ou utiliser le certificat généré par `zoffline`.
2. Importer `cert.crt` dans **Windows > Gérer les certificats d'ordinateur > Autorités de certification racines de confiance**.
3. Ouvrir le fichier `cacert.pem` présent dans le dossier d'installation de Zwift (ex: `C:\Program Files (x86)\Zwift\data\`) et ajouter à la toute fin le contenu texte du certificat `cert.pem`.

### 3. Redirection DNS (`hosts`)
Ajouter les lignes suivantes dans `C:\Windows\System32\drivers\etc\hosts` (avec droits administrateur) :
```text
127.0.0.1 secure.zwift.com
127.0.0.1 us-or-rly101.zwift.com
127.0.0.1 cdn.zwift.com
127.0.0.1 launcher.zwift.com
```

### 4. Démarrage
1. Lancer le serveur zoffline :
   - Soit en double-cliquant sur `zoffline_1.0.165303.exe`.
   - Soit en ligne de commande : `python zwift-offline-master/zwift-offline-master/standalone.py`.
2. Vérifier que la console indique que le serveur écoute.
3. Lancer directement l'exécutable du jeu : `ZwiftApp.exe` (**ne pas lancer `ZwiftLauncher.exe`**).

---

## ⚠️ Problèmes Identifiés & Solutions (Extrait de `Zwift.txt`)

1. **Incompatibilité de Version (Build Mismatch)** :
   - *Problème* : Le serveur zoffline gère par défaut la build **1.114.0 (161738)** alors que les installations récentes de Zwift sont en build **1.121.0 (165303)**, provoquant l'erreur `Z110` ou des rejets de connexion.
   - *Solution* : Utiliser l'exécutable compilé adapté `zoffline_1.0.165303.exe` présent dans ce dossier ou rétrograder les binaires de jeu vers la build 161738.
2. **Contournement du Launcher** :
   - `ZwiftLauncher.exe` tente impérativement d'interroger les serveurs de mise à jour cloud. Pour jouer hors-ligne, créer un raccourci direct vers `ZwiftApp.exe`.
3. **Erreurs SSL (`SSLEOFError` / `unknown ca`)** :
   - Indique que le bundle `cacert.pem` du jeu ne reconnaît pas le certificat local. Répéter l'étape d'injection du certificat racine.

---

## 🤖 Guide de Reprise pour une IA

Si vous devez faire évoluer ce système :
1. **Actualisation des Définitions Protobuf (`protobuf/`)** :
   - Lors des mises à jour majeures du protocole réseau Zwift, inspecter les trames UDP/TCP avec Wireshark et recompiler les fichiers `.proto` avec `protoc`.
2. **Script d'Automatisation 1-Clic (`setup_offline.ps1`)** :
   - Développer un script PowerShell automatisant l'écriture dans le fichier `hosts`, l'installation du certificat dans le magasin Windows et le patch automatique du fichier `cacert.pem`.
3. **Génération de Fichiers FIT & Strava Export** :
   - Permettre l'exportation directe des fichiers `.fit` d'activités enregistrées hors-ligne pour les synchroniser manuellement avec Strava ou Garmin Connect.
