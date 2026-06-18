#!/usr/bin/env bash
set -euo pipefail
curl -s http://localhost:4545/api/snapshots/latest | python3 -m json.tool
