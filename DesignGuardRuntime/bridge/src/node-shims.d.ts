declare module "node:http" {
  const value: any
  export = value
}
declare module "node:fs/promises" {
  const value: any
  export = value
}
declare module "node:path" {
  const value: any
  export = value
}
declare module "node:url" {
  export function fileURLToPath(url: string | URL): string
}
declare module "node:assert" {
  const value: any
  export default value
}
declare class Buffer extends Uint8Array {
  static from(input: any): Buffer
  static concat(list: Buffer[]): Buffer
  toString(encoding?: string): string
}
declare const process: any
declare const console: any
