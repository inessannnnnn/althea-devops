# OWASP ZAP - Audit de securite web (DAST)

Le rapport `zap-report.html` est genere a chaque execution du stage DAST
du pipeline (DCT chap. 11). Le rapport exporte lors de la recette est
disponible dans `recette/preuves/VABF-04_owasp-zap/`.

Commande (baseline scan) :

    docker run --rm -v $(pwd):/zap/wrk owasp/zap2docker-stable \
      zap-baseline.py -t https://staging.althea.local -r zap-report.html -I
