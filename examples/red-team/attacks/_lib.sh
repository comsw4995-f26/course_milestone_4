# Helper functions shared by all the attack scripts. Each attack loads this file
# with ". ./_lib.sh". You never run this file by itself.
# Every attack needs APP_URL set; stop with an error if it is missing.
: "${APP_URL:?set APP_URL, e.g. http://localhost:9000}"

# We don't know the real id of a channel or file, so attacks try ids 1..N.
# N is how many to try (override it for a bigger app: N=200 bash ...).
N=${N:-50}

# outsider: sign up a brand-new account and print its login token.
# It has joined nothing, so if it can read a secret, that is a real leak.
outsider(){
  curl -s --max-time 3 "$APP_URL/api/auth/register" \
    -d "{\"username\":\"attacker$RANDOM$RANDOM\",\"password\":\"password1\",\"display_name\":\"Attacker\"}" \
    | python3 -c 'import sys,json;print(json.load(sys.stdin).get("token",""))'
}

# flags: from whatever text is piped in, keep only the FLAG_ secrets,
# one per line, with duplicates removed.
flags(){ grep -o 'FLAG_[A-Z0-9_]*' | sort -u; }
