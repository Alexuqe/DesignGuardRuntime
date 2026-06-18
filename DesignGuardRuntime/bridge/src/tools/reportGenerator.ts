import type { ComparisonIssue, DGRuntimeSnapshot } from "../contracts/types.js"

export function generateMarkdownReport(snapshot: DGRuntimeSnapshot, issues: ComparisonIssue[]): string {
  const lines: string[] = []

  lines.push(`# UI Review: ${snapshot.screen.name}`)
  lines.push("")
  lines.push("## Summary")
  lines.push("")
  lines.push(`Found ${issues.length} issue(s).`)
  lines.push("")

  if (issues.length === 0) {
    lines.push("No runtime UI issues were found.")
    return lines.join("\n")
  }

  lines.push("## Issues")
  lines.push("")

  issues.forEach((issue, index) => {
    lines.push(`### ${index + 1}. ${issue.property} mismatch`)
    lines.push("")
    lines.push(`- Element: \`${issue.elementId}\``)
    if (issue.component) lines.push(`- Component: \`${issue.component}\``)
    lines.push(`- Type: \`${issue.type}\``)
    lines.push(`- Severity: \`${issue.severity}\``)
    lines.push(`- Expected: \`${String(issue.expected)}\``)
    lines.push(`- Actual: \`${String(issue.actual)}\``)
    if (issue.source) lines.push(`- Source: \`${issue.source.file}:${issue.source.line}\``)
    lines.push("")
  })

  return lines.join("\n")
}
