# TP Noté — Administration Système Linux (Autonomie)

> **Environnement cible** : Machine virtuelle **Elementary OS** (base Ubuntu/Debian) sous **VirtualBox**.
> **Durée** : 2 demi-journées encadrées + temps personnel.

---

## 1. Modalités Administratives Obligatoires

1. **Composition des groupes (1 à 3 personnes MAXIMUM)** :
   - Vous travaillez seul, en binôme ou en trinôme (**3 personnes grand maximum**).
   - Un seul dépôt GitHub (fork de la branche `main` de ce dépôt) par groupe.
2. **Identification structurée obligatoire (`TEAM.yml` + `README.md`)** :
   - Dès le clonage, lancez `./tp-cli init-team` pour renseigner le **NOM (en MAJUSCULES)**, le **Prénom** et le **pseudo GitHub** de chaque membre.
   - Cela génère `TEAM.yml` (repris automatiquement en en-tête de votre `README.md`), `references.bib` et votre tableau de bord `README.md`.
   - **Blocage technique** : les commandes `deploy`, `new-issue`, `check` et `collect` **refusent de s'exécuter** tant que `TEAM.yml` est absent, incomplet, contient des valeurs d'exemple ou dépasse 3 membres.
3. **Date limite de rendu (Deadline impérative)** :
   - Le rendu final (`git push` sur votre fork GitHub) doit être effectué **au plus tard le dimanche 3 janvier 2027 à 23h59 (heure de Paris)**.
   - **L'horodatage Git fait foi.** Tout commit poussé après cette date est considéré comme hors délai.
4. **Sécurité VirtualBox (Snapshot)** :
   - **Avant chaque `./tp-cli deploy`**, prenez un **Snapshot VirtualBox** (*Machine → Prendre un instantané*) afin de pouvoir revenir proprement à un état sain en cas de mauvaise manipulation système.

---

## 2. Méthodologie : Issue Tracker Local (`issues/`), Transparence IA & Citations Pandoc

L'évaluation porte autant sur votre **démarche d'ingénierie** que sur le résultat technique final. Vous ne rendez pas un rapport monolithique, mais un **Issue Tracker local en Markdown** dans `issues/`.

### 2.1 Organisation du dépôt de rendu

- **`README.md`** (généré par `init-team`, synchronisé via `./tp-cli sync-readme`) : sert de **Tableau de Bord (Dashboard)** contenant l'identification du groupe, votre graine déterministe, l'index cliquable de tous vos tickets `issues/NNN-*.md` et votre bilan réflexif.
- **`issues/NNN-slug-du-probleme.md`** : **au moins un ticket numéroté par problème ou sous-problème rencontré** (ex. `issues/001-nginx-port-bind-error.md`, `issues/002-logrotate-var-log-saturation.md`). Créez chaque ticket via `./tp-cli new-issue` à partir du modèle officiel `issues/_TEMPLATE.md`.

### 2.2 Structure obligatoire d'un ticket (`issues/_TEMPLATE.md`)

Chaque fiche contient un frontmatter YAML (`id`, `title`, `module`, `type`, `severity`, `status`, `assignee`) et **6 sections obligatoires** :

1. **Problèmes constatés & Symptômes (Observation / Instrumentation)** : messages d'erreur exacts et sorties brutes de vos premières commandes (`systemctl status`, `journalctl`, `ps`, `ls -la`, `ss`, etc.). *Règle d'or : ne jamais deviner, toujours mesurer.*
2. **Hypothèses & Journal d'investigation (Impasses incluses !)** : liste chronologique des hypothèses testées (`H1`, `H2`...), **toutes les commandes exécutées — y compris celles qui ont échoué ou mené à une fausse piste**, et pourquoi chaque piste a été écartée ou retenue.
   - **Attention** : un ticket « magique » donnant directement la solution sans traces d'observation ni tâtonnement perd la majorité des points méthodologiques.
3. **Cause racine identifiée (Root Cause Analysis)** : explication technique précise du mécanisme de panne (ou des choix d'architecture pour un module de construction).
4. **Solution appliquée & Justification** : commandes exactes, extraits de configuration/diffs, et justification de la propreté/pérennité (pas de `chmod 777`, respect des bonnes pratiques Linux).
5. **Vérification & Tests de non-récurrence** : commandes prouvant que le système fonctionne et survit à un rechargement ou redémarrage.
6. **Divulgation IA & Références bibliographiques (Pandoc)**.

### 2.3 Politique d'usage des LLM (Autorisé en tuteur, Divulgation obligatoire)

L'usage d'un assistant IA (LLM) en **tuteur pédagogique** est autorisé, mais **strictement encadré** :

- Dans **chaque ticket** `issues/NNN-*.md`, vous devez indiquer soit `Aucun LLM utilisé sur ce ticket`, soit :
  - le modèle utilisé ;
  - le **blocage exact** soumis à l'IA ;
  - les pistes proposées (même erronées) et comment vous les avez vérifiées sur votre VM.
- Il est interdit de faire exécuter la résolution ou rédiger les tickets à votre place, ou d'inventer de faux logs/impasses.

### 2.4 Sources documentaires & Bibliographie Pandoc (`references.bib`)

Toute documentation externe utilisée (`man`, Ubuntu/Debian Docs, ArchWiki, StackExchange, billets techniques) doit être :

1. Citée dans le corps du ticket avec la syntaxe Pandoc `[@cle_citation]`.
2. Déclarée dans **`references.bib`** (format BibTeX/BibLaTeX) à la racine du dépôt.

La commande `./tp-cli collect` vérifie automatiquement que chaque clé `[@...]` utilisée dans `issues/*.md` et `README.md` existe bien dans `references.bib`.

---

## 3. Commandes du CLI (`./tp-cli`)

```bash
./tp-cli init-team                                              # 1. Identifier le groupe (1-3 membres)
./tp-cli list                                                   # 2. Voir les 9 modules, étoiles et points
./tp-cli deploy M01                                             # 3. Déployer un module (graine propre à l'équipe)
./tp-cli new-issue --module M01 --type incident --severity low "Liens casses"
./tp-cli sync-readme                                            # Synchroniser l'index des tickets dans README.md
./tp-cli check [M01..M09]                                       # Vérifier l'état final (score technique indicatif)
./tp-cli collect                                                # Valider le rendu et générer l'empreinte avant push
```

> **Graine déterministe d'équipe** : à partir de `TEAM.yml`, `./tp-cli` dérive automatiquement des identifiants uniques à votre groupe (`TEAM_TAG`, port Web `TEAM_PORT`, utilisateur `tpops_*`, groupe `tpaudit_*`, unité `tp-worker-*`, etc.).

---

## 4. Catalogue Modulaire Étoilé (Total : 30,0 points — Parcours à la carte)

Le catalogue totalise **30,0 points** : vous choisissez librement vos modules pour viser 20/20 (et au-delà jusqu'à **25/20 avec bonus** selon la qualité méthodologique de vos tickets).

| ID | Difficulté | Points | Thème |
| :--- | :--- | :--- | :--- |
| **M01** | `⭐` | 1.5 pts | Commandes de base, Arborescence & Liens symboliques |
| **M02** | `⭐⭐` | 3.0 pts | Ligne de commande avancée, Pipes, Variables & Nested Commands |
| **M03** | `⭐⭐` | 3.0 pts | Gestion des Processus (fuites, CPU, signaux, `nice`) |
| **M04** | `⭐⭐⭐` | 4.5 pts | Utilisateurs, Permissions avancées & `/etc/pam.d/` |
| **M05** | `⭐⭐` | 3.0 pts | Construction : Service Web Nginx & VirtualHost |
| **M06** | `⭐⭐` | 3.0 pts | Analyse de Logs (`journalctl`, `/var/log`) & `logrotate` |
| **M07** | `⭐⭐` | 3.0 pts | Scripting Bash défensif & Automatisation `cron` |
| **M08** | `⭐⭐⭐` | 4.5 pts | Systemd sévère : Unité critique défaillante |
| **M09** | `⭐⭐⭐` | 4.5 pts | Session Graphique & Audio : Wayland & PipeWire |

### Détail des missions par module

- **M01 — Arborescence & Liens symboliques (`⭐`, 1.5 pts)** : Dans `/opt/tp-linux/<TEAM_TAG>/m01/`, réparez les liens symboliques cassés (`current` vers la version valide `releases/v2`, et `etc_link` vers sa configuration `app.conf`), puis nettoyez les fichiers temporaires `*.tmp` de `staging/` sans supprimer `keep.conf`.
- **M02 — Pipes, Variables & Commandes imbriquées (`⭐⭐`, 3.0 pts)** : À partir de `/opt/tp-linux/<TEAM_TAG>/m02/raw_events.log`, sans éditeur interactif, utilisez pipelines (`grep`, `sed`/`awk`, `sort`, `uniq`), variables et substitutions `$(...)` pour produire `top_errors.txt` (classement des hôtes en `LEVEL=ERROR` uniquement, sans `INFO`) et `summary.env` (`TOTAL_ERRORS=...`, `TOP_HOST=...`, `TEAM_TAG=...`).
- **M03 — Gestion des Processus (`⭐⭐`, 3.0 pts)** : Identifiez le processus fou (`runaway_<TEAM_TAG>.sh`) dans `/opt/tp-linux/<TEAM_TAG>/m03/`, arrêtez-le proprement (sans tuer le worker légitime `worker_keep_<TEAM_TAG>.sh`, que vous pouvez ajuster avec `renice`) et consignez le PID arrêté ainsi que le signal utilisé (`SIGTERM`/`SIGKILL`) dans `postmortem.txt`.
- **M04 — Utilisateurs, Permissions avancées & PAM (`⭐⭐⭐`, 4.5 pts)** : Auditez et durcissez `/opt/tp-linux/<TEAM_TAG>/m04/` : activez SGID + Sticky bit (`3770`) sur `shared_drop` (aucun accès « others »), retirez le bit SUID dangereux de `bin/helper_tool` (`0750`), protégez `secrets/vault.key` (`0640`/`0600`), puis corrigez la règle bloquante dans `/etc/pam.d/tp-gate-<TEAM_TAG>` (ne modifiez jamais `common-auth`).
- **M05 — Construction : Service Web Nginx (`⭐⭐`, 3.0 pts)** : Installez `nginx` (`sudo apt install -y nginx`), durcissez les permissions de `/var/www/tp-<TEAM_TAG>/` (`0755` / `0644`, aucun `o+w`), créez et activez le VirtualHost `/etc/nginx/sites-available/tp-<TEAM_TAG>.conf` (lié dans `sites-enabled/`) écoutant sur votre port d'équipe `<TEAM_PORT>`, et vérifiez la réponse HTTP 200.
- **M06 — Logs & Logrotate (`⭐⭐`, 3.0 pts)** : Inspectez le journal saturant `/var/log/tp-noisy-<TAG4>/app.log`, identifiez le code d'erreur racine (`ERR_DISK_FLOOD_*`) et consignez-le dans `/opt/tp-linux/<TEAM_TAG>/m06/diagnosis.txt`, puis créez et testez (`logrotate -d` et `logrotate -f`) la règle `/etc/logrotate.d/tp-noisy-<TAG4>` (`rotate`, `compress`, `missingok`, `notifempty`, `copytruncate`).
- **M07 — Scripting Bash & Cron (`⭐⭐`, 3.0 pts)** : Écrivez le script défensif exécutable `/opt/tp-linux/<TEAM_TAG>/m07/tp-backup-<TAG4>.sh` (`#!/usr/bin/env bash`, `set -euo pipefail`, `PATH` explicite) archivant `source_data/` en `.tar.gz` dans `backups/` avec journalisation dans `backup.log`. Planifiez-le proprement dans `/etc/cron.d/tp-backup-<TAG4>` (droits `0644`, aucun `g+w`/`o+w`) et exécutez un test réel.
- **M08 — Systemd sévère (`⭐⭐⭐`, 4.5 pts)** : Diagnostiquez l'unité défaillante `/etc/systemd/system/tp-worker-<TAG4>.service` (`systemctl status`, `journalctl -u`, `systemd-analyze verify`), corrigez ses dépendances fantômes, son utilisateur, son `EnvironmentFile=/etc/default/tp-worker-<TAG4>`, son `ExecStart` et sa politique `Restart=on-failure`, puis rechargez et démarrez le service jusqu'à obtenir `status.out` valide.
- **M09 — Wayland & PipeWire (`⭐⭐⭐`, 4.5 pts)** : Diagnostiquez la panne de session utilisateur (les TTY et terminaux restent pleinement fonctionnels) en inspectant `~/.config/environment.d/99-tp-wayland-<TEAM_TAG>.conf` et `systemctl --user` (`tp-pipewire-bridge-<TEAM_TAG>.service`), réparez les variables d'environnement et l'unité masquée, puis consignez le résultat (`XDG_RUNTIME_DIR=/run/user/...` et `PIPEWIRE_OK_<TEAM_TAG>`) dans `/opt/tp-linux/<TEAM_TAG>/m09/session_check.txt`.

---

## 5. Checklist avant le `git push` final

1. Tous les modules traités passent `./tp-cli check`.
2. Chaque problème/sous-problème possède un ticket complet dans `issues/NNN-*.md` (aucun `(A completer)` restant, hypothèses et impasses incluses, divulgation IA remplie).
3. Toutes les citations `[@cle]` sont déclarées dans `references.bib`.
4. `./tp-cli collect` réussit sans erreur et génère `.tp-evidence/collect-<TEAM_TAG>.json`.
5. Votre `README.md` est à jour (membres, index des issues, bilan réflexif).
6. Vous poussez sur votre dépôt GitHub **avant le dimanche 3 janvier 2027 à 23h59 (heure de Paris)**.
