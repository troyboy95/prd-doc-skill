export const meta = {
  name: 'prd-feasibility-research',
  description: 'Verify each proposed PRD integration against current vendor documentation',
  phases: [
    { title: 'Research', detail: 'one agent per integration, checked against live vendor docs' },
    { title: 'Synthesis', detail: 'merge verdicts into a proposal-ready feasibility table' },
  ],
}

const client = args?.client || 'the client'
const items = Array.isArray(args?.integrations) ? args.integrations : []

if (!items.length) {
  log('No integrations passed. Nothing to research.')
  return { verdicts: [], summary: '' }
}

const VERDICT = {
  type: 'object',
  additionalProperties: false,
  required: ['name', 'verdict', 'gives', 'constraints', 'sources'],
  properties: {
    name: { type: 'string' },
    verdict: {
      type: 'string',
      enum: ['feasible', 'feasible-with-constraints', 'not-feasible', 'unverified'],
    },
    gives: { type: 'string', description: 'What it actually returns or allows, in plain words' },
    withholds: { type: 'string', description: 'What it does NOT return. Often the decisive fact.' },
    identifier: { type: 'string', description: 'Identifier or key field it yields, if relevant to joining records' },
    approvals: { type: 'array', items: { type: 'string' }, description: 'Permissions, app reviews, account types, verifications' },
    constraints: { type: 'array', items: { type: 'string' } },
    cost: { type: 'string', description: 'Published cost, or "not published" ' },
    sources: { type: 'array', items: { type: 'string' }, description: 'URLs actually fetched' },
  },
}

log(`Researching ${items.length} integration(s) for ${client}`)

phase('Research')
const verdicts = (await parallel(items.map((it, i) => () => {
  const target = typeof it === 'string' ? it : JSON.stringify(it)
  return agent(
    `You are verifying technical feasibility for a client proposal. Client: ${client}.

TARGET TO VERIFY:
${target}

Establish, against CURRENT official documentation, using WebSearch and WebFetch:
1. Does an official, documented route exist? Name it exactly.
2. What does it actually return or allow, and critically WHAT DOES IT NOT RETURN?
3. Required permissions, app review, business verification, account type, token type.
4. Hard constraints: rate limits, messaging windows, account conflicts, regional coverage gaps.
5. Published cost. If not published, say "not published" rather than estimating.

RULES, these matter more than completeness:
- Prefer the vendor's own developer documentation. Treat resellers, scraper
  marketplaces and SEO blogs as unverified, and say so.
- If you cannot confirm a capability from primary docs, the verdict is "unverified".
  Never infer capability from marketing copy or a third-party integration listing.
- If the route is scraping, or needs a paid partnership that is not publicly
  documented, that is "not-feasible" or "feasible-with-constraints", never "feasible".
- Return only URLs you actually fetched.`,
    { label: `research:${(typeof it === 'string' ? it : 'item ' + i).slice(0, 30)}`, phase: 'Research', schema: VERDICT }
  )
}))).filter(Boolean)

log(`${verdicts.length} verdict(s) returned`)

phase('Synthesis')
const summary = await agent(
  `Turn these feasibility verdicts into material for a client proposal for ${client}.

VERDICTS:
${JSON.stringify(verdicts, null, 2)}

Produce, in plain prose and compact tables:
1. A source table: name, what it gives the client, verdict in plain words.
2. The hard constraints that MUST appear in the proposal for it to be honest.
3. Anything where the client would otherwise be promised something unverified.
   Call these out explicitly and recommend they be scoped separately or excluded.
4. Where two sources cannot be joined because they share no identifier, say so.

Write for a business reader, not an engineer. No jargon. No hedging beyond what the
evidence requires. DO NOT USE EM DASHES anywhere in your output.`,
  { label: 'synthesis', phase: 'Synthesis' }
)

return { verdicts, summary }
