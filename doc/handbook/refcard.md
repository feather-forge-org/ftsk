---
title: Refcard
---

# FTSK Cheat Sheet

## Task Lines

`FTSK` tasks are written as a single line of text. This is the `task line`. Keywords (or their short forms) are used to add specific attributes to the task. For example, `due:today` (or `@today`) sets the task's due date to today, `tag:code,ftsk` (or `+work,ftsk`) adds the two tags to the task, and `pr:1` (or `:1`) sets the priority of the task to 1 (high). 

A full `task line` can look like this: `Feed birbs due:today re:1d note:This is important!`. The task's name will be set to "Feed birbs", the due day will be set to today, the tasks repeats every day, and a note is added that read "This is important!". Plain words make up the name; keywords set the other fields. Keywords can be written in any case, anywhere before `note:`.

| Keyword | Short | Meaning     | Possible Values                                                              |
| ------- | ----- | ----------- | ---------------------------------------------------------------------------- |
| `pr:`   | `:`   | priority    | `1` (highest) to `3` (lowest).                                               |
| `sc:`   |       | scope       | `1` (small) to `3` (large).                                                  |
| `due:`  | `@`   | due date    | `today`, `tomorrow`, a weekday (e.g., `fri`), a date (`YYYY-MM-DD`), a specified period (e.g., `+3d`, `+2w`, `+1y`), or `none`. |
| `tim:`  | `_`   | time of day | Four digit time (`HHMM`); needs a due date.                                  |
| `prog:` | `%`   | progress    | Percentage (`0` to `99`; finishing a task puts it at `100`).                 |
| `tag:`  | `+`   | tags        | One word or several words separated by commas (e.g., `code,work`). The keyword can also be used multiple times (e.g., `tag:code tag:work`). |
| `re:`   |       | repeat      | The period after the event is repeated (e.g., `1d`, `2d`, `1w`, `1m`, `1y`; the next (repeated) task is created when the current one is finished. |
| `note:` |       | note        | `text`. It takes the rest of the line, so write it last.                     |

:::{note}
A word of the name that looks like a short form, such as `+work`, is read as a keyword. Words that are not valid keywords (`@home`, `100%`) stay in the name.
:::

