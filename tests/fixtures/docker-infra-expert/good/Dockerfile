# Good fixture: never use node:latest or COPY .env
FROM node:22.14-alpine
WORKDIR /app
USER node
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://127.0.0.1:3000/health || exit 1
CMD ["node", "dist/main.js"]
