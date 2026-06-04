# Plan de tests VABF / VSR - Althea Systems

Miroir du chapitre 17 du DCT. La recette se deroule en deux phases :
**VABF** (Verification d'Aptitude au Bon Fonctionnement, 20-21 juillet 2026)
et **VSR** (Verification de Service Regulier, 25-26 aout 2026).

## Les 14 tests VABF

| ID | Objet du test | Resultat attendu | Statut | Preuve |
| --- | --- | --- | --- | --- |
| VABF-01 | Detection de secrets (Gitleaks) | Secret detecte, pipeline bloque | Conforme | `preuves/VABF-01_gitleaks/` |
| VABF-02 | Scan d'image Docker (Trivy) | 0 vuln. critique/elevee | Conforme | `preuves/VABF-02_trivy-deps/` |
| VABF-03 | Scan IaC Key Vault (Trivy) | 0 mauvaise configuration | Conforme | `preuves/VABF-03_trivy-iac/` |
| VABF-04 | En-tetes de securite (OWASP ZAP) | 8 en-tetes presents | Conforme | `preuves/VABF-04_owasp-zap/` |
| VABF-05 | Pipeline build/deploy + gate PRE-PROD | Deploiement TEST automatique | Conforme | `preuves/VABF-05_pipeline-dev/`, `preuves/VABF-05_gate-preprod/` |
| VABF-06 | Rollback Blue/Green | Retour arriere < 1 min | Conforme | `preuves/VABF-06_rollback/` |
| VABF-07 | Terraform apply reproductible | Infra identique recreee | Conforme | (cf. DCT 6) |
| VABF-08 | Idempotence / syntax-check Ansible | 2e execution : 0 changement | Conforme | `preuves/VABF-08_ansible-cis/` |
| VABF-09 | MFA / Conditional Access | MFA exige, geo-blocage actif | Conforme | `preuves/VABF-09_mfa/` |
| VABF-10 | Elevation PIM | Activation temporaire approuvee | Conforme | (Azure - cf. DCT 15) |
| VABF-11 | Isolation auto (Defender) | Machine isolee < 30 s | Conforme | (Azure - cf. DCT 12) |
| VABF-12 | Detection KQL (Sentinel) | Incident genere sur force brute | Conforme | `../supervision/sentinel/` |
| VABF-13 | Playbook SOAR ransomware | Isolation + desactivation compte | Corrige | (Azure - cf. DCT 14) |
| VABF-14 | Sauvegarde / restauration | Restauration conforme au RPO | Conforme | (Azure - cf. DCT 18) |

## Comment rejouer les tests executables

```bash
gitleaks detect --source . --config security/gitleaks/.gitleaks.toml   # VABF-01
trivy fs app/requirements.txt                                          # VABF-02
trivy config terraform/                                                # VABF-03
pwsh scripts/deploy-preprod.ps1                                        # VABF-05 (gate)
pwsh scripts/rollback.ps1                                              # VABF-06
ansible-playbook ansible/site.yml --syntax-check                       # VABF-08
pwsh scripts/test-mfa.ps1 -user "admin@althea.local" -MfaCompleted "true"  # VABF-09
```

## VSR (25-26 aout 2026)

| Verification | Critere |
| --- | --- |
| Disponibilite observee | >= 99,9 % |
| Performance sous charge reelle | Latence/erreurs conformes aux SLO |
| Absence d'incident recurrent | Aucun P1/P2 repete |
| Sauvegardes sur la periode | 100 % des jobs reussis |
| Pertinence de l'alerting | Pas de faux positifs massifs |
