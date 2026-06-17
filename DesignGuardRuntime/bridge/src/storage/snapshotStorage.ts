import fs from "node:fs/promises"
import path from "node:path"
import type { DGRuntimeSnapshot } from "../contracts/types.js"

export class SnapshotStorage {
  constructor(private readonly directory: string) {}

  async save(snapshot: DGRuntimeSnapshot): Promise<string> {
    await fs.mkdir(this.directory, { recursive: true })
    const fileName = `snapshot-${Date.now()}.json`
    const filePath = path.join(this.directory, fileName)
    await fs.writeFile(filePath, JSON.stringify(snapshot, null, 2), "utf8")
    await fs.writeFile(path.join(this.directory, "latest.json"), JSON.stringify(snapshot, null, 2), "utf8")
    return filePath
  }

  async getLatest(): Promise<DGRuntimeSnapshot | null> {
    try {
      const filePath = path.join(this.directory, "latest.json")
      const raw = await fs.readFile(filePath, "utf8")
      return JSON.parse(raw) as DGRuntimeSnapshot
    } catch {
      return null
    }
  }
}
