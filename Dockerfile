FROM node:22-alpine

ENV NODE_ENV=production PORT=3000
WORKDIR /app

# A API não tem dependências externas: basta copiar o código
COPY package.json ./
COPY src ./src

# Segurança: remove npm/corepack (não usados em runtime e com CVEs apontadas pelo Trivy)
# e roda sem root
RUN rm -rf /usr/local/lib/node_modules /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack
USER node

EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=3s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1

CMD ["node", "src/server.js"]
