import fs from "node:fs/promises";
import path from "node:path";
export class SnapshotStorage {
    directory;
    constructor(directory) {
        this.directory = directory;
    }
    async save(snapshot) {
        await fs.mkdir(this.directory, { recursive: true });
        const fileName = `snapshot-${Date.now()}.json`;
        const filePath = path.join(this.directory, fileName);
        await fs.writeFile(filePath, JSON.stringify(snapshot, null, 2), "utf8");
        await fs.writeFile(path.join(this.directory, "latest.json"), JSON.stringify(snapshot, null, 2), "utf8");
        return filePath;
    }
    async getLatest() {
        try {
            const filePath = path.join(this.directory, "latest.json");
            const raw = await fs.readFile(filePath, "utf8");
            return JSON.parse(raw);
        }
        catch {
            return null;
        }
    }
}
