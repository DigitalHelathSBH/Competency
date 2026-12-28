# ใช้กับสคริปต์ deploy กลาง: deploy-47.sh competency 3011 /competency
FROM node:20.19.5-bookworm-slim AS build
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
ARG BASE_PATH=""
ENV NEXT_PUBLIC_BASE_PATH=$BASE_PATH
RUN npm run build && rm -rf .next/cache

FROM node:20.19.5-bookworm-slim AS deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts --no-audit --no-fund

FROM node:20.19.5-bookworm-slim AS run
WORKDIR /app
ARG BASE_PATH=""
ENV NODE_ENV=production TZ=Asia/Bangkok NEXT_TELEMETRY_DISABLED=1 NEXT_PUBLIC_BASE_PATH=$BASE_PATH
COPY --from=deps /app/node_modules ./node_modules
COPY package.json next.config.ts ./
COPY public ./public
COPY --from=build --chown=node:node /app/.next ./.next
USER node
EXPOSE 3011
# ค่าฐานข้อมูลและ SESSION_SECRET ไม่อยู่ใน image: compose บน server mount .env เป็น /app/.env.local
CMD ["node", "node_modules/next/dist/bin/next", "start", "-p", "3011"]
