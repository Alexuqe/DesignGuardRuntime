# Claude Language Expert Agents для DesignGuard Runtime

Этот набор дополняет базовые project/subdomain agents отдельными экспертами по языкам и runtime-экосистемам.

## Зачем нужны отдельные language-expert agents

В базовом наборе уже есть профильные агенты:

- `ios-runtime-sdk-agent`
- `swiftui-metadata-agent`
- `bridge-mcp-agent`
- `cli-ci-agent`
- `figma-contracts-agent`
- `xcode-extension-agent`
- `dashboard-agent`

Но они организованы по зонам продукта. Для сложной реализации полезно добавить отдельных экспертов по языкам:

```text
Swift / SwiftUI / UIKit / Xcode
TypeScript / Node.js
MCP / JSON-RPC / JSON Schema
Shell / CI / GitHub Actions
```

## Файлы

```text
.claude/
└── agents/
    ├── swift-ios-language-expert.md
    ├── typescript-node-language-expert.md
    ├── mcp-json-schema-expert.md
    └── shell-ci-language-expert.md
```

## Когда использовать

| Агент | Когда вызывать |
|---|---|
| `swift-ios-language-expert` | ошибки Swift, SwiftUI, UIKit, SPM, Xcode, Simulator |
| `typescript-node-language-expert` | bridge, CLI, MCP server, HTTP server, tests |
| `mcp-json-schema-expert` | MCP tools/resources/prompts, schemas, deterministic agent outputs |
| `shell-ci-language-expert` | Bash scripts, GitHub Actions, CI exit codes, local dev commands |
