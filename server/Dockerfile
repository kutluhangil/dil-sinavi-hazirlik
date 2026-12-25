FROM node:24-alpine
WORKDIR /app
COPY tokens.mjs store.mjs app.mjs main.mjs admin.mjs ./
RUN mkdir /data && chown node:node /data
USER node
HEALTHCHECK --interval=30s --timeout=5s --retries=3 CMD wget -qO- http://127.0.0.1:8080/v1/health || exit 1
CMD ["node", "main.mjs"]
