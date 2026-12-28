# Construire depuis la racine : docker build -f ms-notifications/Dockerfile -t ms-notifications .
FROM node:22-slim AS build
WORKDIR /app/ms-notifications
COPY ms-notifications/package*.json ./
RUN npm ci --omit=dev

FROM node:22-slim
ENV NODE_ENV=production
# npm est inutile à l'exécution (moins de vulnérabilités)
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
WORKDIR /app/ms-notifications
COPY --from=build /app/ms-notifications/node_modules ./node_modules
COPY ms-notifications/package.json ./
COPY ms-notifications/src ./src
COPY proto /app/proto
RUN mkdir /app/data && chown node:node /app/data
ENV DATA_DIR=/app/data HEALTH_PORT=8080
USER node
EXPOSE 50053 8080
CMD ["node", "src/index.js"]
