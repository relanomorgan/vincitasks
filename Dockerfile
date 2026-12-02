# ---------- Étape 1 : build ----------
# Installe les dépendances Python dans /install
FROM python:3.12-slim AS build

WORKDIR /build

# On copie d'abord UNIQUEMENT requirements.txt :
# tant que ce fichier ne change pas, Docker réutilise la couche
# "pip install" en cache, même si le code de l'application change.
COPY requirements.txt .

RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# ---------- Étape 2 : image finale ----------
FROM python:3.12-slim

# Correctifs de sécurité des paquets système de l'image de base (ex. CVE-2026-124851 sur libzstd1)
RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*

# Utilisateur non root dédié à l'application (UID 10001)
RUN useradd --uid 10001 --no-create-home --shell /usr/sbin/nologin vincitasks

# On récupère uniquement les dépendances installées à l'étape build
COPY --from=build /install /usr/local

WORKDIR /app

# Le code est copié en dernier : c'est ce qui change le plus souvent
COPY app/ ./app/
COPY wsgi.py .

# Version passée au build (docker build --build-arg APP_VERSION=1.2.0)
# puis recopiée dans une variable d'environnement lue par l'application
ARG APP_VERSION=0.0.0-dev
ENV APP_VERSION=${APP_VERSION}

# Base SQLite dans /tmp : seul dossier où l'utilisateur non root peut écrire
ENV VINCITASKS_DB=/tmp/vincitasks.db

USER 10001

EXPOSE 8000

# Docker appelle /health toutes les 30 s ; 3 échecs d'affilée => conteneur "unhealthy"
# (python est utilisé car curl n'est pas présent dans l'image slim)
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/health', timeout=2)" || exit 1

CMD ["gunicorn", "-b", "0.0.0.0:8000", "wsgi:app"]
