# Stage 1 - Builder 

FROM node:20-alpine AS builder 

RUN apk add --no-cache python3 make g++

WORKDIR /app

COPY package.json package-lock.json ./ 

RUN npm ci 

COPY tsconfig.json ./ 

COPY src ./src 

COPY drizzle ./drizzle

RUN npm run build 

RUN npm prune --omit=dev 

# Stage 2 - Production / Deployment 

FROM node:20-alpine AS production 

WORKDIR /app

COPY --from=builder --chown=node:node /app/package.json ./
COPY --from=builder --chown=node:node /app/node_modules ./node_modules 
COPY --from=builder --chown=node:node /app/dist ./dist 
COPY drizzle ./drizzle

ENV NODE_ENV=production 
ENV PORT=5000 

EXPOSE 5000
USER node 

CMD ["node", "dist/index.js"] 
