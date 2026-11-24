---
name: close-out
description: End-of-session routine for one person working across sessions and machines. Brings the session-state
  files up to date (where-things-stand note, task list, and a worklog where one is kept), commits and pushes per each repo's rules, and ends
  with a verified sync report. Use when asked to close out, wrap up or end the day, and always before switching
  machines.
---

# Close out a session

The transcript doesn't travel to the other machine and doesn't survive long; the files do. A close-out leaves them
so that the next session, started cold on either machine, picks up without asking what happened, and so that
nothing is stranded on one disk.

## Step 1: follow the project's routine

Read the project's CLAUDE.md for a close-out or session routine. It names:

- the state files;
- the repos in scope;
- who commits and who pushes each.

Follow it. This skill supplies the method underneath.

If the project has no routine, update whatever it already keeps: a status or resume note, a task list, a changelog
or worklog. Don't start a new state system during a close-out. Suggest one instead.

## Step 2: bring the state files up to date

Write each one for a reader who has no transcript.

- **Where things stand** (the resume note): the state now, not a history. Cover:
  - what's done;
  - what's in flight, and exactly where it stopped;
  - what's next, in order;
  - the open decisions.

  Date it and name the machine. Delete what's no longer true; the history lives in git, the task list's done
  entries, or a worklog where one is kept.
- **The task list:**
  - mark done what's done;
  - note where the in-flight task stopped;
  - file this session's tangents: a defect seen in passing, a limit accepted for now, a decision deferred, each with
    what would unblock it;
  - prune entries that went stale.
- **The worklog, if the project keeps one:** a dated entry covering what was done and why, what was decided and by whom (paraphrased and
  attributed), and what was verified and how. It isn't a list of commits; git has those.
- **Findings in their homes:** a decision goes in its decision record, and a lesson goes in memory or the rules.
  A worklog can point at them, but shouldn't be the only place they exist.

## Step 3: sweep before committing

- **Every repo the session touched:** each uncommitted change, untracked file and stash gets committed, moved
  somewhere durable, or left on purpose. Name anything left on purpose in the report.
- **Scratch and temp folders:** anything the user will want later moves somewhere that lasts.
- **Processes this session started** (servers, watchers, background jobs): stop them, or list them in the report.
- **Drafts:** complete, with no placeholders left to fill in.

## Step 4: commit and push, per repo

Each repo's own rules decide:

- who commits (you, or the user, in which case stage and hand over the message);
- the message style and trailers;
- when to push.

Either way:

- Split unrelated concerns into separate commits, and put the *why* in the body.
- Never bypass a hook. If one refuses, fix the content.
- Before switching machines, push everything the other machine will need.

## Step 5: the sync report, verified rather than asserted

Run `repo-state.sh` from this skill's directory, over every repo in scope:

```bash
<skill-dir>/repo-state.sh <repo>...
```

It fetches each repo, then prints one line: in sync, ahead, behind, diverged, or no upstream, followed by any
uncommitted, untracked or stashed work and any local branch that isn't pushed. It exits 0 only when every repo is
in sync and clean.

End the close-out with its output and a one-line verdict:

- "All N in sync."
- Or a list of what isn't, and why: "career: 1 commit staged for the user", "a stash kept on purpose: …".

A failed fetch means the remote state is unknown. Say that; don't count it as in sync.

## The handoff test

Before finishing, reread the resume note as the next session will: on the other machine, with only the files.
Could it start work without asking what happened? If not, fix the note.

## Red flags

- "Everything's pushed," with no report run after the last push.
- A resume note that narrates the session instead of stating where things stand.
- A tangent mentioned in chat but never filed.
- A stash, untracked file or side branch that the report shows but the verdict doesn't mention.
