# Supervision - Grafana / Prometheus / Azure Monitor

Tableaux de bord de supervision decrits au chapitre 16 du DCT.

- **infra-overview.json** : CPU / RAM / disque des VM (Prometheus)
- **slo-dashboard.json**  : disponibilite et latence (SLI/SLO)
- Alerting route vers Microsoft Teams (cf. DCT 16.3)

> Les fichiers JSON des dashboards sont exportes depuis Grafana
> (Share > Export) et versionnes ici. Voir les preuves dans
> `recette/preuves/` et les captures du chapitre 16.
