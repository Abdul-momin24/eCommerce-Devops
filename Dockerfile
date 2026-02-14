# Stage 1: Development/Build Stage
FROM node:18-alpine AS builder

WORKDIR /app

# Install build dependencies (only needed in build stage)
RUN apk add --no-cache python3 make g++

# Copy package files first (for layer caching)
COPY package*.json ./

RUN npm ci

# Copy project files
COPY . .

# Build Next.js
RUN npm run build


# Stage 2: Production Stage
FROM node:18-alpine AS runner

WORKDIR /app

# Create non-root user (node user already exists in alpine image)
USER node

COPY --from=builder --chown=node:node /app/.next/standalone ./
COPY --from=builder --chown=node:node /app/.next/static ./.next/static
COPY --from=builder --chown=node:node /app/public ./public

ENV NODE_ENV=production
ENV PORT=3000
ENV NEXT_TELEMETRY_DISABLED=1


EXPOSE 3000

CMD ["node", "server.js"]
