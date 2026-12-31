---
title: "LIN: Task Lines"
---

# LIN: Task Lines

This is the API documentation for all procedures that handle the one-line input format (`Write report pr:2 due:fri tag:work`).

## Task Line to Task

### `ftsk_apply_line`

#### Description
Reads a task line (e.g., `Write report pr:3 due:fri tag:work`) into a task. Plain words make up the name; keywords set the rest:

| Keyword | Short | Meaning |
|---|---|---|
| `pr:1` | `:1` | priority 1 to 3, **1 = highest** (`pr:0` = none). |
| `sc:3` | | scope: expected effort, 1 (small) to 3 (large); none counts as small (`sc:0` = none). |
| `due:fri` | `@fri` | due date, stored as `YYYY-MM-DD` |
| `tim:1400` | `_1400` | time of day on the due date, exactly four digits `HHMM` (0000-2359); needs a due date (`due:none` clears it). Tasks without a time sort before timed ones on the same day; overdue stays date-based |
| `prog:40` | `%40` | progress in percent, 0 to 99 (`finish` completes a task). |
| `tag:work` | `+work` | a tag; repeat the keyword or write `tag:work,home` (up to 16). |
| `re:2d` | | repeat: every `1d`, `2d`, `1w`, `2w`, `1m`, `3m`, `1y` ... (`d`ays, `w`eeks, `m`onths, `y`ears) or `none` |
| `note:TEXT` | | a note. It takes the **rest of the line**, so it goes last |

The full words `priority`, `scope`, `progress`, `time` and `repeat` work as well as `pr`, `sc`, `prog`, `tim` and `re`. A word that is no keyword stays in the name. Name, `pr`, `sc`, `due`, `tim`, `prog`, `tag`, `re` and `note` are replaced by what the line says (a missing keyword clears that field); the id and the created and finished dates are kept.

#### Syntax
`call ftsk_apply_line(line, task, status, msg)`

#### Parameters
`line`: A scalar of type `character(len=*)`. The line.

`task`: A scalar of derived type `ftsk_typ_task`. The task to fill in. It is modified (`intent(inout)`).

#### Returns
`status`: A scalar of type `integer`. 0 = ok.

`msg`: A scalar of type `character(len=*)`. The reason if status is not 0.


## Task to Task Line

### `ftsk_task_line`

#### Description
The task written as one line that ftsk_apply_line reads back (name, then keywords).

#### Syntax
`line = ftsk_task_line(task)`

#### Parameters
`task`: A scalar of derived type `ftsk_typ_task`. The task.

#### Returns
An allocatable scalar of type `character(len=:)`. The line.


## Set Field

### `ftsk_set_field`

#### Description
Sets one field by its keyword (used by `ftsk modify`). Fields: task, pr, sc, due, tim, prog, re, tag, note, complete, created, finished (the full words name, priority, scope, progress, time and repeat also work). Dates accept everything ftsk_str2date does.

#### Syntax
`call ftsk_set_field(task, field, val, status)`

#### Parameters
`task`: A scalar of derived type `ftsk_typ_task`. The task to change. It is modified (`intent(inout)`).

`field`: A scalar of type `character(len=*)`. The field name, any case.

`val`: A scalar of type `character(len=*)`. The new value as text.

#### Returns
`status`: A scalar of type `integer`. 0 = ok; otherwise the task is unchanged.


## Split Keyword

### `ftsk_split_key`

#### Description
Splits one word of a command line into keyword and text. Long form `key:val` (pr:1 due:fri tag:work note:text) and short forms `+work` `@fri` `:1` `%40`; a short form only counts if the rest is valid, otherwise the word is no keyword.

#### Syntax
`call ftsk_split_key(word, key, val)`

#### Parameters
`word`: A scalar of type `character(len=*)`. The word.

#### Returns
`key`: A scalar of type `character(len=*)`. The keyword in its long spelling (lower case), blank if none.

`val`: A scalar of type `character(len=*)`. The text of the keyword.


## Has Tag

### `ftsk_has_tag`

#### Description
Does the task carry the tag? (any case)

#### Syntax
`yes = ftsk_has_tag(task, tag)`

#### Parameters
`task`: A scalar of derived type `ftsk_typ_task`. The task.

`tag`: A scalar of type `character(len=*)`. The tag.

#### Returns
A scalar of type `logical`.


## Tag Text

### `ftsk_tag_text`

#### Description
The tags joined by commas ("work,writing"); if longer than `width` it is cut and ends with "~".

#### Syntax
`text = ftsk_tag_text(task, width)`

#### Parameters
`task`: A scalar of derived type `ftsk_typ_task`. The task.

`width`: A scalar of type `integer`. Longest text wanted.

#### Returns
An allocatable scalar of type `character(len=:)`. The text.

