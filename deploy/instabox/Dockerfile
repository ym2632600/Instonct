FROM python:3.12-slim-bookworm

ARG TARGETARCH
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HOME=/data \
    LIGHTPANDA_BIN=/usr/local/bin/lightpanda

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl ffmpeg espeak-ng tesseract-ocr pandoc poppler-utils \
    imagemagick chromium xvfb openbox x11vnc novnc websockify fonts-liberation \
    && rm -rf /var/lib/apt/lists/*

# Lightpanda currently publishes an x86_64 Linux build. Keep it optional so
# ARM builds and upstream release outages still produce a usable image.
RUN if [ "$TARGETARCH" = "amd64" ]; then \
      curl -fsSL --retry 2 -o /usr/local/bin/lightpanda \
        https://github.com/lightpanda-io/browser/releases/download/nightly/lightpanda-x86_64-linux \
      && chmod 0755 /usr/local/bin/lightpanda \
      || echo "Lightpanda download unavailable; browser MCP tasks will report it as unavailable."; \
    else echo "No bundled Lightpanda binary for $TARGETARCH; browser MCP tasks are disabled."; fi

RUN useradd --create-home --uid 10001 --shell /usr/sbin/nologin instonct \
    && mkdir -p /app /data/bots /data/exports /data/recus /data/lightpanda \
    && chown -R instonct:instonct /app /data

WORKDIR /app
COPY bots/telegram-search/requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt
COPY bots/telegram-search/bot.py ./bot.py
COPY bots/telegram-search/instonct ./instonct

USER instonct
VOLUME ["/data"]
CMD ["python", "bot.py"]
