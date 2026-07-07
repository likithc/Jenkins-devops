# --- Stage 1: Build & Dependencies ---
FROM node:18-alpine AS builder

WORKDIR /usr/src/app

# Copy package files first to leverage Docker layer caching
COPY package*.json ./

# Install all dependencies (including devDependencies for testing)
RUN npm install

# Copy the rest of the application source code
COPY . .

# --- Stage 2: Production Runtime ---
FROM node:18-alpine AS runner

# Set production environment
ENV NODE_ENV=production

WORKDIR /usr/src/app

# Copy package files
COPY package*.json ./

# Install only production dependencies to keep the image minimal
RUN npm install --omit=dev --no-package-lock

# Copy built application source from the builder stage
COPY --from=builder /usr/src/app ./

# Security: Create a non-root user and change ownership of the work directory
RUN addgroup -g 1001 -S nodejs && \
    adduser -u 1001 -S nodeapp -G nodejs && \
    chown -R nodeapp:nodejs /usr/src/app

# Switch to the non-root user
USER nodeapp

# Expose the application port
EXPOSE 3000

# Start the application
CMD ["npm", "start"]
