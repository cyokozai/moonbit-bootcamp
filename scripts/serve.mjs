// 依存ゼロの静的サーバ + ライブリロード（SSE）
//   node serve.mjs <root> [port]
import { createServer } from "node:http";
import { readFile, stat } from "node:fs/promises";
import { watch, mkdirSync } from "node:fs";
import { join, normalize, extname, resolve } from "node:path";

const root = resolve(process.argv[2] ?? "web");
const port = Number(process.argv[3] ?? process.env.PORT ?? 8080);

const MIME = {
  ".html": "text/html; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
  ".mjs": "text/javascript; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".json": "application/json",
  ".wasm": "application/wasm", // instantiateStreaming に必須
  ".map": "application/json",
};

const clients = new Set();

const server = createServer(async (req, res) => {
  const url = new URL(req.url, "http://x");

  if (url.pathname === "/__reload") {
    res.writeHead(200, {
      "Content-Type": "text/event-stream",
      "Cache-Control": "no-cache",
      Connection: "keep-alive",
    });
    res.write(": connected\n\n");
    clients.add(res);
    req.on("close", () => clients.delete(res));
    return;
  }

  let p = normalize(decodeURIComponent(url.pathname));
  if (p.endsWith("/")) p += "index.html";
  const file = join(root, p);
  if (!file.startsWith(root)) {
    res.writeHead(403).end();
    return;
  }
  try {
    if ((await stat(file)).isDirectory()) throw new Error("dir");
    const body = await readFile(file);
    res.writeHead(200, {
      "Content-Type": MIME[extname(file)] ?? "application/octet-stream",
      "Cache-Control": "no-store",
    });
    res.end(body);
  } catch {
    res.writeHead(404, { "Content-Type": "text/plain" }).end("not found: " + p);
  }
});

// mb がビルド完了時に書く dist/.stamp の変更でリロードを通知
let timer;
mkdirSync(join(root, "dist"), { recursive: true });
watch(join(root, "dist"), { recursive: false }, (_ev, name) => {
  if (name !== ".stamp") return;
  clearTimeout(timer);
  timer = setTimeout(() => {
    for (const c of clients) c.write("data: reload\n\n");
    console.log(`[serve] reload -> ${clients.size} client(s)`);
  }, 100);
});

// コンテナ外（ホストの localhost）から届くよう 0.0.0.0 で待ち受け
server.listen(port, "0.0.0.0", () => {
  console.log(`[serve] ${root} を配信中`);
  console.log(`[serve] ホスト: http://localhost:${port}  /  GUIブラウザ内: http://moonbit:${port}`);
});
