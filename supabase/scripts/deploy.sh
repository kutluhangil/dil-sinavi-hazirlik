#!/usr/bin/env bash
# Phase S deployment helper for Supabase migrations, seeds, and Edge Functions.
# Requires: supabase CLI logged in, linked project, and content/build.py already green.
set -euo pipefail

cd "$(dirname "$0")/../.."
MODE="${1:---release}"

echo "1/4 Checking word tables ($MODE)..."
python3 content/build.py "$MODE"

echo "2/4 Running local security & unit tests..."
(cd supabase/tests && npm test)

echo "3/4 Pushing database migrations..."
supabase db push

echo "4/4 Deploying Edge Functions..."
supabase functions deploy revenuecat-webhook --no-verify-jwt
supabase functions deploy ai-explain --no-verify-jwt
supabase functions deploy delete-account --no-verify-jwt

echo "Done. Next: apply supabase/seed.sql (and content/premium/seed.sql) in SQL Editor and verify Security Advisor."
