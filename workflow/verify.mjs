export const meta = {
  name: 'prd-verify-draft',
  description: 'Adversarially verify a drafted PRD, client or technical, against its sources and the matching house rules',
  phases: [
    { title: 'Verify', detail: 'four independent lenses over the draft' },
    { title: 'Report', detail: 'merge into one ranked fix list' },
  ],
}

const draft = args?.draftPath
const sources = Array.isArray(args?.sourcePaths) ? args.sourcePaths : []
// Defaults to wherever this skill is installed. Pass houseRulesPath explicitly
// if you installed it somewhere other than ~/.claude/skills/prd.
const rules = args?.houseRulesPath || '~/.claude/skills/prd/reference/house-rules.md'
const client = args?.client || 'the client'
const docType = args?.docType === 'technical' ? 'technical' : 'client'

if (!draft) {
  log('No draftPath passed. Nothing to verify.')
  return { findings: [] }
}

const FINDINGS = {
  type: 'object',
  additionalProperties: false,
  required: ['findings'],
  properties: {
    findings: {
      type: 'array',
      items: {
        type: 'object',
        additionalProperties: false,
        required: ['severity', 'where', 'problem', 'fix'],
        properties: {
          severity: { type: 'string', enum: ['blocker', 'important', 'minor'] },
          where: { type: 'string', description: 'Section and the quoted phrase' },
          problem: { type: 'string' },
          fix: { type: 'string', description: 'Concrete replacement wording or action' },
        },
      },
    },
  },
}

const LENSES = [
  {
    key: 'traceability',
    brief: `Check every factual claim about the client against the source transcript(s).
For each number, name, headcount, volume, percentage, price, date and system name in the
draft, find where the client said it. Report anything that is in the draft but not in the
sources, or that the sources mark as unverified or uncertain. Also report where the draft
states something as agreed that the sources show was only discussed.`,
  },
  {
    key: 'overclaim',
    brief: docType === 'technical'
      ? `Hunt for assumptions presented as settled fact. Flag any external capability
asserted without evidence, any dependency with no stated failure mode or fallback, any
performance or volume number with no basis, and anything where a guess is written as a
decision. Flag any secret VALUE printed in the document; key names are fine, values are
never acceptable. Flag any open question that has been smoothed over instead of recorded.`
      : `Hunt for promises the house cannot keep. Flag any capability asserted without a
stated dependency: third-party data access, vendor approvals, API availability, data that a
platform does not actually release, automation of something that needs hardware, or
analytics over data that does not exist yet. For each, say what caveat is missing.`,
  },
  {
    key: 'house-rules',
    brief: docType === 'technical'
      ? `Read the house rules file. This is a TECHNICAL document, so apply the universal
rules (1 to 7) and the technical rules (13 to 18). The client rules 8 to 12 DO NOT APPLY:
naming real stack, versions, routes, module names, table names, env keys, repo paths, and
saying plainly what is reused versus new, are all CORRECT here and must never be reported
as defects. Flag instead: any em dash or &mdash;; marketing or persuasion language such as
"seamless", "robust", "powerful"; vagueness where a concrete name belongs; a stack choice
with no rejected alternative; an external dependency with no failure mode; a secret value.`
      : `Read the house rules file. This is a CLIENT document, so apply the universal
rules (1 to 7) and the client rules (8 to 12). Flag: any em dash or &mdash; anywhere; any
phrasing implying a module already exists, ships, is reused, is "configuration not
development", or referencing a demo or internal tool; any internal route, screen, table or
repo name; any figure not present in the sources; anything stated as agreed that was only
discussed; any client-side person named from an ASR transcript.`,
  },
  {
    key: 'consistency',
    brief: `Check the document against itself. Page footers must read "Page N of M" with a
correct and consistent M. Cover .tags must match the actual sections. Cross references
("see page 5") must point at the right page. Counts stated in prose must match the number
of table rows. Section numbers in .bar elements must run in order with no gaps. The cover
.meta must suit the document type: a technical doc reads "Internal · Engineering · vN",
never "Proposal for discussion".`,
  },
]

phase('Verify')
const results = (await parallel(LENSES.map((l) => () =>
  agent(
    `You are adversarially reviewing a ${docType === 'technical' ? 'TECHNICAL specification before it goes to engineering' : 'CLIENT-FACING proposal before it is sent'}. Client or project: ${client}.
DOCUMENT TYPE: ${docType}

DRAFT TO REVIEW: ${draft}
SOURCE TRANSCRIPT(S): ${sources.join(', ') || '(none supplied)'}
HOUSE RULES: ${rules}

Read the draft in full. Read the sources and the house rules as needed.

YOUR LENS: ${l.key}
${l.brief}

Report only real defects you can point at, with the offending phrase quoted and a
concrete fix. Do not report style preferences. Do not invent problems to look thorough.
If the draft is clean on your lens, return an empty findings array.`,
    { label: `verify:${l.key}`, phase: 'Verify', schema: FINDINGS }
  )
))).filter(Boolean)

const all = results.flatMap((r) => r.findings || [])
log(`${all.length} finding(s) across ${LENSES.length} lenses`)

if (!all.length) return { findings: [], report: 'Clean on all four lenses.' }

phase('Report')
const report = await agent(
  `Merge these ${docType} document review findings into one ranked fix list for ${client}.

FINDINGS:
${JSON.stringify(all, null, 2)}

Deduplicate anything reported by more than one lens. Rank blockers first, then important,
then minor. For each, give the location, the problem in one sentence, and the exact
replacement wording where you can. Drop anything that is merely a style preference.
DO NOT USE EM DASHES in your output.`,
  { label: 'report', phase: 'Report' }
)

return { findings: all, report }
