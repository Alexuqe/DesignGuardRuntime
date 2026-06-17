export type Severity = "low" | "medium" | "high"

export interface DGFrame {
  x: number
  y: number
  width: number
  height: number
}

export interface DGTokenReference {
  kind: "color" | "font" | "radius" | "spacing" | "size" | "unknown"
  name: string
}

export interface DGElementSnapshot {
  id?: string | null
  component?: string | null
  type: string
  text?: string | null
  frame: DGFrame
  font?: {
    familyName?: string | null
    pointSize?: number | null
    weight?: string | null
    token?: string | null
  } | null
  colors?: {
    background?: string | null
    text?: string | null
    tint?: string | null
  } | null
  cornerRadius?: number | null
  accessibility?: {
    identifier?: string | null
    label?: string | null
    traits?: string | null
    isAccessibilityElement?: boolean | null
  } | null
  source?: {
    file: string
    line: number
  } | null
  tokens: DGTokenReference[]
}

export interface DGRuntimeSnapshot {
  sessionId: string
  app: {
    bundleId: string
    version?: string | null
    build?: string | null
  }
  device: {
    name: string
    systemName: string
    systemVersion: string
    scale: number
  }
  screen: {
    name: string
    route?: string | null
  }
  elements: DGElementSnapshot[]
  screenshot?: unknown
  createdAt: string
}

export interface SnapshotUploadPayload {
  snapshot: DGRuntimeSnapshot
  screenshotBase64?: string | null
}

export interface ComponentContract {
  height?: number
  minWidth?: number
  minHeight?: number
  cornerRadius?: number
  backgroundColor?: string
  textColor?: string
  font?: string
}

export interface ComparisonIssue {
  elementId: string
  component?: string | null
  type: "layout" | "color" | "typography" | "radius" | "accessibility"
  property: string
  expected?: unknown
  actual?: unknown
  severity: Severity
  source?: {
    file: string
    line: number
  } | null
}
