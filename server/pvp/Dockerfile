FROM python:3.12-slim

WORKDIR /app
COPY app.py arena.py ed25519.py ./

ENV OLYMPUS_PVP_HOST=0.0.0.0
ENV OLYMPUS_PVP_TRUST_PROXY=1
ENV OLYMPUS_PVP_CORS_ORIGIN=*
ENV OLYMPUS_PVP_DB=/data/pvp.sqlite3

RUN mkdir -p /data
EXPOSE 8765

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s \
  CMD python3 -c "import urllib.request, os; p=os.environ.get('PORT', os.environ.get('OLYMPUS_PVP_PORT', '8765')); urllib.request.urlopen(f'http://127.0.0.1:{p}/health')" || exit 1

CMD ["python3", "app.py"]
