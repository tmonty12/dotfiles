---
name: workstream
description: Track ongoing workstreams in ~/memory/workstreams (goal, timeline, open items, log). Use to create a workstream, log progress on one, check its items against GitHub and Linear, or prepare the start or end of Thomas's week. Also use after finishing work that belongs to an existing workstream.
user-invocable: true
---

# Workstream

A workstream is ongoing work with a goal, such as GAIE/EPP. Each has a directory:

```
~/memory/workstreams/
  INDEX.md            one row per workstream
  templates/          WORKSTREAM.md, LOG.md, WEEK.md
  <slug>/
    INDEX.md          goal, timeline, open items, decisions
    LOG.md            dated entries, append only
    notes/            worklogs, research and evidence
```

Item states are defined in `~/memory/workstreams/INDEX.md`.

## Rules

- **Thomas decides** the goal, role, status, timeline, weekly outcomes, and which `proposed` items to accept. Suggest changes to these in your reply. Don't edit them unless Thomas asks.
- **Edit only what you worked on.** Other agents share these files. Read a file again right before you edit it, and change only your rows.
- **Add new items as `proposed`.** Finding something doesn't make it a commitment.
- **Mark an item `done` only with evidence** in the log, such as a merged PR or a passing run. A PR closed by the stale bot isn't done.
- **Every `waiting` item names a person** and a follow-up date. Use `TBD` if Thomas hasn't set one.
- **The weekly plan is Thomas's Google Doc.** Don't edit it unless Thomas asks, and never tick an outcome.
- **Updating these pages doesn't authorize outside changes.** Posting, closing or messaging still needs Thomas's approval.

## Commands

If no command is given, use `update` after finishing work, or summarize the workstream if Thomas asked about it.

### new <slug>

1. Copy `templates/WORKSTREAM.md` and `templates/LOG.md` into `<slug>/`.
2. Fill in what is known. Write `TBD` for unknown dates, and mark a goal or role you inferred as a draft.
3. List related notes in `~/memory/<project>/` and ask Thomas before moving them. When moving, use `git mv`, fix links in both directions, and move their index lines to `<slug>/notes/INDEX.md`.
4. Add a row to `workstreams/INDEX.md`.

### update

Run this at a milestone: a PR opened or merged, a decision, a result, or a blocker.

1. Append an entry to `LOG.md` in the format from `templates/LOG.md`.
2. Update your items, and rewrite "Where it stands" if it's no longer true.
3. Set `last-updated` in the page's frontmatter.
4. Put anything that needs Thomas in your reply as well as in the log.

### refresh <slug>

1. Check every open item that links to GitHub or Linear against its live state.
2. Correct the state and next step. Keep an item open if its PR was closed for inactivity.
3. Reply with what changed, what needs Thomas, and what you couldn't check.

### start-week

1. Read each active and paused workstream page and its log entries from the past week.
2. Rebuild the table in `workstreams/INDEX.md` from the frontmatter.
3. Reply with `templates/WEEK.md` filled in, for Thomas to paste into the Google Doc:
   - Candidate outcomes from `next` and `doing` items. Suggest at most 5, and say which you'd cut first.
   - Follow-ups due this week, and `waiting` items with no date.
   - `decide` items, and `proposed` items to accept or drop.
   - Every paused workstream, with its owner, next milestone and what changed on its open items since last week. Check their live state, and list it even if nothing changed.

### end-week

1. Read the week's plan from the Google Doc. Ask for the link if you don't have it.
2. Match each outcome to log entries, and check the linked PRs and tickets.
3. Reply with the "End of week" section filled in: done with evidence, carried over, and dropped. List work in the logs that wasn't in the plan.
4. After Thomas confirms, update the item states, add Thomas's notes to the log, and rebuild the table.

## Commit

Commit only the files you changed, so you don't pick up another agent's edits:

```bash
cd ~/memory && git add <files> && git commit -m "<slug>: <short description>" -- <files>
```

Do not push.
