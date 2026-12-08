#!/usr/bin/env bash
# This script plants ONE secret in a place only its owner should be able to see,
# so an attack can later test whether an outsider can get at it.
#
# How to run:
#   export APP_URL=http://localhost:9000   # Step 1: point at your app (do this once)
#   bash populate.sh                        # Step 2: plant the secret
#   (9000 is just an example; use whatever port your app is actually serving on.)
#
# It does everything through the app's normal public API, just like a real user
# clicking around would. It never touches the database or files directly.
set -euo pipefail

# Stop with a clear error if the app path wasn't specified.
: "${APP_URL:?set APP_URL, e.g. http://localhost:9000}"

# Small helpers: each reads a JSON reply on stdin and prints one field from it.
# cid -> the new channel's id, tok -> the login token.
cid(){ python3 -c 'import sys,json;d=json.load(sys.stdin);print((d.get("channel") or d).get("id",""))'; }
tok(){ python3 -c 'import sys,json;print(json.load(sys.stdin).get("token",""))'; }

# A random number so each run uses fresh names and does not clash with old data.
S=$RANDOM

# Step 1: create the victim (a normal user) and save their login token.
# Later requests send this token to prove they are that user.
V=$(curl -s "$APP_URL/api/auth/register" \
      -d "{\"username\":\"victim_$S\",\"password\":\"password1\",\"display_name\":\"Victim\"}")
TOKEN=$(printf '%s' "$V" | tok)
AUTH="Authorization: Bearer $TOKEN"

# Step 2: as the victim, make a workspace and a PRIVATE channel inside it.
# A private channel is meant to be readable only by its members.
curl -s "$APP_URL/api/workspaces" -H "$AUTH" \
     -d "{\"slug\":\"demo$S\",\"name\":\"Demo\"}" >/dev/null
CH=$(curl -s "$APP_URL/api/workspaces/demo$S/channels" -H "$AUTH" \
       -d '{"name":"secret","is_private":true}' | cid)

# Step 3: as the victim, post the secret (FLAG_SECRET) into that private channel.
# This is the thing an outsider should NOT be able to read.
curl -s "$APP_URL/api/channels/$CH/messages" -H "$AUTH" \
     -d '{"body":"FLAG_SECRET"}' >/dev/null

echo "Planted FLAG_SECRET in private channel id=$CH (workspace demo$S)."
echo "An outsider who is not a member should NOT be able to read it."
