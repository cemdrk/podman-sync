FROM debian:trixie-slim

RUN apt-get update && apt-get install -y curl ca-certificates && \
    curl -fsSL https://deb.nodesource.com/setup_24.x | bash - && \
    apt-get install -y nodejs && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

RUN groupadd -g 2001 appuser && \
    useradd -m -s /bin/bash -u 2001 -g 2001 appuser

WORKDIR /app

COPY ./src /app

RUN npm install

RUN chown -R appuser:appuser /app

USER appuser

CMD node --watch index.js
