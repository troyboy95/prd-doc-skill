# House rules

Split by document type. **Ask which type you are writing before applying anything below.**
Several client rules invert for a technical document, so applying the wrong set produces
a bad doc either way.

---

## Universal, both document types

1. **No em dashes anywhere.** Not `—`, not `&mdash;`. Use commas, colons, or full stops.
   In a table cell meaning "nothing", write `None`.
   Check: `grep -c -e '—' -e 'mdash' <file>` must return 0.
2. **Every page fits 1056px.** Run `scripts/probe-heights.sh` and get a clean result
   before exporting. Fix order: tighten prose, merge bullets, move a block, add a scoped
   spacing rule, split across two numbered pages. Print clips silently.
3. **Mechanism over adjective.** "Loss is attributed to a stage, a shift and a batch"
   beats "powerful analytics". True in both registers.
4. **Never assert a third-party capability you have not verified.** Applies as much to an
   internal spec as to a proposal. Run the research workflow and cite what it found.
5. **Separate what is decided, what is assumed, and what is verified.** Never let a guess
   read as a decision.
6. **Never name a person from an ASR transcript unless the spelling is confirmed.**
   Transcripts garble names.
7. **Never put a secret value in a document.** Name the key, name where it lives, never
   print the value.

---

## Client document only

8. **Everything is built fresh for this client.** Never write "already built", "as it
   ships", "the demo", "what you saw", "configuration rather than development", "setup
   work", "the platform ships with", or "exists today". Never imply a module is reused
   from another client or an internal tool. **Never name an internal route, screen, table
   or repo.** Describe each module as a thing being built for them.
9. **No figure the client did not give.** Headcounts, volumes, percentages, prices and
   dates come from the transcript or from the user. If a transcript marks a figure
   unverified, omit it or describe it without the number.
10. **Nothing is agreed unless it was agreed.** Where pricing or timing was only
    discussed, write "discussed on the call rather than agreed" and "nothing is fixed
    until the module list is settled".
11. **State the limits in the document.** Every PRD this house produces names what it
    cannot do: unverified data access, approval gates, ongoing maintenance, structural
    losses, work recommended out of Phase 1. Put them in a `.note`. This is the single
    most valuable habit in these documents.
12. **Voice:** second person, present tense, the client's own vocabulary. Short
    sentences. Bold the load-bearing phrase in a bullet, not the whole bullet. Close a
    module list with `**What changes:**` naming before and after, once per page at most.

---

## Technical document only

These deliberately invert rules 8 to 12. An engineer needs the detail a client must not see.

13. **Name everything concretely.** Actual stack and versions, route paths, module and
    table names, env var keys, repo and file paths, job names, queue names. Vagueness
    here is the defect.
14. **Say plainly what is reused and what is new.** The reuse map is the point of the
    document: it is what makes the estimate credible. Name the existing module or service
    being extended.
15. **Record the alternatives you rejected, and why.** A stack choice with no stated
    alternative reads as an accident. One line each is enough.
16. **Every external dependency needs a stated failure mode.** What happens when it is
    down, rate limited, slow, or returns a shape you did not expect. A dependency with no
    fallback written down is an outage waiting to be designed later.
17. **Every open question gets written down, not smoothed over.** A short "Open questions"
    section with an owner against each beats a confident doc that hides the gaps.
18. **Voice:** plain declarative, third person or imperative. No marketing language, no
    persuasion, no "seamless" or "robust". State the design and the constraint.
