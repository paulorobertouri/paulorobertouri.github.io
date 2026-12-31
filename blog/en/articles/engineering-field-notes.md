Documentation explains how a system works. A field note explains **how the team learned something**, including the failed assumptions, commands, evidence, and decision that changed the result.

That difference matters because production engineering is rarely a clean sequence of steps. It is an investigation.

## What belongs in a field note

A useful field note preserves five things:

1. The observable problem.
2. The environment and constraints.
3. The hypothesis that was tested.
4. The smallest command, query, or experiment that produced evidence.
5. The decision and its remaining limitations.

The goal is not to write more. The goal is to retain enough evidence that another engineer can challenge the conclusion.

## Reproducible by default

Commands should include versions, cleanup behavior, and the boundary of the result. A command such as this is more useful than a screenshot:

```bash
docker compose up --build --abort-on-container-exit
```

But it is still incomplete. A complete field note records the required Docker version, the expected exit code, generated artifacts, and the data used by the test.

## Markdown is the durable source

Markdown gives the publication a stable source of truth. The website can generate HTML, JSON-LD, RSS, search indexes, language feeds, and machine-readable summaries without moving the writing into a database or proprietary editor.

The content remains reviewable in Git, translatable in controlled chunks, and portable if the publishing framework changes.

## A publication, not a feed

SQL From Hell in 2026 is not limited to one database or one cloud. Its unit of work is the engineering problem:

- data that does not match the model;
- a query that fails only under production concurrency;
- a container that works locally but fails in CI;
- an AI system whose output cannot be evaluated;
- an architectural decision that is easy to implement and expensive to reverse.

The archive remains available for historical context. New articles prioritize current versions, reproducible checks, explicit cost boundaries, and evidence that survives the first review.