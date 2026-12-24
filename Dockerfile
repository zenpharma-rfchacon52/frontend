# Stage 1: Build
FROM node:22-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY public ./public
COPY src ./src
COPY .env.production ./
RUN npm run build

# Stage 2: Serve with unprivileged Nginx
FROM nginxinc/nginx-unprivileged:1.25-alpine

# Copy built static assets and custom config owned by UID 101 (nginx)
COPY --from=builder --chown=101:101 /app/build /usr/share/nginx/html
COPY --chown=101:101 nginx.conf /etc/nginx/conf.d/default.conf

# Use a numeric UID so Kubernetes can verify runAsNonRoot: true
USER 101

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
