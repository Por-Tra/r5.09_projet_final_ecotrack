FROM node:22-alpine AS frontend-build
WORKDIR /app
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ ./
RUN npm run build

FROM node:22-alpine AS frontend
ENV NODE_ENV=production
WORKDIR /app
COPY frontend/server.js ./
COPY frontend/public/index.html ./public/index.html
COPY --from=frontend-build /app/public/app.js ./public/app.js
EXPOSE 3000
USER node
CMD ["node", "server.js"]

FROM node:22-alpine AS api
ENV NODE_ENV=production
WORKDIR /app
COPY api/package*.json ./
RUN npm ci --omit=dev
COPY api/server.js ./
EXPOSE 5000
USER node
CMD ["npm", "start"]

FROM python:3.12-slim AS worker
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt && useradd --create-home --uid 10001 app
COPY worker/app.py ./
EXPOSE 8000
USER app
CMD ["python", "app.py"]
