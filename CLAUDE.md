<!-- BEGIN RIG-ROUTING (generated from ais-os/system/templates/rig-routing-block.md by ais-os/scripts/dev-sync/apply_routing_block.py; edit the template, not this block) -->
## RIG routing (VS Code, Claude Code, any editor chat)

Rules: `ais-os/system/EDITOR-ROUTING.md`. How all work moves: `ais-os/references/agentic-layer/work-structure-2026-12-01.md`.

- Do it here only when it is one repo, small and clear, tests run in minutes, someone is watching, and it touches no client production, money, credentials or sending. Otherwise send it to the RIG.
- Send to the RIG when it is multi part or parallel, over about 15 minutes, a client build, needs GPU or local models, can run overnight, spans two or more repos, or is stuck on the same failure twice. When unsure, send it.
- Update existing code: `git pull --ff-only`, `git switch -c fix/<name>`, never commit to main, run the tests, commit, `git push -u origin <branch>`, `gh pr create`. The push is the sync; the RIG sees it within 5 minutes.
- Ticket for the RIG (interim until `rig submit` is merged, follow through issue #358): `gh issue create --repo thanhdinhh-AI/ais-os --label adw --label p2 --title "[feature] <title>" --body-file ticket.md`. First line `Project: <key>`, then `Area: <part>` when known, then a `### Done when` list of `- [ ]` checks. A finished branch uses title `[ship]`, label `ship` and a `Branch: <branch>` line.
- Held for Thanh's yes: client production, money, credentials, anything sent to a client. In a client repo, push the branch and stop; no merge.
- New automations start in test mode: register with `testmode.register`, route outward acts through `testmode.act`, log `~/central/testmode/test-mode-log.md`; live only by `testmode golive <name> --instruction <id>` on Thanh's yes (work-structure section 8).
- Never edit `~/ais-os/trees/*` (ADW worktrees), never force push, never print secrets or .env.
- Services we use (Netlify for sites, Tailscale Funnel for public links, Supabase, n8n, Google Workspace) and ones we do not (Cloudflare, Hostinger, Vercel): `ais-os/system/STACK.md`. Suggest nothing off that list unless nothing on it can do the job.

### Lives on the RIG

The RIG is the source of truth for everything below. If a laptop copy exists, treat the RIG copy as the truth and never edit the laptop duplicate of a RIG-only folder. To change it, edit on the RIG (VS Code Remote SSH) or send a ticket.

| What | Exact RIG path | From the laptop |
|---|---|---|
| Client folders (plans, run logs, prep) | `~/central/clients/<slug>` (adam-lambert, keyrenter, unsliced, bni-tulsa, eo-tulsa, vault) | `ssh rig`, Remote SSH |
| Test mode registry, log and weekly digests | `~/central/testmode/` | `ssh rig`, Homebase Files |
| Client lifecycle test mode log (since 2026-12-03 a pointer to `~/central/testmode/`) | `~/central/clients/_lifecycle/test-mode-log.md` | `ssh rig` |
| Work repos and project folders | `~/central/work/<name>` | `git push` and `git pull` through GitHub, or Remote SSH |
| ais-os references, meetings, transcripts, context | `~/ais-os/references/` (`clients/`, `meetings/`, `meetings/transcripts/`), `~/ais-os/context/` | `git pull` in `C:\dev\ais-os`, or `ssh rig` |
| Recordings and their transcripts | `~/central/recordings/<date>`, `~/central/work/thanh-mind/transcripts` | `ssh rig` |
| Footage (hundreds of GB, never copy down) | `~/central/footage/{gopro1,gopro2,laptop-videos-gopro}` | `ssh rig` only |
| Business docs, operating rules, business event log | `~/central/business` (event log `~/central/business/events.jsonl`, read with `python3 ~/ais-os/scripts/bizlog/cli.py tail`; README `ais-os/scripts/bizlog/README.md`) | `ssh rig` |
| Homebase (the running app) | `~/homebase`, service `homebase.service` | `ssh rig`; code through git |
| Vector index over `~/central/work` | Postgres schema `worksearch`; `python3 ~/central/repos/work-indexer/workindex/cli.py query "TEXT" --json -n 5` | `ssh rig` |
| Goal loop goals, runs, usage | `~/central/goal-loop/` | `ssh rig` |
| Ops, intake, jobs, logs, ADW logs | `~/central/ops`, `~/central/intake`, `~/central/jobs`, `~/central/logs`, `~/ais-os/logs` | `ssh rig` |
| Laptop folders already moved (a pointer folder with README-ON-RIG.md is left behind) | `C:\dev\_archive`, `ais-os-eval`, `brand`, `homebase-transfer`, `personal`, `keyrenter-email-triage`, `video-work` -> `~/central/work/<same name>` | `ssh rig`, Remote SSH |
<!-- END RIG-ROUTING -->
