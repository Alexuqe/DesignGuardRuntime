import fs from "node:fs/promises"
import path from "node:path"
import { randomUUID } from "node:crypto"
import type { DGRuntimeSnapshot } from "../contracts/types.js"

export class SnapshotStorage {
  constructor(
    private readonly directory: string,
    // Keep only the most recent N timestamped snapshots on disk so a long QA
    // session does not grow the data directory without bound. The pointer file
    // (latest.json) is always preserved.
    private readonly maxHistory: number = 50
  ) {}

  async save(snapshot: DGRuntimeSnapshot): Promise<string> {
    await fs.mkdir(this.directory, { recursive: true })
    const fileName = `snapshot-${Date.now()}.json`
    const filePath = path.join(this.directory, fileName)
    const serialized = JSON.stringify(snapshot, null, 2)

    await fs.writeFile(filePath, serialized, "utf8")
    await this.writeLatestAtomically(serialized)
    await this.pruneHistory()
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

  // Write to a temp file then rename so a concurrent reader never observes a
  // half-written latest.json (rename is atomic on the same filesystem).
  private async writeLatestAtomically(serialized: string): Promise<void> {
    const finalPath = path.join(this.directory, "latest.json")
    // randomUUID guarantees a unique temp name even for saves that land in the
    // same millisecond within this process, so concurrent renames cannot clobber
    // each other (which would surface as an ENOENT 500 or a wrong latest.json).
    const tempPath = path.join(this.directory, `latest.json.tmp-${process.pid}-${randomUUID()}`)
    await fs.writeFile(tempPath, serialized, "utf8")
    await fs.rename(tempPath, finalPath)
  }

  private async pruneHistory(): Promise<void> {
    try {
      const entries = await fs.readdir(this.directory)
      const snapshots = entries
        .filter((name) => name.startsWith("snapshot-") && name.endsWith(".json"))
        .sort()
      const excess = snapshots.length - this.maxHistory
      if (excess <= 0) return
      await Promise.all(
        snapshots.slice(0, excess).map((name) => fs.rm(path.join(this.directory, name), { force: true }))
      )
    } catch {
      // Pruning is best-effort; never fail a save because cleanup failed.
    }
  }
}
