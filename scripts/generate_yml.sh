#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

mkdir -p ./config/yaml

dhall-to-yaml-ng --preserve-null --generated-comment \
  --file ./config/dhall/courses.dhall \
  --output ./config/yaml/courses.yml

dhall-to-yaml-ng --preserve-null --generated-comment \
  --file ./config/dhall/authors.dhall \
  --output ./doc/contributors.yml
