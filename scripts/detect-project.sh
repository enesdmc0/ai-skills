#!/bin/bash
set -euo pipefail

cd "$CLAUDE_PROJECT_DIR" || exit 1

PROJECT_INFO=""

# Framework detection
if [ -f "next.config.ts" ] || [ -f "next.config.js" ] || [ -f "next.config.mjs" ]; then
  PROJECT_INFO="Next.js project detected"
  echo "export PROJECT_TYPE=nextjs" >> "$CLAUDE_ENV_FILE"
elif [ -f "vite.config.ts" ] || [ -f "vite.config.js" ]; then
  PROJECT_INFO="Vite project detected"
  echo "export PROJECT_TYPE=vite" >> "$CLAUDE_ENV_FILE"
fi

# ORM detection
if [ -f "drizzle.config.ts" ] || [ -f "drizzle.config.js" ]; then
  echo "export HAS_DRIZZLE=true" >> "$CLAUDE_ENV_FILE"
fi

# Supabase detection
if grep -q "supabase" package.json 2>/dev/null; then
  echo "export HAS_SUPABASE=true" >> "$CLAUDE_ENV_FILE"
fi

# Package manager detection
if [ -f "pnpm-lock.yaml" ]; then
  echo "export PKG_MANAGER=pnpm" >> "$CLAUDE_ENV_FILE"
elif [ -f "bun.lockb" ]; then
  echo "export PKG_MANAGER=bun" >> "$CLAUDE_ENV_FILE"
elif [ -f "yarn.lock" ]; then
  echo "export PKG_MANAGER=yarn" >> "$CLAUDE_ENV_FILE"
else
  echo "export PKG_MANAGER=npm" >> "$CLAUDE_ENV_FILE"
fi

# TypeScript detection
if [ -f "tsconfig.json" ]; then
  echo "export HAS_TYPESCRIPT=true" >> "$CLAUDE_ENV_FILE"
fi

if [ -n "$PROJECT_INFO" ]; then
  echo "$PROJECT_INFO"
fi
