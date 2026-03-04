---
name: session-handover
description: Create handover notes for session continuation. Use at end of session or when preparing for restart.
---

# Session Handover

Create handover notes for the next session.

## Update Serena Memory

Write a memory file `session_handover_[DATE]` with:

```markdown
# Session Handover - [DATE]

## Completed This Session
- Task 1: [brief description]
- Task 2: [brief description]

## In Progress
- Current task: [what you were working on]
- Status: [where you left off]

## Next Steps
1. [First priority]
2. [Second priority]

## Key Decisions Made
- [Decision and why - things not obvious from code]

## Gotchas for Next Session
- [Important technical detail to remember]
```

**DO NOT include:**
- Files modified (use `git status`)
- Test status (run tests to check)
- Duplicate of what's in code/git

**DO include:**
- Context that git doesn't capture
- Why decisions were made
- Non-obvious technical gotchas

## Update Context File

Update `.claude/context.md` **Current Work** section with project status only.

## ⭐ Clean Up Context File ⭐

**ALWAYS audit `.claude/context.md` during handover to remove git-duplicate content.**

**REMOVE from context.md:**
- File lists (use `git ls-files`)
- Recent changes/modifications (use `git log`, `git diff`)
- Session-by-session change logs
- Bug fix histories
- Implementation checklists for completed work
- Anything obtainable from git or code

**KEEP in context.md:**
- Critical rules (testing, approval requirements)
- High-level project status (ACTIVE/COMPLETE)
- Key architecture decisions NOT obvious from code
- Database/technical notes
- CLI usage examples

**Target:** Context file should be ~50-100 lines, not 200+.

## Handover Checklist

- [ ] Serena memory written
- [ ] Context file current status updated
- [ ] Context file cleaned (no git-duplicate content)
- [ ] Continuation prompt provided

## ⭐ ALWAYS PROVIDE CONTINUATION PROMPT ⭐

```
Continue working on [PROJECT_NAME].

Last session: [1-2 sentence summary]

Next: [what to do]

Read Serena memory `session_handover_[DATE]` for context.
```
