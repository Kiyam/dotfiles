---
name: cold-read
description: Have a fresh agent read a document cold, paraphrase it, and list where an outside reader gets lost.
argument-hint: <file or section> [intended reader]
disable-model-invocation: true
---

Cold-read: $ARGUMENTS

1. Settle the target and the **intended reader**. If no reader is given, infer one from the document type (paper: researcher in the field but outside the project; handbook or handover: competent newcomer) and state it in the report. If the target is unclear, ask.
2. Spawn one fresh `general-purpose` agent, never a fork. Send only the prompt below with the path, section and reader filled in. Add no summary, intent, history or suspected problems: anything you explain is a gap it can no longer find.

   > Read `<path>` (<section, or whole document>) as <reader>. Open only this document and the files it includes (`\input`, figures). Leave project notes, memory, code and the web alone. This is read-only: report, change nothing.
   >
   > First, before any criticism, write **What this says**: the question, the argument step by step, and the conclusion, in your own words, in 3 to 8 sentences. Where you cannot tell how two parts connect, say so there.
   >
   > Then list **Where I got lost**, worst first. For each: location (section plus line or short quote), severity (blocker: cannot follow the argument; major: had to guess; minor: slowed down), what is missing, and what you guessed. Look for project-specific terms or symbols never defined, steps assumed but not stated, claims with no support or citation, and conclusions that do not follow from the text. Standard terms this reader knows are fine. If nothing lost you, say so.

3. Compare the paraphrase with what the author meant, using what you know from this conversation. Every mismatch is a finding, even if the agent was confident. If you do not know the intent, ask the author whether the paraphrase is right.
4. Check each finding against the document and drop those it already answers in a place this reader would have seen.
5. Report the paraphrase in full, then mismatches, then the surviving findings with locations. Leave the document unedited until the author picks what to fix.

Idea from https://github.com/google/elephant-goldfish-model (comprehension reviewer, Apache-2.0).
