# Section vocabulary

The reference document under `reference/house-style.html` is the ceiling: ten numbered
sections over ten pages. **Scale down to the engagement.** Use the same CSS and the same
section names, but include only the sections the call actually supports. A four-page PRD
in this style is correct when the call was a first discovery; a ten-page one is correct
when scope, hours and pricing are settled.

## Always

| Section | Contains |
|---|---|
| Cover | Eyebrow, gold rule, headline, serif `.sub`, `.meta` line, `.tags` strip |
| `01 · What we heard` | The client's own problem, written back to them. Two-column "where you are" / "what you run on today", then the named problems. Opens with an invitation to correct it. |
| The modules | One table, `#` / module / **how it primarily works**. Mechanism, never promise. Split across two numbered pages past ~11 rows. |
| Phasing and next steps | What comes first, what we need from them, the next step, the team block |

## Include when earned

| Section | Include when |
|---|---|
| `· Roles, Hierarchy & Access` | The build has distinct roles and the client raised who-sees-what |
| `· How It Works` | There is a mechanism worth a five-step `.flow` chain. Strongly preferred over prose for any pipeline. |
| `· Phase 2 ·` deeper engagement | The client asked how to look inward, or wants process mapping before a build |
| `· Phase 3 ·` anything | A long-run system is genuinely in view, not aspirational filler |
| `· Hours of Work` | Scope is settled enough to itemise. `.sub` rows per phase, `.tot` row per phase total. |
| `· Timeline` | Dates are agreed. Otherwise use a `.gantt` with **relative bars and no week numbers**, labelled indicative. |
| `· The Team On Your Account` | Always, but as a `.grp` inside the last page unless the engagement is large |
| `· Recurring Cost to Client` | There are ongoing third-party costs. Always state it is separate from the build fee and that the client may hold the API keys. State the currency explicitly. |

## Standing team block

Filled in by `scripts/configure.sh` / `scripts/configure.ps1` during setup. Re-run
either any time your team changes, or edit the lines below by hand.

- **{{POC_NAME}}**, {{POC_PHRASE}}
- **{{ARCHITECT_NAME}}**, {{ARCHITECT_ROLE}}
- **{{DEV_NAMES}}**, {{DEV_ROLE}}

Add a day-to-day contact line the same way, only where that person is on the account
and differs from the point of contact.

## Recurring-cost baseline

Reuse these lines, adjusted per client, never as a quote:
application hosting (state RAM and user cap), email delivery, backups and storage,
AI API usage "per usage", any messaging platform account setup, then a
direct-integration route versus a managed-provider route, with a `.tot` row per route.
