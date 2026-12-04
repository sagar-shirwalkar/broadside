FROM node:22-alpine@sha256:1314fb30ec37592d5845e5a160d522c0e680972aa534549940b8d73bde88481a AS base
RUN corepack enable

WORKDIR /app

# Install deps (server + UI + workspace packages).
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY packages/fp/package.json ./packages/fp/package.json
COPY ui/package.json ./ui/package.json
RUN pnpm install --frozen-lockfile --prod=false

# Copy source
COPY . .

# Generate proto
RUN pnpm proto

# Build fp + server + UI
RUN pnpm --filter @broadside/fp build
RUN pnpm build
RUN cd ui && pnpm build

# Production
FROM node:22-alpine@sha256:1314fb30ec37592d5845e5a160d522c0e680972aa534549940b8d73bde88481a
RUN corepack enable
WORKDIR /app

COPY --from=base /app/node_modules ./node_modules
COPY --from=base /app/packages/fp ./packages/fp
COPY --from=base /app/dist ./dist
COPY --from=base /app/ui/dist ./ui/dist
COPY --from=base /app/package.json .

EXPOSE 3000
CMD ["node", "dist/index.js"]
