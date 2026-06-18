import http from "node:http"
import path from "node:path"
import { fileURLToPath } from "node:url"
import fs from "node:fs/promises"
import { SnapshotStorage } from "../storage/snapshotStorage.js"
import { compareWithContracts } from "../tools/compareWithContracts.js"
import { runAccessibilityAudit } from "../tools/accessibilityAudit.js"
import { generateMarkdownReport } from "../tools/reportGenerator.js"
import type { ComponentContract, SnapshotUploadPayload, DGRuntimeSnapshot } from "../contracts/types.js"

const __filename = fileURLToPath(import.meta.url)
const __dirname = path.dirname(__filename)
const rootDir = path.resolve(__dirname, "../../..")
const dataDir = path.join(rootDir, ".designguard")
const storage = new SnapshotStorage(path.join(dataDir, "snapshots"))

const port = Number(process.env.PORT ?? 4545)
// Bind to loopback by default so runtime UI snapshots are not exposed to the
// local network. Override with HOST=0.0.0.0 only when you understand the risk.
const host = process.env.HOST ?? "127.0.0.1"
// Hard cap on request body size to avoid memory exhaustion from a huge or
// malicious upload. Snapshots are JSON; 25 MB is generous for real screens.
const maxBodyBytes = Number(process.env.DG_MAX_BODY_BYTES ?? 25 * 1024 * 1024)

class HttpError extends Error {
  constructor(public readonly status: number, message: string) {
    super(message)
  }
}

async function readJsonBody<T>(request: http.IncomingMessage): Promise<T> {
  const chunks: Buffer[] = []
  let total = 0
  for await (const chunk of request) {
    const buffer = Buffer.from(chunk)
    total += buffer.length
    if (total > maxBodyBytes) {
      throw new HttpError(413, `Request body exceeds ${maxBodyBytes} bytes`)
    }
    chunks.push(buffer)
  }
  const raw = Buffer.concat(chunks).toString("utf8")
  try {
    return JSON.parse(raw) as T
  } catch {
    throw new HttpError(400, "Invalid JSON body")
  }
}

function sendJson(response: http.ServerResponse, status: number, payload: unknown) {
  response.writeHead(status, { "Content-Type": "application/json" })
  response.end(JSON.stringify(payload, null, 2))
}

function sendText(response: http.ServerResponse, status: number, text: string) {
  response.writeHead(status, { "Content-Type": "text/plain; charset=utf-8" })
  response.end(text)
}

function assertValidUploadPayload(payload: unknown): asserts payload is SnapshotUploadPayload {
  const snapshot = (payload as { snapshot?: unknown } | null)?.snapshot as
    | Partial<DGRuntimeSnapshot>
    | undefined
  if (!snapshot || typeof snapshot !== "object") {
    throw new HttpError(400, "Missing 'snapshot' object")
  }
  if (!snapshot.screen || typeof snapshot.screen.name !== "string") {
    throw new HttpError(400, "Missing 'snapshot.screen.name'")
  }
  if (!Array.isArray(snapshot.elements)) {
    throw new HttpError(400, "'snapshot.elements' must be an array")
  }
}

async function loadContracts(): Promise<Record<string, ComponentContract>> {
  try {
    const filePath = path.resolve(rootDir, "../contracts/component-contracts.example.json")
    const raw = await fs.readFile(filePath, "utf8")
    return JSON.parse(raw) as Record<string, ComponentContract>
  } catch {
    return {}
  }
}

async function loadTokens(): Promise<Record<string, unknown>> {
  try {
    const filePath = path.resolve(rootDir, "../contracts/design-tokens.example.json")
    const raw = await fs.readFile(filePath, "utf8")
    return JSON.parse(raw) as Record<string, unknown>
  } catch {
    return {}
  }
}

export const server = http.createServer(async (request: http.IncomingMessage, response: http.ServerResponse) => {
  try {
    const url = new URL(request.url ?? "/", `http://${request.headers.host ?? "localhost"}`)

    if (request.method === "GET" && url.pathname === "/health") {
      sendJson(response, 200, { status: "ok", service: "designguard-agent-bridge" })
      return
    }

    if (request.method === "POST" && url.pathname === "/api/snapshots") {
      const payload = await readJsonBody<unknown>(request)
      assertValidUploadPayload(payload)
      await storage.save(payload.snapshot)
      sendJson(response, 201, { status: "saved", screen: payload.snapshot.screen.name })
      return
    }

    if (request.method === "GET" && url.pathname === "/api/snapshots/latest") {
      const latest = await storage.getLatest()
      if (!latest) {
        sendJson(response, 404, { error: "No snapshots found" })
        return
      }
      sendJson(response, 200, latest)
      return
    }

    if (request.method === "GET" && url.pathname === "/api/reports/latest") {
      const latest = await storage.getLatest()
      if (!latest) {
        sendText(response, 404, "No snapshots found")
        return
      }
      const issues = [
        ...compareWithContracts(latest, await loadContracts(), await loadTokens()),
        ...runAccessibilityAudit(latest)
      ]
      sendText(response, 200, generateMarkdownReport(latest, issues))
      return
    }

    if (request.method === "GET" && url.pathname === "/api/tools") {
      sendJson(response, 200, {
        tools: [
          "get_latest_snapshot",
          "compare_with_contracts",
          "run_accessibility_audit",
          "generate_qa_report"
        ]
      })
      return
    }

    sendJson(response, 404, { error: "Not found" })
  } catch (error) {
    if (error instanceof HttpError) {
      sendJson(response, error.status, { error: error.message })
      return
    }
    sendJson(response, 500, { error: error instanceof Error ? error.message : String(error) })
  }
})

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  server.listen(port, host, () => {
    console.log(`[DesignGuard] Agent Bridge listening on http://${host}:${port}`)
  })
}
