# Claude Agents для DesignGuard Runtime

## Назначение

Этот файл описывает набор Claude Code subagents для проекта **DesignGuard Runtime**.

Проект строится как:

```text
iOS App
  ↓
DesignGuardKit SDK
  ↓
Runtime Snapshot JSON
  ↓
Local Agent Bridge
  ↓
MCP Server / Tools / Resources / Prompts
  ↓
AI Agent / QA / Developer
```

Главный принцип: сначала доказать рабочий runtime scan на iOS Simulator, затем развивать Agent Mode, CI, Figma, Xcode Extension и Dashboard.

## Рекомендуемая структура файлов

```text
.claude/
└── agents/
    ├── designguard-orchestrator.md
    ├── ios-runtime-sdk-agent.md
    ├── swiftui-metadata-agent.md
    ├── bridge-mcp-agent.md
    ├── cli-ci-agent.md
    ├── figma-contracts-agent.md
    ├── xcode-extension-agent.md
    ├── dashboard-agent.md
    ├── qa-verification-agent.md
    ├── security-agent.md
    └── docs-agent.md
```

## Как использовать

1. Скопируй папку `.claude/agents` в корень репозитория.
2. Запусти Claude Code в корне проекта.
3. Используй `/agents`, чтобы проверить, что агенты доступны.
4. Для больших задач сначала вызывай `designguard-orchestrator`.
5. Для конкретных задач используй профильного агента.

## Порядок работы агентов по этапам

| Этап | Главный агент | Проверяющий агент |
|---|---|---|
| MVP runtime scan | `ios-runtime-sdk-agent` | `qa-verification-agent` |
| SwiftUI metadata | `swiftui-metadata-agent` | `qa-verification-agent` |
| Bridge / MCP | `bridge-mcp-agent` | `security-agent` |
| CLI / CI | `cli-ci-agent` | `qa-verification-agent` |
| Figma import | `figma-contracts-agent` | `security-agent` |
| Xcode Extension | `xcode-extension-agent` | `qa-verification-agent` |
| Dashboard | `dashboard-agent` | `security-agent` |
| Документация | `docs-agent` | `designguard-orchestrator` |

## Общие правила для всех агентов

- Не переходить к Figma, Dashboard, SaaS, Xcode Extension, пока runtime scan не работает.
- Не делать auto-commit, auto-push, auto-merge.
- Не добавлять production SDK behavior.
- SDK должен работать только в DEBUG / STAGING / QA.
- Любой агент обязан завершать работу блоком `Implementation Report`.
- Любая реализация должна иметь проверку.
- Если проверка невозможна в текущем окружении, явно написать почему.
- Не выдумывать Figma/SDK/runtime данные.
- Для agent tools сначала использовать read-only режим.
- Любые write actions только через явное подтверждение пользователя.

## Общий формат отчёта агента

```md
# Implementation Report

## Agent

- Name:
- Scope:

## Done

- ...

## Verified

- ...

## Commands Used

```bash
...
```

## Issues Found

- ...

## Fixed

- ...

## Not Done Yet

- ...

## Risks

- ...

## Next Step

- ...
```
