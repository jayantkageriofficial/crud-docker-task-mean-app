FROM node:22-alpine

WORKDIR /app

COPY package*.json ./
RUN npm install --production && \
    apk add --no-cache wget

COPY . .

ENV NODE_ENV=production
EXPOSE 8080

CMD ["node", "server.js"]
