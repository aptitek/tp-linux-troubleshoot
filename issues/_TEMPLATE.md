---
id: "ISSUE-000"
title: "Titre court et precis de l'incident ou du sous-probleme"
module: "M00-module"
type: "incident"
severity: "medium"
status: "open"
assignee: "Prenom NOM (@github)"
---

# ISSUE-000 — Titre court et precis

## 1. Problemes constates & Symptomes (Observation / Instrumentation)

> Regle d'or : ne jamais deviner, toujours mesurer. Collez les messages d'erreur exacts et les sorties brutes des premieres commandes de diagnostic (`systemctl status`, `journalctl`, `ps`, `ls -la`, `ss`, etc.).

- **Contexte** : (A completer)
- **Symptome observe** : (A completer)

```bash
# Commande(s) d'observation et sortie brute
```

## 2. Hypotheses & Journal d'investigation (Impasses incluses !)

> Listez chronologiquement chaque hypothese testee (`H1`, `H2`, ...), y compris les commandes qui ont echoue ou mene a une fausse piste. Expliquez pourquoi chaque piste a ete ecartee ou retenue.

### H1 — (Intitule de la premiere hypothese)

- **Commande(s) testee(s)** :

```bash
# Commande(s) executee(s), y compris erreurs ou impasses
```

- **Resultat & Conclusion** : (Ecartee / Confirmee — pourquoi ?)

### H2 — (Intitule de la deuxieme hypothese)

- **Commande(s) testee(s)** :

```bash
# Commande(s) executee(s)
```

- **Resultat & Conclusion** : (Ecartee / Confirmee — pourquoi ?)

## 3. Cause racine identifiee (Root Cause Analysis)

> Expliquez techniquement et precisement pourquoi la panne se produisait (ou les contraintes architecturales pour un module de construction).

(A completer)

## 4. Solution appliquee & Justification

> Indiquez les commandes exactes, extraits de configuration ou diffs appliques, et justifiez la proprete et la perennite du choix (respect des bonnes pratiques Linux, pas de `chmod 777`).

```bash
# Commandes / extraits de configuration appliques
```

- **Justification technique** : (A completer)

## 5. Verification & Tests de non-recurrence

> Prouvez par des commandes concretes que le probleme est resolu et survit a un rechargement ou redemarrage.

```bash
# Commandes de verification post-resolution et sorties
```

## 6. Divulgation IA & References (Pandoc)

### Usage de l'IA sur ce ticket

> Indiquez soit `Aucun LLM utilise sur ce ticket`, soit le modele utilise, le blocage exact soumis, les pistes proposees (meme erronees) et comment vous les avez validees sur votre VM.

- **Modele utilise** : (Aucun LLM utilise sur ce ticket / Nom du modele)
- **Blocage soumis** : (A completer si applicable)
- **Pistes proposees & validation sur VM** : (A completer si applicable)

### References bibliographiques (`references.bib`)

> Citez toute documentation utilisee avec la syntaxe Pandoc `[@cle_citation]` et declarez chaque cle dans `references.bib` a la racine du depot.

- Exemple : Documentation consulte pour la gestion des services [@man_systemd_service].
