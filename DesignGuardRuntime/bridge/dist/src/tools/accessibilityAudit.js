export function runAccessibilityAudit(snapshot) {
    const issues = [];
    const ids = new Map();
    for (const element of snapshot.elements) {
        const elementId = element.id ?? `${element.type}@${element.frame.x},${element.frame.y}`;
        const isInteractive = /Button|Control|TextField|Switch|Slider/i.test(element.type);
        if (element.accessibility?.identifier) {
            ids.set(element.accessibility.identifier, (ids.get(element.accessibility.identifier) ?? 0) + 1);
        }
        if (isInteractive && !element.accessibility?.identifier && !element.id) {
            issues.push({
                elementId,
                component: element.component,
                type: "accessibility",
                property: "identifier",
                expected: "non-empty accessibilityIdentifier",
                actual: null,
                severity: "medium",
                source: element.source ?? null
            });
        }
        if (isInteractive && (element.frame.width < 44 || element.frame.height < 44)) {
            issues.push({
                elementId,
                component: element.component,
                type: "accessibility",
                property: "tapTarget",
                expected: "at least 44x44",
                actual: `${element.frame.width}x${element.frame.height}`,
                severity: "high",
                source: element.source ?? null
            });
        }
    }
    for (const [identifier, count] of ids) {
        if (count > 1) {
            issues.push({
                elementId: identifier,
                type: "accessibility",
                property: "duplicateIdentifier",
                expected: "unique identifier",
                actual: `${count} occurrences`,
                severity: "medium"
            });
        }
    }
    return issues;
}
