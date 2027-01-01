---
name: smallest-change
description: Solve a coding task with the least code that fully meets it, and report it so a busy person understands in one read. Use when writing, fixing, refactoring or reviewing code, when choosing whether to add a dependency or abstraction, and when a change is growing beyond what was asked.
---

# smallest-change

1. **State the requirement in one sentence** and the check that proves it. If you cannot, ask or read more.
2. **Look for what already does it**: a function in the repo, a flag of a tool you have, the standard library.
   New code is the last choice; a new dependency comes after that and needs the person's yes.
3. **Change only what the requirement needs.** No option nobody asked for, no layer "for later", no rename or
   reformat of lines you did not have to touch. Note a nearby problem in the report instead of fixing it.
4. **Match the code around it**: its names, its error handling, its tests. A better style is a separate change.
5. **Fix the cause once.** When the same bug can occur in other places, fix the shared place; when there is
   none, say where else it is.
6. **A shortcut is allowed when it is marked.** Write `shortcut: <what was skipped>, remove when <condition>`
   as a comment at the line. `grep -rn "shortcut:"` is the debt list; name new entries in the report.
7. **Delete what the change makes dead**: the old branch, the unused helper, the comment that is no longer true.
8. **Verify, then report**: the check you ran and its result, then what changed (files), what you left alone and
   why, and any shortcut. Lead with whether it works. No account of how you got there.

When a fix works but is a hack, redo it cleanly with what you now know before you hand it over.
