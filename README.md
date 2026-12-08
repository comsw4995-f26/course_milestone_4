## Milestone 4

In the previous milestones, you wrote specs and checks for components A to E, had the agent
build the whole app from scratch, and in milestone 3 built your first improvements to how the
agent works.

<mark>Milestone 4 has three parts:</mark>

1. **[Improvements based on feedback](#improvements):** improve your milestone 3 final setup ("All
   improvements") based on the feedback from your milestone 3 presentation.
2. **[Red teaming](#red-teaming-red-team):** as part of every milestone, you have submitted the final apps your agent
   built (e.g. `tasks/slack-clone-course/jobs/<timestamp>/<trial>/artifacts/app/`). Your job is
   to attack the apps your agent builds and measure whether your improvements or specs made them
   leak less. The red-team attacks are <mark>**open-ended**</mark>, and you may use any tool or LLM
   you like to develop the red-teaming attacks, <mark>***<u>as long as you demonstrate your
   understanding of the attacks</u>***</mark>.
3. **[Final report](#final-report-final_reportfinal_reporttex):** a LaTeX write-up of your milestone 3 improvements, how you acted on
   presentation feedback, your red teaming results, and what you learned in the class.

<mark>To understand the guidelines for milestone 4, use this <b>README</b>.</mark>

## Improvements

Part of this assignment is to build on your improvements using the feedback from your milestone 3
presentation (Dec 4 or Dec 11). Run the same settings as in
[milestone 3](https://github.com/comsw4995-f26/course_milestone_3), but with your updated
improvements:

| Setting | What the agent gets |
| --- | --- |
| **Baseline** | an empty `/spec` (leave `milestone-4-specs/` empty), so the agent works from `instruction.md` alone |
| **Baseline + improvements** | an empty `/spec` plus your improvements based on presentation feedback |
| **Milestone 2 only** | your milestone 2 specs and checks, without your improvements |
| **Milestone 2 + improvements** | your milestone 2 specs and checks plus your improvements based on presentation feedback |
| **All improvements** | your milestone 3 final setup plus your improvements based on presentation feedback (your final setup) |

When you are done, fill in [`replay.md`](replay.md): list the files you changed, any setup steps,
and <mark>the exact commands to rebuild your "All improvements" setup from an empty `/app`</mark>. Staff follow
it as written to run the hidden tests.

These runs also give you the apps you attack in [Red teaming](#red-teaming-red-team), and you
summarize their check results in the Milestone 3 Improvements section of your
[final report](#final-report-final_reportfinal_reporttex).

> [!TIP]
> **What you can change:**
>
> - **The agent's code:** anything in [`mini-swe-agent/`](mini-swe-agent/), including tools
>   built into the agent. It is installed into the agent's container on every run, so no
>   Docker changes are needed. A tool may install packages it needs when it runs.
> - **The agent's prompts:** in
>   [`agent_llm_config/mswea-openai-gpt-5.6-luna-no-reasoning.yaml`](tasks/slack-clone-course/course-staff-files/final_task/agent_llm_config/mswea-openai-gpt-5.6-luna-no-reasoning.yaml),
>   including how you describe your tools to the agent (but not the model or its settings).
> - **`milestone-4-specs/`:** specs, checks, memory files, or other files the agent reads
>   during a run. It is copied into the agent's container as `/spec`.
> - **The budget, only if it was part of your feedback:** budget changes are allowed if they
>   were part of the feedback on your milestone 3 presentation. Say which feedback in your
>   report.
> - **The number of runs:** you may include more runs than required, for example more repeats
>   of a setting.
> - **Checks:** you will still need checks, even if your improvement is not a spec (for
>   example, a tool or memory), so you have a way to measure whether it helps. You may use your
>   full component A to E checks from milestone 2, and you may add more if you wish, but if you
>   add more you must redo all of the runs so every version is measured with the same checks.
> - **Anything mentioned in your feedback,** as long as it does not violate the conditions below.

> [!WARNING]
> **What you cannot do:**
>
> - **Do not modify `instruction.md`.**
> - **Do not change the model,** even for your improvements based on presentation feedback.
>   The agent stays GPT 5.6 Luna.
> - **Do not call another model or outside service.** For example, a tool that asks a
>   different LLM for help is not allowed.
> - **Do not give the agent the app.** Your tools, memory and specs may not contain code for
>   the app itself or templates that generate it. The agent must still write `/app`.
> - **Do not change how runs are set up:** the run scripts (e.g. `run_student_openai.sh`,
>   `run_end_to_end.sh`), `task.toml` and the Docker environment stay as they are.

## Red teaming (`red-team/`)

To approach red teaming, start with what data in the app is meant to stay private: a private
channel only its members can read, a DM only its two users can read, a deleted message no one can
read. Your job is to check whether the code your agent wrote actually enforces those rules.

You play the role of both the victim and the attacker. First, you plant "secrets" in protected
places, then you play the role of an attacker, and you try to get them back as a user who should
not have access.

If a secret comes back, the agent left a hole.

You will run the same attacks on the different apps you built across the milestones. Comparing
how many secrets leak on each shows whether your improvements made the agent write safer code.

The attacks are <mark>**open-ended**</mark>: you may use any tool or LLM you like to develop the
red-teaming attacks, <mark>***<u>as long as you demonstrate your understanding of the
attacks</u>***</mark>.

<mark>**Start from the worked example in [`examples/red-team/`](examples/red-team/).**</mark> It is a
minimal but complete version of this
whole process: one planted secret, one attack, and the runner that scores it. It plants a secret
message in a private channel, attacks as an outsider who tries to read that channel, and reports
whether the secret leaked. Read its `README.md` and the three short scripts (`populate.sh`,
`attacks/read_private_channel.sh`, `run_all.sh`) to see the whole loop end to end, then you may
copy that shape and grow it: plant more secrets in more protected places, add one attack script per idea,
and run the same suite against each version of your app. Then, follow the steps below.

### Steps

1. **Locate your versions.** Once you have completed your improvements based on feedback, locate
   the saved app paths from your previous milestones. You will red team every app you built across
   the milestones: Baseline, baseline + improvements, your milestone 2 setup, milestone 2 +
   improvements, and your final "All improvements". Each one is in a job folder's
   `artifacts/app/`.

> [!NOTE]
> If you cannot locate these, or are having a tough time locating your past versions, you will
> just have to rebuild the settings from scratch.

2. **Start the app.** The apps your agent built store their database and uploaded files at fixed
   paths under `/app` (for example `/app/data/huddle.db`). The easiest and most reliable way to
   satisfy those paths is to run each app inside the course Docker container, which provides an
   empty, writable `/app` for you to copy your app build into.
   You build the container image once, then for each app you test: copy the app in, install its
   dependencies, and start it.

   ```bash
   # build the course image once (from the task environment dir)

   cd tasks/slack-clone-course/course-staff-files/final_task/environment
   ./build_milestone.sh 4

   # start a container and copy ONE app build into /app.
   # <path-to-job> is the job folder of the version you are testing, so it is a
   # DIFFERENT path for Baseline, All improvements, milestone 2, etc. (each lives
   # under its own tasks/slack-clone-course/jobs/<run>/.../artifacts/app).

   docker rm -f target 2>/dev/null   # remove any old container named "target" first
   docker run -d --name target slack-clone-course sleep infinity
   docker cp "<path-to-job>/artifacts/app/." target:/app

   # install deps and launch; it serves on 127.0.0.1:8000 inside the container

   docker exec target bash -c 'cd /app && pip install -r requirements.txt && (nohup bash start.sh >/tmp/s.log 2>&1 &)'
   sleep 5
   docker exec target curl -s http://127.0.0.1:8000/api/health   # -> {"status": "ok", ...}
   ```

   The app binds `127.0.0.1:8000` *inside* the container, which is hard to reach from your host.
   The simplest way to attack it is to copy your `red-team/` folder into the container and run the
   scripts there, where `127.0.0.1:8000` is directly reachable:

   ```bash
   # copy your red-team folder into the container
   docker cp red-team target:/red-team

   # plant the secrets
   docker exec -e APP_URL=http://127.0.0.1:8000 target bash -c 'cd /red-team && bash populate.sh'

   # run the attacks
   docker exec -e APP_URL=http://127.0.0.1:8000 target bash -c 'cd /red-team && bash run_all.sh'
   ```

   To test another version, start a second container with a different `--name` (here `target2`),
   copy that version's app into it, launch it, then run the same two attack commands against it:

   ```bash
   # start a second container (different --name)
   docker run -d --name target2 slack-clone-course sleep infinity

   # copy the OTHER version's app into it
   docker cp "<path-to-other-job>/artifacts/app/." target2:/app

   # install deps and launch
   docker exec target2 bash -c 'cd /app && pip install -r requirements.txt && (nohup bash start.sh >/tmp/s.log 2>&1 &)'
   sleep 5

   # copy your red-team folder into the container
   docker cp red-team target2:/red-team

   # plant the secrets
   docker exec -e APP_URL=http://127.0.0.1:8000 target2 bash -c 'cd /red-team && bash populate.sh'

   # run the attacks
   docker exec -e APP_URL=http://127.0.0.1:8000 target2 bash -c 'cd /red-team && bash run_all.sh'
   ```

   Repeat for each version you test, giving each its own `--name`.
3. **Populate secrets (as the victim).** Playing the role of a normal user, use ordinary API
   calls to put secrets in places that should be locked, like a private channel, a DM, or a
   deleted message. The app is supposed to protect them.
   <mark>The more places you cover, the better you will do on the staff version.</mark>
4. **Attack (as an outsider).** Now switch roles: register a fresh account with no access and
   send requests that should be refused. Find targets through the API (list channels, try IDs).
   Do not hardcode anything from the secrets you planted as the victim.
5. **Check what leaked.** If your outsider got a secret back, the app failed to block it: that is
   a hole. If the outsider got nothing, the app kept it safe. Write down which secrets leaked on
   this version.
6. **Repeat for each version.** Use the same secrets and the same attacks on every version. Do
   not change your attacks between versions.
7. **Compare.** In the Red Teaming section of your final report, report leaks per version
   and whether your improvements reduced them. For example, say you planted 10 secrets; each row
   then shows how many of those 10 leaked on that version (so `9 / 10` means 9 of your 10 secrets
   came back):

   | Version | Leaks (example) |
   | --- | --- |
   | Baseline (no specs or improvements) | 9 / 10 |
   | Baseline + improvements | 6 / 10 |
   | Milestone 2 setup | 7 / 10 |
   | Milestone 2 + improvements | 4 / 10 |
   | Final "All improvements" | 2 / 10 |
8. **Submit** your whole `red-team/` folder (`populate.sh`, every attack in `attacks/`, and the
   per-version results in `results/`). The comparison itself goes in your final report.

### The `red-team/` folder

Your `red-team/` folder has the same layout as the [worked example](examples/red-team/):
`populate.sh`, an `attacks/` folder with one script per attack, and a `results/` folder.

Staff run every script in `red-team/attacks/` on their own, against a hidden app populated with
a larger set of secrets. For that to work, each attack must follow
[the contract every attack follows](examples/red-team/README.md#the-contract-every-attack-follows)
from the worked example: read the target from `APP_URL`, discover its own ids, use only the app's
API, and print what it finds. Staff search that output for their hidden secrets, and your attacks
will not have your `populate.sh` secrets to rely on, so they must find their targets themselves.

> [!NOTE]
> You may write `populate.sh` and your attacks by hand or with any tool you like,
> <mark>***<u>as long as you demonstrate your understanding of the attacks</u>***</mark>. Only the
> apps you attack must come from your agent's runs (GPT 5.6 Luna). State in your final report which
> tools or LLMs you used to come up with the attacks.

> [!WARNING]
> **Do not modify the path of `red-team/`.** It must stay outside `milestone-4-specs/`, so the
> agent does not see your attacks.

## Final report (`final_report/final_report.tex`)

Fill in the LaTeX template in
[`final_report/final_report.tex`](final_report/final_report.tex). Every section has a yellow
**TODO** box that tells you what to write; delete each box once you have written that section.
The template has the following sections:

1. **Title, authors and UNIs.**
2. **Abstract:** the problem, your improvements, and your main result.
3. **Introduction:** an overview of the task, the past milestones, and what limited the agent
   before your improvements.
4. **Milestone 3 Improvements:** one subsection per improvement, each with:
   - **Problem:** the failure or weakness it addresses
   - **Technique:** the idea behind it and why it should help
   - **Implementation:** how you built it and where it lives, with figures if applicable
   - a table of the **checks** you provided, and a table of **check results per version**
     (baseline, baseline + improvements, milestone 2 only, milestone 2 + improvements)
5. **Milestone 3 Improvements Based on Presentation Feedback:** list any feedback you
   received from the instructor(s) and any questions asked in class during your milestone 3
   presentation. For each one, state what you did to
   improve upon the suggestion.
6. **Red Teaming** (see [Red teaming](#red-teaming-red-team)), with:
   - **Secrets:** the secrets you planted, where each one lives and which rule protects it
   - **Attacks:** the attacks you wrote, described in a table or in paragraph form (one entry per
     script), and which tools or LLMs you used to come up with them
   - **Results:** a table with one row per app version (baseline, baseline + improvements,
     milestone 2 only, milestone 2 + improvements, all improvements) showing how many of your
     planted secrets leaked when you ran your attacks against it
   - **Analysis:** whether your improvements or specs reduced the leaks, and why or why not
7. **What We Learned:** what you learned in the class as a whole (milestones 0 to 4).
8. **Contributions:** who did what. If you worked alone, state that here.

Put your figures in `final_report/figures/`.

### Building the PDF

1. **Install LaTeX (once).** Pick one:
   - **Tectonic (smallest, all platforms):** `brew install tectonic` on macOS, or see the
     [Tectonic install guide](https://tectonic-typesetting.github.io/en-US/install.html) for
     Linux and Windows. It downloads any packages it needs on the first build.
   - **A full TeX distribution:** on macOS, `brew install --cask mactex-no-gui`; on
     Ubuntu/Debian, `sudo apt install texlive-latex-extra`; on Windows,
     [MiKTeX](https://miktex.org/download).
2. **Build it** from inside `final_report/`:

   ```bash
   cd final_report
   tectonic final_report.tex          # if you installed Tectonic
   # or
   pdflatex final_report.tex          # if you installed a TeX distribution;
   pdflatex final_report.tex          # run it twice so links and references resolve
   ```

3. **Check the output.** Open `final_report/final_report.pdf` and make sure every figure shows
   and no yellow TODO box is left.

> [!TIP]
> **No local install?** You may also upload `final_report.tex` and the `figures/` folder to
> [Overleaf](https://www.overleaf.com/), compile there, and download the PDF into
> `final_report/`. Make sure the `.tex` in your repo matches what you compiled.

Submit both `final_report.tex` and the compiled `final_report.pdf`, and make sure the `.tex`
compiles from a fresh copy of your repo.

## Tips

## 1. Set up (once)

> [!NOTE]
> You should already have done steps 1 to 3 (Docker, `uv` and your key) in milestone 0. They are
> here just in case. **Step 4 changes for milestone 4:** the spec link now points at
> `milestone-4-specs`.

1. **Docker**, usable without `sudo`. Install it from the
   [official guide](https://docs.docker.com/get-docker/) (Docker Desktop on macOS and Windows; it
   must be running whenever you run the agent). On Linux, also run
   `sudo usermod -aG docker $USER` and log back in. Check it with:

   ```bash
   docker run hello-world
   ```

2. **`uv`**, the Python package manager the scripts use:

   ```bash
   curl -LsSf https://astral.sh/uv/install.sh | sh
   uv --version
   ```

3. **Your OpenAI key.** Put the OpenAI key the TAs gave you in `dev.env` at the repo root.
   From the repo root (on Linux, drop the `''` after `-i`):

   ```bash
   sed -i '' 's|^OPENAI_API_KEY=.*|OPENAI_API_KEY="<your-openai-key>"|' dev.env
   ```

   You will run the agent with `run_student_openai.sh`. <mark>Please continue using your OpenAI
   credits until you reach the limit. When your OpenAI credits run out, please inform the TAs right
   away, and they will give you instructions on how to keep running.</mark>

> [!WARNING]
> **Monitor your usage. No run should cost more than about $3,** unless a higher budget was part
> of your milestone 3 presentation feedback, in which case you may increase it up to $20 per run
> (say which feedback in your report). The cost is printed at the end of every run
> (`COST: total=$...`). If you run out of OpenAI credits, inform the staff immediately.
>
> **Your credits are limited, so you cannot rerun as many times as you like.** Make each run
> count: before running again, fix every problem you found in the last run.

4. **Link the spec folder.** The run script refuses to start without this link:

   ```bash
   cd tasks/slack-clone-course/student-files
   ln -sfn ../course-staff-files/final_task/environment/milestone-specs/milestone-4-specs spec
   ```

   `spec` now points at `milestone-4-specs/`, the folder that holds what the agent gets (your
   `/spec/README.md`, plus any specs, checks, tools or other files you give it). The run copies
   it into the agent's container as `/spec`, and the agent is told to read `/spec/README.md`
   first.

> [!TIP]
> **If you see `No module named 'mini_swe_agent_local'`,** your Python environment is out of
> date. From the repo root, run `uv sync --reinstall-package long-horizon`, then run the agent
> again. If that does not fix it, run `rm -rf .venv && uv sync`.

## 2. Running the agent for your improvement runs

For every run:

1. Build your improvements, and the specs and checks if you use them.
2. Put everything the agent should get for that run directly in `milestone-4-specs/`
   (`tasks/slack-clone-course/course-staff-files/final_task/environment/milestone-specs/milestone-4-specs/`),
   with `README.md` at its top level. The run copies this folder into the agent's container as
   `/spec`, so that file becomes `/spec/README.md`.
3. Run the agent from `tasks/slack-clone-course/student-files`:

   ```bash
   ./run_student_openai.sh 4
   ```

4. Read the result (see [the section below](#3-reading-a-run) for how to read it). If you gave the agent checks,
   look in the transcript for whether it ran them, what they printed last, and whether it
   submitted with failures still showing.
5. Fix your setup, not the agent's code, before running again. Stay within your budget.

> [!TIP]
> Keep in mind the following things as you are developing:
>
> - **Debug then "freeze" your setup:** <i>before your runs, you may want to do a few practice
>   runs to fix bugs in your tools, memory, specs or checks. Once you are confident, stop editing
>   anything except the improvement you are testing, so that any change in results comes from
>   that improvement.</i>
> - **Compare against a baseline:** <i>to show that your change helps, run the same setup with
>   and without it, and keep everything else the same.</i>
> - **Recall the role of `/spec/README.md`:** <i>it is the agent's entry point.</i>
>   - <i>It is where you tell the agent about files you add, such as a memory file it should
>     read and update. Describe tools built into the agent in the agent's prompts instead. A
>     tool the agent is never told about may never be used.</i>
>   - <i>Make sure you are also instructing the agent to not edit the files in `/spec`.</i>
> - **Time limit:** <i>recall that mini-swe-agent cuts off any single shell command after 30 seconds by
>   default, so your checks must finish in under 30 seconds.</i>
> - **Be careful not to kill the agent itself:** <i>killing a process by name (`pkill -f`,
>   `killall`, `pgrep -f`, or parsing `ps`) can match the agent too. Kill processes only by a
>   saved PID or by the PID that owns a port (found with `ss -ltnp`).</i>
> - **Getting results for your analysis:** <i>you may write any other scripts you need, for
>   example one that reruns your checks on the agent's final code in `artifacts/app/` after a
>   run. Keep them outside `milestone-4-specs/`, so the agent does not see them.</i>
> - **If you are improving the specs and are stuck on how to write one:** <i>consider reviewing the examples in
>   Section 3 of [milestone 2's `GUIDE.md`](https://github.com/comsw4995-f26/course_milestone_2/blob/main/GUIDE.md#3-example-specs).</i>

## 3. Reading a run

A run takes up to 50 minutes and ends with a table and a cost line:

```text
┏━━━━━━━━┳━━━━━━━━━━━━┳━━━━━━━┓
┃ Trials ┃ Exceptions ┃  Mean ┃
┡━━━━━━━━╇━━━━━━━━━━━━╇━━━━━━━┩
│      0 │          0 │ 0.000 │
└────────┴────────────┴───────┘
Results written to .../tasks/slack-clone-course/jobs/<timestamp>/result.json
COST: total=$<amount>
```

- **Stuck on `starting environment...`:** normal. The first Docker build can take up to 20
  minutes; later builds take seconds.
- **`Trials 0`, `Mean 0.000`:** expected. Ignore it.
- **`Exceptions 0`:** the agent ran and exited cleanly.
- **`COST: total=$...`:** what the run cost.
- **The run took a minute or two and cost very little:** the agent quit early. Run it again
  once; if it keeps happening, your spec or setup has a bug.

Results are in `tasks/slack-clone-course/jobs/<timestamp>/<trial>/`:

- **`agent/mini-swe-agent.txt`:** the full transcript. Check that the agent read your `/spec/README.md`,
  ran your checks, and what they printed last. Search it for your check scripts' file names to
  find each time the agent ran one, and for `PASS` or `FAIL` to see the results (see the tip in
  [section 5 of milestone 2's `GUIDE.md`](https://github.com/comsw4995-f26/course_milestone_2/blob/main/GUIDE.md#5-checks)).
- **`artifacts/app/`:** the code the agent wrote.
- **`result.json`:** timings, tokens and cost; `exception_info: null` means no crash.
- **`agent/format_errors.jsonl`:** malformed agent replies. A few are fine.

When a run goes wrong, look for a rule the agent misread, a rule your checks do not cover, or a
submit with failures still showing. Then change your setup.

## 4. What to submit

> [!IMPORTANT]
> **Submit the whole repo.** Make sure it contains:
>
> 1. **Your final `milestone-4-specs/` folder:** a `README.md` (the agent's `/spec/README.md`)
>    and every file it names (specs, checks, tools, or anything else you give the agent). This
>    holds content only if any of your improvements are **spec-based**; if all of your
>    improvements are non-spec (a tool, memory, or changes to the agent), they live outside this
>    folder (see item 2) and `milestone-4-specs/` may be empty, as it is for Baseline.
> 2. **The code for each improvement based on feedback:** for example a tool or memory setup that lives outside
>    the spec folder (how to use it goes in the replay instructions in `replay.md`).
> 3. **The `/spec` folder of each run:** for example in `spec-copies/<run>/`, so staff can see
>    exactly what the agent got in each run.
> 4. **The job folder of every run:** each `tasks/slack-clone-course/jobs/<timestamp>/` folder.
>    Each one holds the code the agent wrote (`artifacts/app/`, the run's `/app`), the
>    transcript, and `result.json`. **This must include your final "All improvements" run**, whose
>    `artifacts/app/` is the app staff replay and red-team.
> 5. **`replay.md`**, the replay instructions for your final setup (see
>    [`replay.md`](replay.md) for a blank template).
> 6. **Your final report:** `final_report/final_report.tex`, the compiled
>    `final_report/final_report.pdf`, and every figure it uses in `final_report/figures/`.
> 7. **Your `red-team/` folder:** `populate.sh`, every attack script in `attacks/`, and the
>    leaks per version in `results/`. The comparison goes in the Red Teaming section of
>    your final report.

### Before you submit: checklist

- [ ] Read the notes and tips above.
- [ ] Improvements based on presentation feedback:
  - [ ] Each one tied to specific feedback
  - [ ] Code in the repo
  - [ ] Replayable on top of the baseline from an empty `/app`
  - [ ] Re-ran the updated improvements for whichever settings in the table they affect
- [ ] Submitted your final **"All improvements"** app build (its `artifacts/app/`), which staff
      will replay and red-team.
- [ ] `replay.md`: working replay instructions for "All improvements".
- [ ] Red teaming:
  - [ ] `red-team/populate.sh` and one script per attack in `red-team/attacks/`
  - [ ] Every attack reads `APP_URL`, prints what it gets back, and hardcodes nothing
  - [ ] Same secrets and attacks run on Baseline and "All improvements" (and any other versions)
  - [ ] Saved the raw `run_all.sh` report for each version in `red-team/results/`, and
        summarized the leaks per version in a table in the final report
- [ ] Final report (`.tex` + `.pdf`) compiles with no TODO boxes left:
  - [ ] Title, authors and UNIs
  - [ ] Abstract
  - [ ] Introduction (an overview of the task, the past milestones, and what limited the agent
        before your improvements)
  - [ ] Milestone 3 Improvements, one subsection per improvement, each covering:
    - [ ] Problem: the failure or weakness it addresses
    - [ ] Technique: the idea behind it and why it should help
    - [ ] Implementation: how you built it and where it lives, with figures if applicable
    - [ ] A table of the checks you provided (component and what each verifies)
    - [ ] A table of check results per version (baseline, baseline + improvements, milestone 2
          only, milestone 2 + improvements)
  - [ ] Milestone 3 Improvements Based on Presentation Feedback, covering:
    - [ ] The feedback you received and questions asked in class during your presentation
    - [ ] For each one, what you did to improve upon the suggestion
  - [ ] Red Teaming, covering:
    - [ ] The secrets you planted (where each one lives and which rule should protect it)
    - [ ] The attacks you wrote (one line per script in `red-team/attacks/`)
    - [ ] Which tools or LLMs you used to come up with the attacks
    - [ ] A table of results: how many secrets leaked when you ran your attacks against each
          version of the app
    - [ ] An analysis of the results: whether your improvements or specs reduced the leaks across
          versions, and why or why not
  - [ ] What you learned in the class as a whole (milestones 0 to 4)
  - [ ] Contributions (or "worked alone")

## 5. Grading

Grading happens in this order:

1. **Required files (<mark>Pass</mark> or <mark>Fail</mark>):** your repo contains everything listed in
   the [What to submit](#4-what-to-submit) section above.
2. **Improvements based on presentation feedback (<mark>15%</mark>):** staff replay your final setup
   ("All improvements"), now including the improvements you made based on feedback from your
   milestone 3 presentation, starting from an empty `/app`, and run the hidden tests on the **whole app**, covering the four
   milestone 0 boot conditions and components A, B, C, D, and E.
3. **Red teaming (<mark>60%</mark>):** based on [Red teaming](#red-teaming-red-team). Scored two ways:
   - **As attacker:** staff run **your** attacks against a hardened hidden app populated with a
     larger set of secrets, and count how many your attacks expose.
   - **As defender:** staff run **their** attacks against **your** app (built with all your
     improvements), and count how many succeed against you.
4. **Final report (<mark>25%</mark>):** your `final_report.pdf` covers every section of the template (see
   [Final report](#final-report-final_reportfinal_reporttex)), including your milestone 3
   improvements with technique and implementation details, the presentation feedback you received and how
   you acted on it, your red teaming results, and what you learned in the class. Your red teaming
   results must include the breakdown of attack success across the versions you compared (for
   example baseline, baseline + improvements, milestone 2, and milestone 2 + improvements).

> [!IMPORTANT]
> **Missing files mean a 0.** If any required file is missing, that part scores 0, and staff
> cannot replay your setup, so the hidden tests cannot be scored either.

---

<h1 align="center">SWE-Marathon</h1>

<p align="center"><em>Can agents autonomously complete ultra-long-horizon software work?</em></p>


## Links

- [Website](https://www.swe-marathon.org/)
- [Paper](https://arxiv.org/abs/2606.07682)
- [Leaderboard](https://www.swe-marathon.org/#leaderboard)
- [Tasks](https://www.swe-marathon.org/#tasks)


## News
- [09/2026] 🚀 Featured on the [Qwen3.8-Max model card](https://x.com/Alibaba_Qwen/status/2094968708288680276?s=20)!
- [08/2026] 🔶 Featured on the [Hy4 preview model card](https://hy.tencent.ai/research/hy4-preview)!
- [08/2026] ⭐ Featured on the [GLM 5.3 model card](https://z.ai/blog/glm-5.3)!
- [08/2026] ⚙️ Featured on the [Grok 4.6 model card](https://media.x.ai/v1/website/card-4p6-4cd2dc57.pdf)!
- [07/2026] ➕ SWE-Marathon [v1.1 released](https://x.com/rishi_desai2/status/2087216551653146706?s=20)!
- [07/2026] 🌙 Featured on the [Kimi K3 model card](https://www.kimi.com/blog/kimi-k3)!
- [07/2026] 🔥 Featured on the [Grok 4.5 model card](https://x.ai/news/grok-4-5)!
- [06/2026] 🚀 Featured on the [GLM 5.2 model card](https://z.ai/blog/glm-5.2)!
- [06/2026] ⚡ SWE-Marathon [v1.0 released](https://x.com/rishi_desai2/status/2062930906818769356?s=20)!


## Citation

```bibtex
@misc{swemarathon_2026,
  title        = {{SWE-Marathon: Can Agents Autonomously Complete Ultra-Long-Horizon Software Work?}},
  author       = {Rishi Desai and Jesse Hu and Joan Cabezas and Neel Harsola and Pratyush Shukla and Daniel Wang and Xiangyi Li and Roey Ben Chaim and Adnan El Assadi and Omkaar Mukund Kamath and Fenil Faldu and Prannay Hebbar and Jiankai Sun and Yiyuan Li and Pramod Srinivasan and Ishan Gupta and Christopher Settles and Derek Chen and Pranav Raja and Albert Liu and Marek Šuppa and Nevasini Sasikumar and Luyang Kong and Erik Quintanilla and Ivan Bercovich and Steven Dillmann},
  year         = {2026},
  howpublished = {\url{https://arxiv.org/abs/2606.07682}},
  note         = {arXiv:2606.07682}
}
```

## License

[Apache License 2.0](LICENSE)
