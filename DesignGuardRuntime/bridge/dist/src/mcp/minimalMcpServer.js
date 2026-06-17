import { compareWithContracts } from "../tools/compareWithContracts.js";
import { runAccessibilityAudit } from "../tools/accessibilityAudit.js";
import { generateMarkdownReport } from "../tools/reportGenerator.js";
export class MinimalDesignGuardMCPServer {
    storage;
    contracts;
    tokens;
    constructor(storage, contracts = {}, tokens = {}) {
        this.storage = storage;
        this.contracts = contracts;
        this.tokens = tokens;
    }
    async handle(request) {
        try {
            switch (request.method) {
                case "tools/list":
                    return this.success(request, {
                        tools: [
                            { name: "get_latest_snapshot", description: "Returns latest runtime UI snapshot." },
                            { name: "compare_with_contracts", description: "Compares latest snapshot with local component contracts." },
                            { name: "run_accessibility_audit", description: "Runs a basic accessibility audit." },
                            { name: "generate_qa_report", description: "Generates markdown QA report." }
                        ]
                    });
                case "resources/list":
                    return this.success(request, {
                        resources: [
                            { uri: "designguard://snapshots/latest", name: "Latest Snapshot" },
                            { uri: "designguard://reports/latest", name: "Latest QA Report" }
                        ]
                    });
                case "tools/call":
                    return this.success(request, await this.callTool(String(request.params?.name ?? "")));
                default:
                    return this.failure(request, -32601, `Unknown method: ${request.method}`);
            }
        }
        catch (error) {
            return this.failure(request, -32000, error instanceof Error ? error.message : String(error));
        }
    }
    async callTool(name) {
        const snapshot = await this.storage.getLatest();
        if (!snapshot)
            return { content: [{ type: "text", text: "No snapshots found" }] };
        if (name === "get_latest_snapshot") {
            return { content: [{ type: "text", text: JSON.stringify(snapshot, null, 2) }] };
        }
        if (name === "compare_with_contracts") {
            const issues = compareWithContracts(snapshot, this.contracts, this.tokens);
            return { content: [{ type: "text", text: JSON.stringify(issues, null, 2) }] };
        }
        if (name === "run_accessibility_audit") {
            const issues = runAccessibilityAudit(snapshot);
            return { content: [{ type: "text", text: JSON.stringify(issues, null, 2) }] };
        }
        if (name === "generate_qa_report") {
            const issues = [
                ...compareWithContracts(snapshot, this.contracts, this.tokens),
                ...runAccessibilityAudit(snapshot)
            ];
            return { content: [{ type: "text", text: generateMarkdownReport(snapshot, issues) }] };
        }
        return { content: [{ type: "text", text: `Unknown tool: ${name}` }] };
    }
    success(request, result) {
        return { jsonrpc: "2.0", id: request.id, result };
    }
    failure(request, code, message) {
        return { jsonrpc: "2.0", id: request.id, error: { code, message } };
    }
}
