# ---------- Etape 1 : build (installe les dependances) ----------
FROM python:3.12-slim AS build
WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# ---------- Etape 2 : runtime (image finale, plus petite) ----------
FROM python:3.12-slim
# Jour 3 : l'image porte sa version (docker build --build-arg APP_VERSION=1.1.0 ...)
ARG APP_VERSION=1.0.0
LABEL org.opencontainers.image.title="quicknotes" \
      org.opencontainers.image.version="${APP_VERSION}"
# Bonne pratique securite : ne pas tourner en root
RUN useradd --create-home --uid 10001 appuser
WORKDIR /app
COPY --from=build /install /usr/local
COPY app.py .
# UID numerique : Kubernetes peut verifier runAsNonRoot sans connaitre /etc/passwd
USER 10001:10001
ENV APP_PORT=8000 \
    APP_VERSION=${APP_VERSION} \
    PYTHONDONTWRITEBYTECODE=1
EXPOSE 8000
# Le healthcheck interroge /health (python est deja dans l'image, pas besoin de curl)
HEALTHCHECK --interval=10s --timeout=3s --retries=3 \
  CMD ["python", "-c", "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://localhost:8000/health').status==200 else 1)"]
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "app:app"]
