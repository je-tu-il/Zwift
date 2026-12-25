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

## 🚀 Installation en une fois

1. Compiler l'installeur : `installeur\compiler.bat` (demande Inno Setup 6), ce qui crée `installeur\sortie\ZwiftOffline-Setup.exe`.
2. Lancer `ZwiftOffline-Setup.exe`. Il installe le serveur, le certificat, la redirection `hosts` et les raccourcis.
3. Utiliser le raccourci **Zwift Offline** : il démarre le serveur, puis le jeu, et arrête le serveur à la fin.

Pour rejouer en ligne : menu Démarrer › **Revenir à Zwift en ligne**. Désinstaller remet aussi tout en place, en gardant vos progrès dans `C:\ProgramData\ZwiftOffline`.

### Kit complet sans Internet

Le jeu Zwift appartient à Zwift Inc. : il n'est ni inclus ni à redistribuer. Pour votre usage, posez à côté du Setup :

```
ZwiftOffline-Setup.exe
Zwift\            copie de C:\Program Files (x86)\Zwift d'un PC où le jeu est à jour
storage\          facultatif : vos progrès zoffline
```

Le Setup les copie si Zwift n'est pas déjà installé. Avec `ZwiftSetup.exe` à la place du dossier, il lance l'installation officielle (Internet requis la première fois).

### Home-trainer Tacx

Le home-trainer se connecte directement au jeu, en Bluetooth ou ANT+ : le serveur local n'intervient pas. Un modèle reconnu par Zwift en ligne l'est donc aussi hors-ligne. ANT+ demande une clé USB. Non testé avec un appareil réel.

### iPhone et iPad

Pas d'IPA : il faudrait déchiffrer et modifier l'application de Zwift, ce que ce projet ne fait pas. zoffline ne documente que Windows, macOS, Linux (serveur) et Android.

### Sécurité

Le certificat installé ne vaut que pour `*.zwift.com`, mais sa clé privée est publique (elle est fournie par zoffline). Utilisez **Revenir à Zwift en ligne** avant toute connexion à votre vrai compte. Le serveur n'écoute que sur ce PC.

### Tests

`powershell -ExecutionPolicy Bypass -File installeur\tests\test.ps1` : essaie la configuration sur des fichiers temporaires.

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
2. **Installeur** : fait, voir `installeur/`.
3. **Génération de Fichiers FIT & Strava Export** :
   - Permettre l'exportation directe des fichiers `.fit` d'activités enregistrées hors-ligne pour les synchroniser manuellement avec Strava ou Garmin Connect.
