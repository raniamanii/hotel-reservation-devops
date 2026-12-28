# Construire depuis la racine : docker build -f ms-hotels/Dockerfile -t ms-hotels .
FROM node:22-slim AS build
WORKDIR /app/ms-hotels
RUN apt-get update && apt-get install -y --no-install-recommends python3 make g++ && rm -rf /var/lib/apt/lists/*
COPY ms-hotels/package*.json ./
RUN npm ci --omit=dev

FROM node:22-slim
ENV NODE_ENV=production
# npm est inutile à l'exécution (moins de vulnérabilités)
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
WORKDIR /app/ms-hotels
COPY --from=build /app/ms-hotels/node_modules ./node_modules
COPY ms-hotels/package.json ./
COPY ms-hotels/src ./src
COPY proto /app/proto
RUN mkdir /app/data && chown node:node /app/data
ENV DATA_DIR=/app/data HEALTH_PORT=8080
USER node
EXPOSE 50051 8080
CMD ["node", "src/index.js"]
