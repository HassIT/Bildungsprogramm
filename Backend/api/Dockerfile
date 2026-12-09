FROM node:22-alpine

WORKDIR /app

# Nur Produktions-Abhängigkeiten installieren
COPY package*.json ./
RUN npm ci --omit=dev

COPY src ./src

ENV NODE_ENV=production
ENV API_PORT=4000

EXPOSE 4000

USER node

CMD ["node", "src/index.js"]
