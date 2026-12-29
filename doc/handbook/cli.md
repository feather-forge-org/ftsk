---
title: CLI
---

# Command Line Interface

## Commands

The following can be done through the Command Line Interface (CLI).

| Command | Short | Purpose |
| ------- | ----- | ------- |
| `ftsk` | | dashboard |
| `ftsk new LINE` | `-n` | add a task |
| `ftsk list [QUERY]` | `-l` | list tasks |
| `ftsk modify REF FIELD:VAL ...` | `-m` | change fields of a task |
| `ftsk finish REF` | `-f` | finish a task (moves it to the archive) |
| `ftsk delete REF` | `-d` | delete a task |
| `ftsk archive [QUERY]` | `-a` | list the archive (`archive clear` empties it) |
| `ftsk config` | `-c` | task directory, colour palette and theme |

`REF` is an id or a word of the name.

`new` will read one line, the `task line`, to create a new task. 

**Example:**

```bash
ftsk new Feed birbs due:today re:1d note:This is important!
```
You can view all valid options for the task line on the [FTSK cheat sheet](./refcard.md)

## Queries

Queries filter and sort lists: `due:today|overdue|none|DATE|FROM..TO`, `pr:N`, `tag:NAME`, `sort:due|pr|tag|score`, and plain words that must appear in the name or note.

```bash
ftsk list due:today..+1w tag:work sort:score
ftsk list due:2026-12-24
```

## Score

The score ranks tasks for `sort:score`: higher for high priority, started tasks, small scope and an approaching due date.

## Storage

One `tasks.json` and one `archive.json` in the task directory. Every key is written for every task, even when empty; older files with missing keys still load.
