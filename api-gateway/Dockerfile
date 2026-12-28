# Construire depuis la racine : docker build -f api-gateway/Dockerfile -t api-gateway .
FROM node:22-slim AS build
WORKDIR /app/api-gateway
COPY api-gateway/package*.json ./
RUN npm ci --omit=dev

FROM node:22-slim
ENV NODE_ENV=production
# npm est inutile à l'exécution (moins de vulnérabilités)
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
WORKDIR /app/api-gateway
COPY --from=build /app/api-gateway/node_modules ./node_modules
COPY api-gateway/package.json ./
COPY api-gateway/src ./src
COPY proto /app/proto
COPY frontend /app/frontend
USER node
EXPOSE 3000
CMD ["node", "src/index.js"]
