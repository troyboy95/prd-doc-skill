# prd-skill

A [Claude Code](https://claude.com/claude-code) skill that drafts a PRD (business
proposal or internal technical spec) as a print-ready HTML + PDF pair, in a consistent
house style, from a discovery call transcript or an existing scope document.

It is written as a standard [Agent Skill](https://docs.claude.com/en/docs/claude-code/skills)
(a `SKILL.md` plus supporting files), so any Claude Code install, or any other
skill-compatible agent runtime, can load and run it. Two steps lean on a background
multi-agent workflow runner for parallel research and adversarial review; the skill
degrades gracefully to inline work if your agent does not have one.

## What it does

Given a transcript or source document, it:

1. Asks whether the output is a **client-facing proposal** or an **internal technical
   spec**, since the sections, rules and voice invert between the two.
2. Reads the source and extracts facts, figures and problems without inventing any.
3. Asks a short, targeted set of clarifying questions, never re-asking what the source
   already answers.
4. Verifies any third-party dependency (an API, a platform, a vendor claim) against
   current official documentation before writing it down.
5. Drafts the document in a fixed HTML/CSS house style, built for clean print-to-PDF.
6. Checks every page fits the print height budget and catches house-rule violations
   (em dashes, unverified claims, overclaiming, internal inconsistency) with four
   independent review passes.
7. Exports a matching PDF and files both under `~/Documents/PRDs/<Client>/`.

See [`SKILL.md`](./SKILL.md) for the full step-by-step the agent follows, and
[`reference/house-rules.md`](./reference/house-rules.md) for the writing rules
themselves, split by document type.

## Install

**macOS / Linux / WSL / Git Bash:**

```
curl -fsSL https://raw.githubusercontent.com/troyboy95/prd-skill/main/install.sh | bash
```

**Windows, plain PowerShell** (no WSL or Git Bash needed to install; `git` is only
needed for this one-liner, to fetch the repo):

```
irm https://raw.githubusercontent.com/troyboy95/prd-skill/main/install.ps1 | iex
```

Or clone and install locally, same on every platform:

```
git clone https://github.com/troyboy95/prd-skill.git
cd prd-skill
./install.sh        # macOS / Linux / WSL / Git Bash
.\install.ps1        # Windows PowerShell
```

Either way this places the skill at `~/.claude/skills/prd/` (`%USERPROFILE%\.claude\skills\prd`
on Windows), where Claude Code's skill loader picks it up, and then runs an interactive
setup wizard asking for your studio/company name and team roster, filling them into the
house style and section templates so you don't have to hand-edit placeholders. Press
enter to skip any question and fill it in later. Pass `--no-setup` (`-NoSetup` on
Windows) to skip the wizard entirely, or re-run it any time with `scripts/configure.sh`
/ `scripts/configure.ps1`. Restart Claude Code (or start a new session) once it's done.

## Use

Type `/prd`, or just ask for a PRD, proposal, scope document or technical spec. The
agent will ask which register you want (client or technical) and what the source
material is, then follow the steps in `SKILL.md`.

## Requirements

- **Claude Code**, or another agent runtime that can load an Agent Skill (`SKILL.md` +
  reference files) and run shell scripts.
- **Bash**, and **Python 3** (used only to count PDF pages after export). On Windows,
  Claude Code's own shell tool runs through WSL or Git Bash, either of which provides
  both; make sure one is installed for normal use of the skill itself, separately from
  how you installed it.
- **A Chrome, Chromium or Edge binary**, for headless print-to-PDF and for probing page
  heights before export. `scripts/find-chrome.sh` auto-detects common install paths on
  macOS, Linux, WSL and Windows (both the `/mnt/c/...` and Git Bash `/c/...` forms, plus
  `%LOCALAPPDATA%`); set `PRD_CHROME_BIN` to point at a specific binary if yours isn't
  found automatically. Edge ships by default on Windows, so most Windows machines need
  nothing extra installed here.
- Optional: a background multi-agent workflow runner (Claude Code's `Workflow` tool)
  for the parallel research and four-lens adversarial review steps. Without one, the
  agent does the same research and review inline, using the prompts embedded in
  `workflow/research.mjs` and `workflow/verify.mjs` as its brief.
- Optional, macOS only: `scripts/fetch-source.sh` and `scripts/install.sh` (the one in
  `scripts/`, which files a finished PRD) fall back to `osascript`/Finder if a plain file
  copy is denied by macOS's TCC privacy controls on `~/Documents` or `~/Downloads`. On
  Linux and Windows this fallback is never reached; a plain copy just works.

## Customizing

This ships with one example house style. The install wizard (`scripts/configure.sh` /
`scripts/configure.ps1`) already asks for the two things most installs need to change
and fills them in for you:

- **Studio/company name**, written into every `YOUR STUDIO` placeholder in
  `reference/house-style.html` (the cover, footers and title).
- **Team roster** (point of contact, architect, developers), written into the standing
  team block in `reference/sections-client.md`.

Re-run either wizard any time your team or name changes; it's a plain find-and-replace,
safe to run repeatedly. Beyond that:

- Adjust the color tokens at the top of `house-style.html`'s `<style>` block to taste.
  Never edit the structural CSS below that beyond what's needed, the skill depends on
  the class names staying stable.
- Edit `reference/house-rules.md` if your own writing standards differ. Rules 1 to 7
  are deliberately generic; rules 8 to 18 encode specific client-safety and
  technical-rigor habits worth keeping even if you rename them.

## Repository layout

```
SKILL.md                      the skill itself: the step-by-step the agent follows
reference/
  house-rules.md              writing rules, split by document type
  sections-client.md          section vocabulary for a client-facing proposal
  sections-technical.md       section vocabulary for an internal technical spec
  house-style.html            canonical HTML/CSS template and element patterns
workflow/
  research.mjs                background workflow: verify third-party dependencies
  verify.mjs                  background workflow: four-lens adversarial draft review
scripts/
  fetch-source.sh             copy a source file out of a TCC-restricted folder
  find-chrome.sh               locate a Chrome/Chromium/Edge binary across platforms
  probe-heights.sh            check every page fits the print height budget
  export-pdf.sh               render the finished HTML to PDF
  install.sh                  file the finished HTML/PDF pair into ~/Documents/PRDs/
  configure.sh                 setup wizard: studio name + team roster (bash)
  configure.ps1                setup wizard: studio name + team roster (PowerShell)
install.sh                    top-level: install this skill to ~/.claude/skills/prd (bash)
install.ps1                   top-level: same, for native Windows PowerShell
```

## Credits

Primary owner and maintainer: [github.com/troyboy95](https://github.com/troyboy95).

## License

[MIT](./LICENSE)
