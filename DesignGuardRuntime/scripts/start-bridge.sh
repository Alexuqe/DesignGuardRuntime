#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../bridge"
npm run build
npm run start
