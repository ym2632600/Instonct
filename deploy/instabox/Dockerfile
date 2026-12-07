FROM python:3.12-slim-bookworm

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HOME=/data

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl ffmpeg espeak-ng tesseract-ocr pandoc poppler-utils \
    imagemagick chromium xvfb openbox x11vnc novnc websockify fonts-liberation \
    && rm -rf /var/lib/apt/lists/*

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
