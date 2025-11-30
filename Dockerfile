FROM node:20-slim

RUN apt-get update && apt-get install -y \
    xvfb \
    x11vnc \
    chromium \
    xdotool \
    fonts-liberation \
    fonts-noto-cjk \
    dbus-x11 \
    procps \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY package*.json ./

RUN npm ci --only=production

COPY . .

RUN chmod +x start-vnc.sh

ENV NODE_ENV=production
ENV DISPLAY=:99

EXPOSE 5000

CMD ["node", "server.js"]
