# syntax=docker/dockerfile:1

# Base stage with Node.js and Yarn 3 setup
FROM node:20-alpine AS base

RUN corepack enable

WORKDIR /app

# Copy workspace config and yarn setup
COPY package.json .yarnrc.yml yarn.lock ./
COPY .yarn/releases .yarn/releases
COPY .yarn/plugins .yarn/plugins

# Copy package.json for each workspace
COPY packages/hardhat/package.json packages/hardhat/
COPY packages/nextjs/package.json packages/nextjs/

# Install dependencies
RUN yarn install

# Copy source code
COPY . .

# ---------- Hardhat chain ----------
FROM base AS chain

EXPOSE 8545

CMD ["yarn", "chain"]

# ---------- Contract deployer ----------
FROM base AS deployer

CMD ["yarn", "deploy"]

# ---------- Next.js frontend ----------
FROM base AS frontend

# Back up contracts dir so source files survive the volume mount
RUN cp -r packages/nextjs/contracts packages/nextjs/contracts.bak

COPY docker/frontend-entrypoint.sh /usr/local/bin/frontend-entrypoint.sh

EXPOSE 3000

ENTRYPOINT ["frontend-entrypoint.sh"]
CMD ["yarn", "start"]
