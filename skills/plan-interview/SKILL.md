---
name: plan-interview
description: Interview the person about a plan, design or task until no decision in it is open, one question at a time, each with a recommended answer. Use before building something with several steps or an unclear goal, and when asked to challenge, stress-test or sharpen a plan.
---

# plan-interview

A plan fails on the decision nobody made. Find those before any code.

1. **Read first.** The request, the files it names, existing decision records (`docs/decisions/`) and `KEEP.md`.
   Never ask what the repository answers: look it up and state what you found.
2. **List the open decisions** in the order they depend on each other: the goal and who it is for, what is out
   of scope, the data and its owner, what may leave the machine, how it is verified, what happens on failure.
3. **Ask one question at a time.** Give the options, the one you recommend and why, and what each costs.
   Wait for the answer before the next question; an answer often removes three later questions.
4. **Push on a vague answer.** "It should be fast" becomes a number; "handle errors" becomes which error and
   what the user sees. Name a contradiction with an earlier answer and ask which one holds.
5. **Stop when** every decision has an answer or the person says a decision waits, and say which ones wait.
   Do not ask about what you can choose and undo cheaply: choose, and note it.
6. **Write the result where the work reads it**: the goal, edits and checks into the task (`tasks/<KEY>/TASK.md`
   or the contract), and each binding choice as a decision record (`templates/decision-record.md`).
   Report the decisions in one list: decided, chosen by you, still open.

Headless run (nobody can answer): ask nothing. Take the recommended option for each decision, list them as
assumptions at the top of the plan, and mark the ones a person should confirm.
