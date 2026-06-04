# ===================================================================
# Image front Althea Systems  -  cf. DCT chap. 4 et 10.4
# Image minimale + utilisateur non-root (corrige le controle Trivy DS002)
# ===================================================================
FROM nginx:1.27-alpine

LABEL maintainer="equipe-devops@althea.local" \
      projet="Althea Systems" \
      conformite="HDS-RGPD"

# Configuration nginx durcie (8 en-tetes de securite - cf. DCT 11.4)
COPY app/nginx.conf /etc/nginx/conf.d/default.conf
# Contenu applicatif statique
COPY app/index.html /usr/share/nginx/html/index.html

# Utilisateur non-root (l'image nginx-alpine fournit deja 'nginx')
RUN chown -R nginx:nginx /usr/share/nginx/html /var/cache/nginx \
    && chmod -R 0550 /usr/share/nginx/html
USER nginx

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s CMD wget -q -O- http://localhost:8080/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
