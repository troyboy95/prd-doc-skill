# Section vocabulary, technical document

Same design tokens as the client document. Same `.page`, `.bar`, `.grp`, table, `.flow`,
`.card`, `.note`, `.gantt`. **Different sections, different voice, different rules**
(`house-rules.md`, rules 13 to 18).

Audience is the engineer who has to build it, and the reviewer who has to sign it off.
Scale to the build, same as the client doc: a two-module extension does not need twelve
sections.

## Always

| Section | Contains |
|---|---|
| Cover | `.meta` reads `Internal · Engineering · vN · MONTH YEAR`. Never "Proposal for discussion". |
| `01 · Context and scope` | What is being built and why, in four lines. Then **in scope** / **out of scope** as a `.two` split. Out of scope is the half that prevents arguments. |
| `02 · Architecture` | The services and boundaries. A `.flow` chain for the request path. Name what is new versus extended (rule 14). |
| `03 · Tech stack` | Table: layer, choice, version, why, **alternative rejected**. |
| `04 · Data model` | Entities, their key fields, ownership and relationships. Name real table and column names. |
| `05 · Data flow` | A `.flow` chain per significant path: ingest, transform, store, serve. Say what is synchronous and what is queued. |
| `06 · Roles and permissions` | A `.matrix` table: role down the side, action across the top. State where enforcement happens, screen **and** server. |
| `07 · Storage` | What is stored where, retention, backup, and how large files or blobs are handled. |
| `08 · Configuration` | Table of env keys, purpose, default, and where the value lives. **Key names only, never values.** |
| `09 · Failure modes and fallbacks` | Table: dependency, failure, detection, fallback, user-visible effect. One row per external dependency, rule 16. |
| `10 · Build plan` | Sequenced phases with dependencies. A `.gantt` with relative bars unless dates are fixed. |
| `11 · Open questions` | Question, why it blocks, who owns it. Never ship this section empty if questions exist. |

## Include when earned

| Section | Include when |
|---|---|
| `· Integrations` | Two or more third-party services, each needing auth model, scopes, approval gates and rate limits |
| `· Non-functional targets` | Real numbers exist for load, latency, volume or concurrency. Omit rather than invent. |
| `· Migration and cutover` | Live data or a system being replaced. Include the rollback path. |
| `· Observability` | What is logged, what is alerted on, and who receives the alert |
| `· Security and data handling` | Personal data, payments, credentials, or a client hosting their own instance |
| `· Testing strategy` | The build has non-obvious correctness risk worth stating up front |

## Scoped CSS additions

The canonical `<style>` block is never edited. Append these after `@page` for a technical
document, so every technical doc looks the same:

```css
  /* technical doc additions */
  .mono{font-family:ui-monospace,SFMono-Regular,Menlo,monospace;font-size:11.5px;color:var(--green-2);}
  td .mono{white-space:nowrap;}
  .matrix td{text-align:center;}
  .matrix td:first-child{text-align:left;font-weight:600;color:var(--green-2);}
  .matrix th{font-size:10px;}
  .y{color:var(--green);font-weight:700;}
  .x{color:#b4796a;font-size:12px;}
```

Use `<span class="mono">` for any path, key, table name or version. In a `.matrix`, use
`<span class="y">&#10003;</span>` for allowed and `<span class="x">&#10005;</span>` for not allowed.
A middot is too faint to read at print size; the cross is legible.
