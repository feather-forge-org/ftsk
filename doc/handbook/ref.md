---
title: Reference
---

# FTSK Reference

Important, interface-agnostic options and information is listed here for convenience.


## Interfaces

`FTSK` can be used through a command line interface (CLI; part of `ftsk`), a terminal user interface (TUI, `ftsk-tui`) and graphical user interface (GUI; `ftsk-gui`). All versions share the same style of configuration files and task storage. If the user directories are set to the same (or left as default), you can manage the same tasks with different interfaces (CLI, TUI, GUI). For example, a task created through command line will show up in the TUI and GUI versions, and vice versa.


## Task Lines

`FTSK` tasks are written as a single line of text. This is the `task line`. Keywords (or their short forms) are used to add specific attributes to the task. For example, `due:today` (or `@today`) sets the task's due date to today, `tag:code,ftsk` (or `+work,ftsk`) adds the two tags to the task, and `pr:1` (or `:1`) sets the priority of the task to 1 (high). 

A full `task line` can look like this: `Feed birbs due:today re:1d note:This is important!`. The task's name will be set to "Feed birbs", the due day will be set to today, the tasks repeats every day, and a note is added that read "This is important!". Plain words make up the name; keywords set the other fields. Keywords can be written in any case, anywhere before `note:`.

| Keyword | Short | Meaning     | Possible Values                                                              |
| ------- | ----- | ----------- | ---------------------------------------------------------------------------- |
| `pr:`   | `:`   | priority    | `1` (highest) to `3` (lowest).                                               |
| `sc:`   |       | scope       | `1` (small) to `3` (large).                                                  |
| `due:`  | `@`   | due date    | `today`, `tomorrow`, `yesterday`, a weekday (e.g., `fri`), a date (`YYYY-MM-DD`), a specified period (e.g., `+3d`, `+2w`, `+1y`), or `none`. |
| `tim:`  | `_`   | time of day | Four digit time (`HHMM`); needs a due date.                                  |
| `prog:` | `%`   | progress    | Percentage (`0` to `99`; finishing a task puts it at `100`).                 |
| `tag:`  | `+`   | tags        | One word or several words separated by commas (e.g., `code,work`). The keyword can also be used multiple times (e.g., `tag:code tag:work`). |
| `re:`   |       | repeat      | The period after the event is repeated (e.g., `1d`, `2d`, `1w`, `1m`, `1y`; the next (repeated) task is created when the current one is finished. |
| `note:` |       | note        | `text`. It takes the rest of the line, so write it last.                     |

:::{note}
A word of the name that looks like a short form, such as `+work`, is read as a keyword. Words that are not valid keywords (`@home`, `100%`) stay in the name.
:::

## Queries

| Instruction | Effect |
|---|---|
| `tag:[word]` (`+[word]`) | only tasks with that tag (`word`) |
| `pr:N` (`:N`) | only tasks that priority (N=1-3); `pr:0` = none set |
| `overdue` | only overdue tasks |
| `due:[date]` (`@[date]`) | tasks due on exactly that day (see `dates` section for an overview of valid dates) |
| `due:FROM..TO` | tasks with due date in the specified range `FROM` and `TO` are dates (e.g., `due:today..+3d`) |
| `re:any`, `re:none`, `re:Np` | only repeating tasks, only tasks that do not repeat, or only those with that specified repeat peior (Np) |
| `sort:due` (default) | overdue first, then by date, undated last; ties by priority |
| `sort:pr` | priority 1 first, none last; ties by due date |
| `sort:tag` | by first tag A-Z, untagged last |
| `sort:score` | what deserves attention now (see `score` section for full explanation) |
| any other word | must occur in the name or note |


## Dates

The following are valid entries for dates:

- An iso date in the format YYYY-MM-DD (e.g., `2026-12-31`).
- `today`, `tomorrow`, `yesterday`, and `none`.
- A weekday (`fri`, `friday`, `thu` ...) weekday always means the **next** such day, never today; e.g., on a Friday, `due:fri` is a week away. 
- A specified time period from today written as +Np or -Np, where N is the number and p is the period. E.g., `-3d`, `+2w`, `+1m`, `+1y`. `+1d` is the same as `tomorrow`, `-1d` is the same as `yesterday`. Valid periods are `d`(days), `w`(weeks), `m`(months), and `y`(years). 


**Note**:
The current date ("today") is always read from the clock each time `ftsk` runs. 


## Score

For each task, a `score` is calculated. It is higher for high priority, large scope scope and an approaching due date. Making progress on a large task reduces its score. The score can be used for ranking tasks using `sort:score`.

**Details.** `sort:score` ranks by priority first (20 points per level: 60, 40, 20; 1 = highest, 3 = lowest), then the due date (overdue 100+, today 60, within 3 days 40, within a week 20), with a small bonus for tasks that are already started. **Scope** adds up to 32 points (16 for every step above 1; no scope counts as 1), reduced by the progress made: `16 * (scope - 1) * (100 - progress) / 100`. A large project of low priority can therefore still rank high, while a large task that is 90% done is rated almost like a small one that has not been started.


## Storage

One `tasks.json` and one `archive.json` in the user directory contain all active and finished tasks, respectively. Every keyword field is written for every task, even when empty. The default location for tasks is `~/.ftsk/ftsk_user/` (the base `~/.ftsk/` can be moved with `$FTSK_DIR`).

All themes are in one file, `palettes.json` in the base directory. Each thems is an object with one entry per theme, each a flat object of six-digit hex colours (RRGGBB). The configuration settings are stored in `config.json` in the same base directory.

Before writing into a file `FTSK` will make a copy of it and name it `*.json.bak`. Should a file get corrupted, you can restore the last version of it using the backup.

The following is the default folder and file layout:

```
~/.ftsk/config.json               optional; holds task_directory, colors and palette (the theme)
~/.ftsk/palettes.json             all themes (ftsk-pastels and ftsk-fortran, and your own)
~/.ftsk/ftsk_user/tasks.json      the open tasks
~/.ftsk/ftsk_user/archive.json    the finished tasks
~/.ftsk/ftsk_user/*.json.bak      the previous version of each file, copied before every write
```

A single task entry in `tasks.json` may look like this:

```json
{
  "tasks": [
    {
      "id": 1,
      "name": "Gib Seeb",
      "note": "",
      "date_i": "2026-12-17",
      "date_d": "2026-12-18",
      "date_f": "",
      "time": "",
      "priority": 3,
      "tags": ["bird"],
      "progress": 0,
      "complete": false,
      "repeat": ""
    }
  ]
}
```

Dates are in `"YYYY-MM-DD"` strings, `""` when not set. Every key is always written, even when empty (`tags` is then `[]`). Priority is 1 (highest) to 3 (lowest), 0 = unset; `repeat` is `""`(empty) or uses the specified (e.g., `"2d"`). 


## Gotcha's

There are a few things to watch out for:

- **The keyword `note:` comes last.** It takes the rest of the line, so `+work` or `@fri` written after it become part of the note and aren't recognised as keywords. This allows your more freedom in writing your task description.
- **Do not use short forms in the title.** A word of the name that starts with `+`, `@`, `_`, `:` or `%` and could be read as a keyword is read as one: `Buy +delicious seebs` creates the tag `delicious`, and `Meet @fri` sets a due date. Words that are not valid keywords stay in the name (`+2`, `@home`, `:)`, `%d`, `100%`), so a typo such as `@frday` also ends up in the name. Use the long forms or reword the title if in doubt. 
- **A weekday is always the upcoming one**, so `due:fri` on a Friday means next Friday.
- **Full words work too** for keywords `pr`, `sc`, `prog`, `re` and `tim`, you can also use `priority:`, `scope:`, `progress:`, `repeat:`, `time:`.
- **Quotes are only for the shell.** Put the whole line in quotes if it has `( ) & ; *` and similar characters, once around the line; `ftsk` itself has no quoting.

Keywords can be in any case and anywhere before the note. Any other word, including `Meeting:` or a keyword without a value (`due:`), is simply part of the name.
