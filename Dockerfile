FROM node:20-alpine AS base

RUN apk add --no-cache libc6-compat curl tini
WORKDIR /app

RUN corepack enable

# -------------------------
# Install dependencies
# -------------------------
FROM base AS deps

COPY package.json pnpm-lock.yaml ./

RUN pnpm install --frozen-lockfile

# -------------------------
# Build stage
# -------------------------
FROM base AS builder

COPY --from=deps /app/node_modules ./node_modules
COPY . .

ENV NODE_ENV=production

RUN pnpm build

# -------------------------
# Runtime
# -------------------------
FROM base AS runner

WORKDIR /app
ENV NODE_ENV=production

COPY --from=builder /app ./

RUN rm -rf .next/cache

EXPOSE 3000

ENTRYPOINT ["/sbin/tini", "--"]
CMD ["pnpm", "start"]