# LAB FLAW: Node 16 is end of life; Debian buster has many unpatched CVEs; runs as root
FROM node:16-buster
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
EXPOSE 3000
CMD ["node", "app.js"]