# Althea Systems — Volet Gouvernance & DevOps

> Dépôt de code, de configuration et de **preuves de recette (VABF / VSR)** du projet d'étude
> *Bachelor Systèmes, Réseaux & Cloud* — SUP DE VINCI.
> Ce dépôt accompagne le **Dossier de Conception Technique (DCT)** rendu au format PDF.

**Équipe :** A. Fidalgo · H. Bin Asim · I. El Jadil · J. Gonzalez
**Périmètre de ce dépôt :** chaîne DevOps & DevSecOps (Git, Docker, CI/CD, Terraform, Ansible, scans de sécurité) et preuves de la campagne de recette.

---

## 1. Comment lire ce dépôt

Chaque brique technique du DCT possède ici son **code source réel** (fonctionnel) et ses **preuves d'exécution** (captures, logs, rapports). Pour vérifier un test, ouvrir le dossier `recette/preuves/<test>/` correspondant et se reporter au chapitre du DCT indiqué dans le tableau § 4.

```bash
# Cloner
git clone https://github.com/<organisation>/althea-devops.git
cd althea-devops

# Lancer un test localement (exemples)
gitleaks detect --source . --config security/gitleaks/.gitleaks.toml   # VABF-01
trivy fs app/requirements.txt                                          # VABF-02
trivy config terraform/                                                # VABF-03
ansible-playbook ansible/site.yml --syntax-check                       # VABF-08
```

---

## 2. Arborescence du dépôt

```
althea-devops/
├── README.md                      # ce fichier
├── .gitignore
│
├── app/                           # application web de test (preuve OWASP / déploiement)
│   ├── index.html
│   └── requirements.txt
│
├── docker/
│   ├── Dockerfile                 # image nginx:alpine
│   └── Dockerfile.broken          # image volontairement cassée (test rollback)
│
├── pipeline/
│   └── azure-pipelines.yml        # CI/CD complet (cf. DCT Annexe A)
│
├── terraform/                     # Infrastructure as Code (cf. DCT Annexe C)
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
│
├── ansible/                       # configuration & hardening CIS (cf. DCT Annexe B)
│   ├── site.yml
│   └── roles/
│
├── security/
│   ├── gitleaks/.gitleaks.toml    # règle de détection de secret
│   └── zap/zap-report.html        # rapport OWASP ZAP exporté
│
├── scripts/                       # scripts de test et de déploiement
│   ├── deploy-preprod.ps1         # gate d'approbation PRÉ-PROD
│   ├── test-mfa.ps1
│   └── rollback.ps1
│
├── identity/
│   └── mfa-policy.json            # politique MFA / accès conditionnel
│
├── supervision/                   # dashboards & règles (Grafana / Sentinel KQL)
│
└── recette/                       # === PREUVES DE RECETTE ===
    ├── PLAN-DE-TESTS.md           # les 14 tests VABF + VSR (miroir du DCT §17)
    └── preuves/
        ├── VABF-01_gitleaks/      # 4 captures
        ├── VABF-02_trivy-deps/    # 5 captures
        ├── VABF-03_trivy-iac/     # 5 captures
        ├── VABF-04_owasp-zap/     # 7 captures + zap-report.html
        ├── VABF-05_pipeline-dev/  # 6 captures
        ├── VABF-05_gate-preprod/  # 6 captures (validation humaine)
        ├── VABF-06_rollback/      # 7 captures
        ├── VABF-08_ansible-cis/   # 3 captures
        └── VABF-09_mfa/           # 4 captures
```

> **Astuce de nommage :** dans chaque dossier de preuve, préfixer les fichiers par un numéro
> d'ordre (`01_config.png`, `02_execution.png`, `03_resultat.png`…) pour conserver la lecture
> chronologique : **mise en place → exécution → résultat**.

---

## 3. Tests réellement exécutés vs simulés

Conformément à la méthodologie « réel vs simulé » du DCT (§ 1.3), les tests ci-dessous ont été
**réellement exécutés** car ils produisent des preuves concrètes (logs, sorties console, rapports)
sans nécessiter de ressources Azure facturées :

| Réellement exécuté (preuves dans ce dépôt) | Documenté dans le DCT (services Azure temps réel) |
| --- | --- |
| VABF-01 Gitleaks, VABF-02 / VABF-03 Trivy, VABF-04 OWASP ZAP | VABF-10 Élévation PIM |
| VABF-05 Pipeline + gate PRÉ-PROD, VABF-06 Rollback | VABF-11 Isolation Defender |
| VABF-08 Ansible (syntax-check / CIS), VABF-09 MFA | VABF-12 Détection KQL Sentinel |
|  | VABF-13 Playbook SOAR · VABF-14 Sauvegarde/restauration |

---

## 4. Traçabilité : test → preuve → chapitre du DCT

| Test | Objet | Dossier de preuve | Chapitre DCT |
| --- | --- | --- | --- |
| **VABF-01** | Détection de secret (Gitleaks) | `recette/preuves/VABF-01_gitleaks/` | § 9.3 |
| **VABF-02** | Scan des dépendances (Trivy fs) | `recette/preuves/VABF-02_trivy-deps/` | § 10.2 |
| **VABF-03** | Scan de configuration IaC (Trivy) | `recette/preuves/VABF-03_trivy-iac/` | § 10.5 |
| **VABF-04** | En-têtes de sécurité (OWASP ZAP) | `recette/preuves/VABF-04_owasp-zap/` | § 11.3 – 11.5 |
| **VABF-05** | Déploiement pipeline DEV | `recette/preuves/VABF-05_pipeline-dev/` | § 5.2 |
| **VABF-05** | Gate d'approbation PRÉ-PROD | `recette/preuves/VABF-05_gate-preprod/` | § 5.4 |
| **VABF-06** | Rollback automatique (Blue/Green) | `recette/preuves/VABF-06_rollback/` | § 5.6 |
| **VABF-08** | Idempotence / syntax-check Ansible | `recette/preuves/VABF-08_ansible-cis/` | § 7.2 – 7.3 |
| **VABF-09** | MFA / accès conditionnel | `recette/preuves/VABF-09_mfa/` | § 15.3 |

> ⚠️ **Cohérence de numérotation** — les identifiants ci-dessus sont alignés sur le tableau
> **§ 17.1 du DCT**. Les anciennes captures portaient une numérotation différente
> (« VABF-07 rollback » → **VABF-06**, « VABF-08 MFA » → **VABF-09**, « VABF-14 Ansible » → **VABF-08**).
> Utiliser **une seule** numérotation partout (dépôt + DCT) avant le rendu.

---

## 5. Convention Git

- **Branches :** `main` (stable) · `develop` · `feature/*` · `fix/*` (cf. DCT § 3.1)
- **Commits :** Conventional Commits — `feat:`, `fix:`, `docs:`, `ci:`, `test:`, `chore:`
- **Aucun secret en clair** dans l'historique (vérifié par Gitleaks, cf. VABF-01)

---

*Confidentiel — usage interne / pédagogique · Juin 2026*
