# --- Stage 1: Build & Dependencies ---
FROM node:18-alpine AS builder
WORKDIR /usr/src/app
COPY package*.json ./
RUN npm install
COPY . .

# --- Stage 2: Production Runtime ---
FROM node:18-alpine AS runner
ENV NODE_ENV=production
WORKDIR /usr/src/app

# Pull everything directly from the builder stage in one step
COPY --from=builder /usr/src/app ./
RUN npm prune --production

# Security: Run as a non-root user
RUN addgroup -g 1001 -S nodejs && \
    adduser -u 1001 -S nodeapp -G nodejs && \
    chown -R nodeapp:nodejs /usr/src/app

USER nodeapp
EXPOSE 3000
CMD ["npm", "start"]
