---
name: plain-words
description: Write or edit text people will read (a doc, README section, commit message, pull request description, code comment, status report) so it is short, concrete and free of machine-sounding filler. Use before writing any of these and when asked to tighten, de-fluff or review a text.
---

# plain-words

1. **Decide what the text is**, because each kind has one job: steps (how to do one thing, in order), reference
   (facts to look up: a table or list), explanation (why it is this way), or a record (what happened, with dates).
   Do not mix them; link instead.
2. **Lead with what the reader needs**: the result, the decision asked of them, or the command. Background after.
3. **One idea per sentence.** Subject, verb, object. Present tense, active voice. In steps: one action per line,
   the command in a code block, the expected result after it.
4. **Name things exactly**: the file, the command, the value, the date. Replace "soon", "some", "various",
   "as needed" with the fact, or cut the sentence.
5. **Use one word for one thing** through the whole text; define a term once, where it first appears.
6. **Cut what carries nothing**:
   - openers and closers that announce or summarise ("This document describes…", "In conclusion…");
   - praise and intensity ("powerful", "seamless", "robust", "very", "simply", "just");
   - hedges stacked on a claim you checked ("may potentially", "it seems that");
   - three-item lists written for rhythm, and "not only X but Y" built for contrast;
   - a sentence that repeats the heading or the line before it.
7. **A commit message**: what changed and why, in the subject and body; the check that proves it. No story of
   how you got there.
8. **Read it once as the reader**: someone who has not seen this conversation. Every name they meet must be
   explained in the text or linked. Then run `node tools/doc-check.mjs` for size and dead paths.

A rule that makes one sentence worse is wrong for that sentence: fix the sentence another way.
