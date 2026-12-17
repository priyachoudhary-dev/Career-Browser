# Career Browser backend image — Node 22 LTS on Alpine.
# Node 22.5+ ships `node:sqlite` so we don't need any native build toolchain.

FROM node:22-alpine

WORKDIR /app

# Install only production deps. package-lock.json is committed so use `npm ci`.
COPY package*.json ./
RUN npm ci --omit=dev && npm cache clean --force

# Application source.
COPY src ./src
COPY scripts ./scripts

# Defaults overridden by fly.toml [env] block. Listed here so the container
# also "just works" with `docker run -p 3001:3001 <image>`.
ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=3001
ENV DB_PATH=/data/career.db
ENV POSTERS_DIR=/data/posters

EXPOSE 3001

CMD ["node", "src/server.js"]
