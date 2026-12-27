---
name: prd
description: Build a PRD in a consistent house style, either a client-facing business proposal or an internal technical spec (architecture, stack, data flow, permissions, storage, config, fallbacks). Reads the source, asks about the gaps, researches third-party dependencies, drafts the HTML, verifies it, exports a PDF and files it under ~/Documents/PRDs/. Use when the user asks for a PRD, proposal, scope document or technical spec, or types /prd.
---

# PRD

Produces a matched `.html` + `.pdf` pair in your house style, in one of two registers.

**Read `reference/house-rules.md` before writing a line.** It is split by document type,
and several client rules invert for a technical document. Applying the wrong set produces
a bad doc either way.

## Step 1. Document type, then inputs

**Ask the document type first.** It changes what you extract, which sections exist, which
rules apply, and where the file lands. Never infer it.

| | **Client** | **Technical** |
|---|---|---|
| Reader | The client's founder or owner | The engineer building it, and the reviewer |
| Answers | What you get and what it costs | How it is built and what breaks |
| Sections | `reference/sections-client.md` | `reference/sections-technical.md` |
| Rules | Universal + client (1 to 12) | Universal + technical (1 to 7, 13 to 18) |
| Lands in | `~/Documents/PRDs/<Client>/` | Same folder, `_Technical` suffix. Internal products go to `~/Documents/PRDs/_Internal/<Project>/`. |

Then gather inputs. These differ by type:

- **Client:** the client name as it appears on the cover, and one or more discovery
  transcripts, usually in `~/Documents/project docs/<Client>/` or `~/Downloads/`.
- **Technical:** often an already-approved client PRD to be turned into a build spec, or
  an existing codebase, or role/permission guides. Ask what the source of truth is. A
  transcript alone is rarely enough to write a technical doc.

On macOS, `~/Documents` and `~/Downloads` can refuse direct shell and Read access under
TCC. Pull every source through `scripts/fetch-source.sh <src> <workdir>` first, then read
the copy. Work in the session scratchpad. This step is a no-op outside macOS, since the
script tries a plain copy first.

## Step 2. Read everything, extract, do not yet write

**Client.** Pull out: what the business is, headcount, volumes, their own numbers; what
they run on today and what they are leaving, and why; the problems in their words and
which they called most important; anything the source flags as unverified or garbled;
what was agreed versus merely discussed, especially on price and dates. Then derive a
candidate module list, each answering something they said, named by mechanism.

**Technical.** Pull out: every capability the approved scope commits to; the existing
system it extends, by real module, route and table name; every external dependency; where
data is created, stored and read; who may do what; anything the scope asserts that is not
yet verified. Then derive the architecture, the reuse map (new versus extended), and the
open questions.

## Step 3. Ask the gaps

Use `AskUserQuestion` if it is available, or simply ask in plain text otherwise. One pass,
up to four questions. Never ask what the source answers.

**Client, always ask:**

1. **Commercials.** Did the call cover pricing, payment terms or timeline? If no, the
   document carries no cost pages at all. If yes, collect figures and label them
   "discussed on the call rather than agreed".
2. **Module list.** Present the derived modules, ask what to add, cut or reorder, and
   flag any you believe should be held back, with the reason.

**Technical, always ask:**

1. **Hosting and environment.** Client server, a cloud provider, or local hardware. It
   drives storage, config and failure sections.
2. **Reuse boundary.** Which existing modules or services this extends versus what is
   genuinely new, if the source does not already make that explicit.

Then pick from, as relevant: which earned sections this build deserves; whether an
unverified capability should be scoped out of Phase 1; scope boundaries the reader might
assume; who is on the account; and for technical docs, any constraint already fixed by a
decision made outside the document.

## Step 4. Research any third-party dependency

If anything depends on an external platform, data source or API, verify it before writing
it down. Do not answer from memory; vendor terms and APIs change. This applies to both
document types: a technical spec that assumes a capability the vendor does not offer is
worse than a proposal that does.

If your environment has a background multi-agent workflow runner (Claude Code's
`Workflow` tool is one), use it:

```
Workflow({ scriptPath: "~/.claude/skills/prd/workflow/research.mjs",
           args: { client: "<Client>", integrations: ["<thing to verify>", "..."] } })
```

Runs in the background, returns per-source verdicts plus the constraints that must appear.
Wait for it. In a client doc, fold every "unverified" and "feasible-with-constraints"
result into a `.note` and recommend genuinely unproven work out of Phase 1. In a technical
doc, they become rows in `09 · Failure modes` and entries in `11 · Open questions`.

Without a background workflow runner, do the same research inline, one dependency at a
time, with web search and by reading the vendor's own documentation. The prompt inside
`workflow/research.mjs` doubles as the research brief either way.

Skip only when nothing touches a third party.

## Step 5. Draft

Copy `reference/house-style.html` to the scratchpad and replace the `<title>` and every
`YOUR STUDIO` placeholder with your own name. The `<style>` block is canonical: **never
edit it.** Per-page spacing fixes and the technical-doc additions go in scoped rules
appended after `@page`, keyed to a section `id`, as in `#cost td{padding:3px 10px;}`.

Structure from the sections file for your document type. For a client doc, scale the
length to the engagement. For a technical doc, use the technical section list and its
scoped CSS block.

Give every page a `.foot` with `Page N of M`, and keep M correct as pages are added.

## Step 6. Fit every page, then verify

```
scripts/probe-heights.sh <draft.html>
```

Every page must return under 1056px. Fix order: tighten prose, merge bullets, move a
block, add a scoped spacing rule, split across two numbered pages. Re-probe after each
change. **Never export with an `OVER` page.**

Then verify adversarially. **Pass `docType`**, or the house-rules lens will flag correct
technical writing as defects:

```
Workflow({ scriptPath: "~/.claude/skills/prd/workflow/verify.mjs",
           args: { client: "<Client>", docType: "client" | "technical",
                   draftPath: "<draft.html>", sourcePaths: ["<source>", "..."],
                   houseRulesPath: "~/.claude/skills/prd/reference/house-rules.md" } })
```

Four lenses run in parallel: claim traceability, overclaiming, house rules for that
document type, and internal consistency. Fix every blocker and important finding, then
re-probe, since edits change page heights.

Without a background workflow runner, run the four lenses yourself in sequence, reading
each lens's brief from `workflow/verify.mjs` as the prompt, then merge the findings.

## Step 7. Export and file

```
scripts/export-pdf.sh <draft.html> <draft.pdf>
scripts/install.sh <ClientFolder> <draft.html> <draft.pdf>
```

Confirm the reported PDF page count matches the number of `.page` sections.
`<ClientFolder>` matches the existing convention in `~/Documents/PRDs/`, e.g. `Acme_Co`.

`export-pdf.sh` and `probe-heights.sh` need a Chrome or Chromium binary. They auto-detect
common install paths on macOS, Linux and WSL; set `PRD_CHROME_BIN` to override.

Names: `<Client>_x_<YourStudio>.html` for client, `<Client>_x_<YourStudio>_Technical.html`
for technical. Both types for one client live in the same client folder.

## Step 8. Report back

Briefly: where the files are, the page count, that heights and em dashes are clean; the
module or architecture list as built; **every judgement call you made and why**, so it can
be overruled; what the research found, especially anything scoped out and the reason; and
what is still missing, with what to ask next.

## Updating an existing PRD

Fetch the current `.html` from `~/Documents/PRDs/` with `scripts/fetch-source.sh`, edit
that file rather than rebuilding, then re-run steps 6 and 7. Keep the filename and folder
identical so it replaces in place. Re-probe heights after every edit: one longer sentence
is enough to push a page over.

## Deriving a technical doc from a client one

Common and worth doing well. Read the approved client PRD as the scope contract, then for
each module ask what it means in architecture, data, permissions, storage, config and
failure. **The technical doc may name internals the client doc deliberately hid**, and it
should: that is rules 13 and 14. Where the client doc softened something to protect the
relationship, the technical doc states it plainly, including work that is genuinely
uncertain. Keep both in the same client folder so the pair stays together.
