import type { ComponentContract, ComparisonIssue, DGRuntimeSnapshot } from "../contracts/types.js"

export type ContractMap = Record<string, ComponentContract>
export type TokenMap = Record<string, unknown>

export function compareWithContracts(
  snapshot: DGRuntimeSnapshot,
  contracts: ContractMap,
  tokens: TokenMap = {}
): ComparisonIssue[] {
  const issues: ComparisonIssue[] = []

  for (const element of snapshot.elements) {
    if (!element.component) continue
    const contract = contracts[element.component]
    if (!contract) continue

    const elementId = element.id ?? `${element.type}@${element.frame.x},${element.frame.y}`

    if (contract.height !== undefined && element.frame.height !== contract.height) {
      issues.push({
        elementId,
        component: element.component,
        type: "layout",
        property: "height",
        expected: contract.height,
        actual: element.frame.height,
        severity: "high",
        source: element.source ?? null
      })
    }

    if (
      contract.cornerRadius !== undefined &&
      element.cornerRadius != null &&
      element.cornerRadius !== contract.cornerRadius
    ) {
      issues.push({
        elementId,
        component: element.component,
        type: "radius",
        property: "cornerRadius",
        expected: contract.cornerRadius,
        actual: element.cornerRadius,
        severity: "medium",
        source: element.source ?? null
      })
    }

    if (contract.backgroundColor) {
      const expected = tokens[contract.backgroundColor] ?? contract.backgroundColor
      const actual = element.colors?.background ?? null
      if (actual && actual !== expected) {
        issues.push({
          elementId,
          component: element.component,
          type: "color",
          property: "backgroundColor",
          expected,
          actual,
          severity: "high",
          source: element.source ?? null
        })
      }
    }
  }

  return issues
}
