---
name: grill-me
description: Put the open decisions to the user as short multiple-choice questions, recommendation first, then send the answers to the right sessions.
---

# grill-me

1. List the decisions that wait on the user: second-round improvement lists, held items, questions a session asked the Manager that only the user can answer.
2. Pick the four that block the most work. Ask them in one batch: each question stands on its own (the user may see only the question), 2 to 4 options, the recommended option first and marked, the cost of each option in one line.
3. When a question is about a picture, a page or a document, show it with the question, never a bare file name:
   - send each picture first with SendUserFile (shrunk to about 1400 px, the options' labels drawn or named on it), then ask;
   - put a link in the question text: the GitHub link to the file on its branch (`https://github.com/warning18/NarrativeApp/blob/<branch>/<path>`) or the artifact's link;
   - use the option `preview` to show what each option looks like when a short text or sketch says it better than a file;
   - if the picture does not exist yet, ask the owning session for it first and wait; do not ask the user to choose blind.
4. Use multi-select when the options are not exclusive (a list of items to build).
5. Never decide for the user what they were asked; if they skip a question, keep it open and say so.
6. Turn each answer into a brief for the owning session (what, version from the queue, what to show first). Anything that changes how a screen looks goes to the owner as "picture first".
7. End with a plain list of what was sent to whom and what is still open.

Rules for every Manager skill:
- Only the Manager session (see CLAUDE.md) merges PRs, renumbers versions or messages other sessions. Any other session that loads this skill only reports what it finds and never merges.
- Say plainly what was done and what was not. Never report a check that was not run.
- Merge only green PRs, one at a time, in ascending version order; never merge a PR that touches another session's area without it being listed in the PR.
- Never put a model name in a commit, a PR or a file in the repo.
- Write to the user in plain language, no nested numbered lists.
