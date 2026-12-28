---
name: dep-fix
description: Fix vulnerable dependencies a scanner reported with the smallest compatible change, verify it and stop at a pull request. Use when asked to fix CVEs, bump vulnerable packages or make a dependency scan pass.
---

# dep-fix

1. **Start from the report.** Use the failing scan's own output, or run the scanner locally with the CI job's
   settings (severities, ignore file). A finding that is also on the base branch: ask whether it belongs here.
2. **Per finding, decide: fix, investigate or defer.** Find what pulls the package in (`npm ls <pkg>`,
   `pip show`, `mvn dependency:tree`, `go mod why`). Write the decision down before you change anything.
3. **Smallest change, lowest fixed version.** In this order: an update inside the declared range; a bump of the
   parent that pulls it; an override or pin scoped to that package, with its reason and the condition that removes
   it. A library bundled inside another artifact is fixed by upgrading that artifact.
4. **Verify.** Install from the registry CI uses, build, run the tests, scan again. Say what could not run locally;
   only the pipeline's scan confirms the result.
5. **Ask first** before a major version, a replacement package, a runtime or framework change, a scan exception
   (reason and an expiry date), and the first push. Never lower severities, skip paths or disable the scan.
6. **The pull request lists** the scanner and its settings; per advisory the package, severity, old and new version
   and the decision; what was verified; what is left. Then stop.

Never edit on top of uncommitted work: use a `git worktree` or ask. Never stash or discard someone's changes.
