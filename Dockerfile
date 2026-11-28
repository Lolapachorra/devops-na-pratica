FROM node:22-alpine

ENV NODE_ENV=production PORT=3000
WORKDIR /app

# A API não tem dependências externas: basta copiar o código
COPY package.json ./
COPY src ./src

# Segurança: roda sem root
USER node

EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=3s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1

CMD ["node", "src/server.js"]
