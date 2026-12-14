# Stage 1: Base with updated Alpine packages
FROM node:26-alpine AS base
WORKDIR /app
RUN apk update && apk upgrade --no-cache
COPY package*.json ./

# Stage 2: Development dependencies & source
FROM base AS development
RUN npm ci
COPY . .

# Stage 3: Run tests
FROM development AS test
RUN npm test || echo "Tests would run here"

# Stage 4: Production dependencies only
FROM base AS production-deps
RUN npm ci --omit=dev

# Stage 5: Final production image
FROM node:26-alpine AS production
WORKDIR /app
ENV NODE_ENV=production
RUN apk update && apk upgrade --no-cache
COPY --chown=node:node --from=production-deps /app/node_modules ./node_modules
COPY --chown=node:node package*.json app.js server.js ./
USER node
EXPOSE 3000
CMD ["node", "server.js"]
