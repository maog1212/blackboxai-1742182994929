/**
 * OpenClaw Mobile Web UI - Fallback Server
 * Provides a mobile-friendly chat interface when ClawApp repo is unavailable.
 * Connects to OpenClaw Gateway via WebSocket.
 */

const http = require("http");
const fs = require("fs");
const path = require("path");

const PORT = process.env.PORT || 3210;
const GATEWAY_URL =
  process.env.OPENCLAW_GATEWAY_URL || "ws://openclaw:18789";
const GATEWAY_TOKEN = process.env.OPENCLAW_GATEWAY_TOKEN || "";
const PROXY_TOKEN = process.env.PROXY_TOKEN || "openclaw2024";

const indexHtml = fs.readFileSync(
  path.join(__dirname, "index.html"),
  "utf-8"
);

const server = http.createServer((req, res) => {
  if (req.url === "/health") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ status: "ok" }));
    return;
  }

  if (req.url === "/config") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(
      JSON.stringify({
        gatewayUrl: GATEWAY_URL.replace("ws://openclaw:", "ws://" + req.headers.host.split(":")[0] + ":"),
        gatewayToken: GATEWAY_TOKEN,
      })
    );
    return;
  }

  // Auth check
  if (req.url === "/auth" && req.method === "POST") {
    let body = "";
    req.on("data", (chunk) => (body += chunk));
    req.on("end", () => {
      try {
        const { token } = JSON.parse(body);
        if (token === PROXY_TOKEN) {
          res.writeHead(200, { "Content-Type": "application/json" });
          res.end(JSON.stringify({ success: true }));
        } else {
          res.writeHead(401, { "Content-Type": "application/json" });
          res.end(JSON.stringify({ success: false, error: "Invalid token" }));
        }
      } catch {
        res.writeHead(400, { "Content-Type": "application/json" });
        res.end(JSON.stringify({ success: false, error: "Bad request" }));
      }
    });
    return;
  }

  // Serve the mobile UI
  res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
  res.end(indexHtml);
});

server.listen(PORT, "0.0.0.0", () => {
  console.log(`OpenClaw Mobile UI running on http://0.0.0.0:${PORT}`);
  console.log(`Gateway URL: ${GATEWAY_URL}`);
});
