---
id: hosting
version: "1.0"
description: "Production Dockerfiles (multi-stage, non-root, HEALTHCHECK), Dockerfile.dev with hot reload, docker-compose.yml patterns for local development, and cloud provisioner patterns. Use when containerizing services or writing infrastructure files."
portable: true
token_estimate: 2000
---

# Hosting — Dockerfile + Docker Compose Patterns

---

## Production Dockerfile — Universal Pattern

```dockerfile
# Stage 1: Install dependencies
FROM <runtime>:<version>-alpine AS deps
WORKDIR /app
COPY package.json ./
# If using lockfile:
COPY bun.lockb* ./
# OR: COPY package-lock.json ./
RUN <package-manager> install --frozen-lockfile

# Stage 2: Build (if applicable)
FROM deps AS builder
COPY . .
RUN <build-command>

# Stage 3: Production runner
FROM <runtime>:<version>-alpine AS runner
WORKDIR /app

# Create non-root user — required
RUN addgroup --system --gid 1001 appgroup && \
    adduser --system --uid 1001 appuser
USER appuser

# Copy only what's needed for production
COPY --from=deps --chown=appuser:appgroup /app/node_modules ./node_modules
COPY --from=builder --chown=appuser:appgroup /app/dist ./dist
COPY --chown=appuser:appgroup package.json ./

# Health check — required on every service
HEALTHCHECK --interval=10s --timeout=5s --start-period=30s --retries=3 \
  CMD curl -f http://localhost:${PORT:-3000}/health || exit 1

EXPOSE ${PORT:-3000}
CMD ["<start-command>"]
```

**Mandatory rules:**
- Multi-stage always — no single-stage production images
- Non-root user always — use `adduser/addgroup` pattern
- `HEALTHCHECK` on every image — no exceptions
- `EXPOSE` the port — document what the container listens on

---

## Dev Dockerfile — Hot Reload Pattern

```dockerfile
FROM <runtime>:<version>-alpine
WORKDIR /app

# Install all deps (including dev)
COPY package.json ./
RUN <package-manager> install

COPY . .

# Override with volume mount in docker-compose.dev.yml
CMD ["<runtime>", "--watch", "src/index.ts"]
```

---

## docker-compose.yml — Local Dev Pattern

```yaml
version: "3.9"

services:
  service-name:
    build:
      context: .
      dockerfile: Dockerfile.dev
    ports:
      - "3000:3000"
    environment:
      - DATABASE_URL=${DATABASE_URL}
      - PORT=3000
    volumes:
      - ./src:/app/src   # hot reload source
    depends_on:
      db:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3000/health"]
      interval: 10s
      timeout: 5s
      retries: 3
      start_period: 30s
    restart: unless-stopped

  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_USER: ${DB_USER:-app}
      POSTGRES_PASSWORD: ${DB_PASSWORD}
      POSTGRES_DB: ${DB_NAME:-appdb}
    volumes:
      - db_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${DB_USER:-app}"]
      interval: 10s
      timeout: 5s
      retries: 5
    ports:
      - "5432:5432"

  redis:
    image: redis:7-alpine
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 3
    ports:
      - "6379:6379"

volumes:
  db_data:
```

**Rules:**
- `depends_on` with `condition: service_healthy` for all service dependencies
- Every service has a `healthcheck`
- Passwords via environment variables — never hardcoded
- Separate volumes for stateful data (db, redis)

---

## Health Check Endpoint Pattern

Every service MUST expose `/health`:

```typescript
app.get('/health', (c) => c.json({ status: 'ok', uptime: process.uptime() }))
```

The health check must:
- Return 200 when healthy
- Return 500 or non-200 when unhealthy (HEALTHCHECK instruction uses this)
- Be fast — no DB queries unless you need to verify DB connectivity

---

## Multi-Service docker-compose — Service Isolation Rules

1. Services that only need intra-network communication do NOT expose ports on `0.0.0.0`
2. Only gateway/public-facing services have external port bindings
3. Use service names for internal networking (e.g., `http://service-name:3000`)
4. Use a dedicated network for service isolation

```yaml
networks:
  internal:
    driver: bridge

services:
  gateway:
    networks:
      - internal
    ports:
      - "3000:3000"  # external
  
  internal-service:
    networks:
      - internal
    # no ports: — internal only
```

---

## Environment Variables — Runtime vs Build Time

- **Runtime env vars**: injected by docker-compose `environment:` or cloud platform
- **Build-time env vars**: `ARG` in Dockerfile (for build configuration only)
- **Secret env vars**: never in `Dockerfile`, never in image — always from platform secrets

```dockerfile
# Correct: build arg for non-secret config
ARG NODE_ENV=production
ENV NODE_ENV=${NODE_ENV}

# NEVER: secrets in Dockerfile
# ENV DATABASE_URL=postgres://...  ← NEVER
```
