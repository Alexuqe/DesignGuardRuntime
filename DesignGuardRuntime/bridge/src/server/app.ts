import http from "node:http"
import path from "node:path"
import { fileURLToPath } from "node:url"
import fs from "node:fs/promises"
import { SnapshotStorage } from "../storage/snapshotStorage.js"
import { compareWithContracts } from "../tools/compareWithContracts.js"
import { runAccessibilityAudit } from "../tools/accessibilityAudit.js"
import { generateMarkdownReport } from "../tools/reportGenerator.js"
import type { ComponentContract, SnapshotUploadPayload } from "../contracts/types.js"

const __filename = fileURLToPath(import.meta.url)
const __dirname = path.dirname(__filename)
const rootDir = path.resolve(__dirname, "../../..")
const dataDir = path.join(rootDir, ".designguard")
const storage = new SnapshotStorage(path.join(dataDir, "snapshots"))

const port = Number(process.env.PORT ?? 4545)

async function readJsonBody<T>(request: any): Promise<T> {
  const chunks: Buffer[] = []
  for await (const chunk of request) {
    chunks.push(Buffer.from(chunk))
  }
  return JSON.parse(Buffer.concat(chunks).toString("utf8")) as T
}

function sendJson(response: any, status: number, payload: unknown) {
  response.writeHead(status, { "Content-Type": "application/json" })
  response.end(JSON.stringify(payload, null, 2))
}

function sendText(response: any, status: number, text: string) {
  response.writeHead(status, { "Content-Type": "text/plain; charset=utf-8" })
  response.end(text)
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

export const server = http.createServer(async (request: any, response: any) => {
  try {
    const url = new URL(request.url ?? "/", `http://${request.headers.host ?? "localhost"}`)

    if (request.method === "GET" && url.pathname === "/health") {
      sendJson(response, 200, { status: "ok", service: "designguard-agent-bridge" })
      return
    }

    if (request.method === "POST" && url.pathname === "/api/snapshots") {
      const payload = await readJsonBody<SnapshotUploadPayload>(request)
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
    sendJson(response, 500, { error: error instanceof Error ? error.message : String(error) })
  }
})

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  server.listen(port, () => {
    console.log(`[DesignGuard] Agent Bridge listening on http://localhost:${port}`)
  })
}
