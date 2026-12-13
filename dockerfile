# ----------- 1. Build stage -----------
FROM node:22-alpine AS build

WORKDIR /app

COPY package*.json ./
RUN npm install

COPY . .

ENV NODE_OPTIONS="--max-old-space-size=4096"

RUN npm run build

# ----------- 2. Production stage -----------
FROM node:22-alpine AS runner

WORKDIR /app

ENV NODE_ENV=production

COPY --from=build /app/package*.json ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY --from=build /app/database/migrations ./database/migrations
COPY --from=build /app/database/seed ./database/seed
COPY --from=build /app/database/seed/data ./dist/database/seed/data

# Remove dev dependencies
RUN npm prune --omit=dev

EXPOSE 3000

COPY --from=build /app/start.sh ./start.sh
RUN chmod +x ./start.sh

# Security: non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
RUN mkdir -p /app/logs && chown -R appuser:appgroup /app
USER appuser

# Run migrations then start app
ENTRYPOINT ["./start.sh"]
