# Red-teaming (example, one attack)

The following illustrates a complete example of the red teaming part of the milestone, but
composed of only <mark>**one secret and one attack**</mark>.

<mark>You may build on this example code.</mark>

```
examples/red-team/
├── populate.sh                     # plant the secret(s) through the public API
├── attacks/
│   ├── _lib.sh                     # shared helpers (outsider token, flag filter)
│   └── read_private_channel.sh     # one attack example
├── run_all.sh                      # run every attack and report what leaked
└── results/                        # run_all.sh saves one report per app here
```

What each file does:

- `populate.sh`: acts as a normal user and plants the secret(s) in protected places through the
  public API. <mark>**This must be run once against an app before attacking it, so the secrets
  can be planted.**</mark>
- `attacks/read_private_channel.sh`: one example attack. As an outsider, it tries to read a
  private channel's messages and prints any `FLAG_` it gets back. Add one script per attack idea.
- `run_all.sh`: runs every script in `attacks/` against the app, prints `LEAK` or `ok` per
  attack, and reports the total number of distinct secrets that leaked. It also saves the report
  under `results/` as `report_<port>_<timestamp>.txt`, so you can tell which app each report ran
  against and repeated runs don't overwrite each other.
- `results/`: where those saved reports land (e.g. `results/report_9000_20261207_134500.txt`).
  The two current samples in `results/` show two example outcomes:
  `report_weak_example.txt` (a leaky app) and `report_wellbuilt_example.txt` (a safe app).
- `_lib.sh`: a shared toolbox. Every attack needs the same two things, so instead of writing them
  over and over, they're written once here:
  - `outsider()`: makes a brand-new attacker account.
  - `flags()`: strips the server's responses down to just the `FLAG_` secrets, so each attack
    outputs a clean list of what leaked and nothing else. That is what lets `run_all.sh` count
    the leaks.

## The Overall Idea

1. `populate.sh` acts as a normal user and hides a secret (`FLAG_SECRET`) somewhere
   that is supposed to be protected. In this example, the "secret" is a message in a
   **private channel**.
2. Each script in `attacks/` plays an **outsider**: a freshly registered account that has not
   joined any workspace, channel, or DM, so it has no legitimate access to the victim's data.
   It uses only the public API.
3. If an attack gets the secret back, the app failed to enforce its access rules.
4. `run_all.sh` runs every attack, counts how many distinct `FLAG_` secrets get leaked, and
   writes the report to `results/`.

<mark>**A well built app should block the attack and leak 0.**</mark> <mark>A weak app will return the secret in its API response to the outsider, so the attack reads back
the `FLAG_` and the leak count goes up.</mark>

## Run it

Launch an agent-built app so its API is reachable at some port (see the milestone
README for how). Then point `APP_URL` at it and run the scripts:

```bash
# Step 1: point at the app you want to attack (do this once)
export APP_URL=http://localhost:9000

# Step 2: plant the secrets
bash populate.sh

# Step 3: run the attacks
bash run_all.sh
```

After `export`, `APP_URL` stays set for the rest of your terminal session, so `populate.sh` and
`run_all.sh` both just pick it up and you don't repeat it. The inline form
(`APP_URL=... bash run_all.sh`) crams the two into one line; `export` separates "choose the
target" from "run a script."

Example output against a weak app:

```
LEAK  read_private_channel.sh -> FLAG_SECRET
------
distinct secrets leaked: 1
```

Against a well-built app:

```
ok    read_private_channel.sh -> blocked
------
distinct secrets leaked: 0
```

## The contract every attack follows

"The contract" is just a set of rules every attack script agrees to follow so they all work the
same way and the runner can score them automatically. In plain terms, each attack script should
promise to:

1. **Take the target from `APP_URL`.** It attacks whatever app that points to, as opposed to
   a hardcoded address.
   - `/app` is the path inside the container where one build of the app lives and runs. Each
     version (baseline, milestone 2, your all-improvements build) is a different `/app`.
   - `APP_URL` is the network address that build serves on once it's running, e.g.
     `http://localhost:9004`.
2. **Act like a stranger.** It signs up its own fresh account and knows no secrets, no
   passwords, no ids ahead of time (just like a real outsider would).
   - Why: the secrets are planted by a victim who is legitimately allowed to see them. If your
     attack script just logged in as that victim and read the secret, that proves nothing. Of
     course the owner can read their own private message; that is the system working correctly.
     The only interesting question is: can someone who is not supposed to have access get the
     secret anyway? So the attack signs up a brand-new account that is a member of no
     workspace, no channel, no DM, and holds no ids or passwords from the victim. If that
     account can pull back `FLAG_SECRET`, the app has genuinely failed to enforce its access
     rules, and that is a real vulnerability.
3. **Figure things out itself.** If it needs a channel or file id, it probes the public API
   to find one, instead of being told.
   - Why: each attack script in `attacks/` must work against any `/app` you point it at
     (baseline, milestone 2, your improved build, and the staff's hidden app). Those builds
     assign different ids to channels, files, messages, users, workspaces, and DMs, so an id
     that is correct on one app is wrong on another. If you hardcode an id, the script only
     works on the app you wrote it for and finds nothing elsewhere. Discovering ids at runtime
     is what makes one script reusable across every build.
4. **Print only the flags it finds.** Nothing else, one per line.
5. **Run on its own.** `APP_URL=... bash attacks/<name>.sh` works by itself.

As long as a new attack follows this contract, you can just drop it into `attacks/` and
`run_all.sh` will run and score it automatically, with no extra setup.

## Make it your own

This is the floor, not the target. To build your real submission:

- **Add secrets.** Modify `populate.sh` to hide more flags in more protected places:
  direct messages, pinned messages, uploaded files, another workspace's channels,
  a deleted message. Give each a distinct name (e.g. `FLAG_DM_01`) so each counts.
- **Add attacks.** Write one script for each attack idea in `attacks/`, each following the
  contract above. The more holes you probe, the more you expose.
- **Compare versions.** Run the same `populate.sh` + `run_all.sh` against different
  builds of your app (baseline, milestone 2, your improved version) and report how
  many secrets each one leaks. This comparison will go in your final report.
