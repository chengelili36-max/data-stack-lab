FROM node:20-slim

RUN npm install -g evidence@latest

WORKDIR /app

EXPOSE 3000

CMD ["npx", "evidence", "dev", "--host", "0.0.0.0", "--port", "3000"]
