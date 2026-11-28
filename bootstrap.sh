#!/usr/bin/env bash
set -euo pipefail

ORG=DEPI-ecom
REPOS=(
  ecom-web
  ecom-api-gateway
  ecom-user
  ecom-catalog
  ecom-search
  ecom-cart
  ecom-order
  ecom-payment
  ecom-deploy
  ecom-infra
)

for r in "${REPOS[@]}"; do
  echo "Upadating repo $r..."
  echo "--------------------------------------------------------------"
  if [ ! -d "$r/.git" ]; then
    echo "Cloning $r..."
    git clone "https://github.com/$ORG/$r.git"
    continue
  fi

  echo "Updating $r..."
  git -C "$r" fetch --all --prune

  # Skip pull if working tree or index has uncommitted changes
  if ! git -C "$r" diff --quiet || ! git -C "$r" diff --cached --quiet; then
    echo "  [skipped pull] $r has uncommitted changes"
    continue
  fi

  # Skip pull if in detached HEAD state
  if ! git -C "$r" symbolic-ref --short -q HEAD >/dev/null; then
    echo "  [skipped pull] $r is in detached HEAD state"
    continue
  fi

  # Pull only fast-forward changes (fails safely if branches have diverged)
  if ! git -C "$r" pull --ff-only; then
    echo "  [skipped pull] $r cannot fast-forward (diverged or no upstream)"
  fi
done

echo "=============================================================="
echo "Workspace ready."