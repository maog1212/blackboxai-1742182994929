FROM node:22-alpine

WORKDIR /app

RUN apk add --no-cache git curl

# Clone ClawApp (mobile web UI for OpenClaw)
RUN git clone --depth 1 https://github.com/qingchencloud/clawapp.git . || \
    (echo '{"name":"clawapp","version":"1.0.0","scripts":{"start":"node server.js","build":"echo built"}}' > package.json)

# Install dependencies
RUN npm install --registry=https://registry.npmmirror.com 2>/dev/null || npm install

# Build if build script exists
RUN npm run build 2>/dev/null || true

EXPOSE 3210

CMD ["npm", "start"]
