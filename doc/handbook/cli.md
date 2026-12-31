---
title: CLI
---

# Command Line Interface (CLI)

:::{note}
Information about `task line` construction, filter and sorting options, date formats, data storage, etc. are relevant to all interfaces and therefore provided in the general [FTSK Reference](./ref.md).
:::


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


## The Task Line

`FTSK` tasks are written as a single line of text. This is the `task line`. Keywords (or their short forms) are used to add specific attributes to the task. For example, `due:today` (or `@today`) sets the task's due date to today, `tag:code,ftsk` (or `+work,ftsk`) adds the two tags to the task, and `pr:1` (or `:1`) sets the priority of the task to 1 (high). 

A full `task line` can look like this: `Feed birbs due:today re:1d note:This is important!`. The task's name will be set to "Feed birbs", the due day will be set to today, the tasks repeats every day, and a note is added that read "This is important!". Plain words make up the name; keywords set the other fields. Keywords can be written in any case, anywhere before `note:`.


### Cheat Sheet

| Keyword | Short | Meaning     | Possible Values                                                              |
| ------- | ----- | ----------- | ---------------------------------------------------------------------------- |
| `pr:`   | `:`   | priority    | `1` (highest) to `3` (lowest).                                               |
| `sc:`   |       | scope       | `1` (small) to `3` (large).                                                  |
| `due:`  | `@`   | due date    | `today`, `tomorrow`, `yesterday`, a weekday (e.g., `fri`), a date (`YYYY-MM-DD`), a specified period (e.g., `-3d`, `+2w`, `+1y`), or `none`. |
| `tim:`  | `_`   | time of day | Four digit time (`HHMM`); needs a due date.                                  |
| `prog:` | `%`   | progress    | Percentage (`0` to `99`; finishing a task puts it at `100`).                 |
| `tag:`  | `+`   | tags        | One word or several words separated by commas (e.g., `code,work`). The keyword can also be used multiple times (e.g., `tag:code tag:work`). |
| `re:`   |       | repeat      | The period after the event is repeated (e.g., `1d`, `2d`, `1w`, `1m`, `1y`; the next (repeated) task is created when the current one is finished. |
| `note:` |       | note        | `text`. It takes the rest of the line, so write it last.                     |

A word of the name that looks like a short form, such as `+work`, is read as a keyword. Words that are not valid keywords (`@home`, `100%`) stay in the name.

The short forms and the long forms mean the same and can be mixed: `ftsk new test @today :1 %0 +work note:this is a note`. They work for `new`, `modify`, `list` and `archive`. 


## Details and Examples

### View Dashboard (`ftsk`)

Typing `ftsk` with no arguments shows the counts, then **OVERDUE**, **DUE TODAY** and **UPCOMING** (the next five tasks with a due date after today).

### Create New Tasks (`new`)

The command `ftsk new` creates a new task. It should be followed by a task line that begins with a task title and may be followed by any combination of valid keywords.

Example use:

```bash
ftsk new Feed pigeons due:today re:1d note:They need seeb! # name, due date, repeat period, and note 
ftsk new "Exercise (rowing) due:tomorrow"                  # a task line with special characters () using quotes
ftsk new Write report pr:3 due:fri tag:work                # name, priority, due date, tag in one line
ftsk new Write report :3 @fri +work                        # the same, with the short forms
```

### Listing and Queries (`list` and `archive`)

`list` and `archive` take any combination of:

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

Example use:

```sh
ftsk list overdue
ftsk list tag:work sort:pr
ftsk list due:week report
ftsk list due:week tag:work sort:score
ftsk list due:2026-12-24
```

The columns in the displayed lists are `ID PR SC DUE TIM PROG RE TAG TASK`; ID is the task ID, TASK is the task name, and the rest correspond to the keywords described in earlier sections. 


### Modify Tasks (`modify`)

The command `modify` is simply a way to edit the `task line`. You can use it to modify or add attributes of existing tasks.

```sh
ftsk modify 3 pr:2 due:fri tag:work,deep
ftsk modify Write prog:40 re:1w
ftsk modify 3 :2 @mon +work +deep    # short forms; several tags are all set
ftsk modify 3 complete:yes           # same as ftsk finish 3
```

Nothing is saved unless every value is valid. 


### Finish Tasks (`finish`) and Repeated Tasks

Tasks can be finished with the `finish` command. 

```bash
ftsk finish report # finish (matches the start of a unique name)
ftsk finish 45     # finish task with ID number 45
```

Finishing a task moves it to `archive.json`. `ftsk archive clear` deletes the whole archive after a yes/no question; the IDs it held can then be used again. If the finished task has a `repeat` attribute, the next occurrence is created as a new task with the same name, note, priority, tags and repeat:

- the new due date is one period after the old one (after today if the task had no due date);
- if that is not after today, whole periods are added until it is, so `repeat:1w` finished three weeks late comes back on its usual weekday, in the future;
- finishing early keeps the schedule: due Friday, done Wednesday, comes back the Friday after.

A monthly task due on the 31st moves to the 28th/29th after February and stays there.

**IDs.** A new task gets the lowest id that no open and no archived task has, so IDs freed by `delete` or `archive clear` are reused.


### Deleting Tasks (`delete`)

Typing `ftsk delete [ID]` will delete the task that has been assigned the specified ID. It will not be moved to the archive like finished tasks.


### Configure FTSK (`config`)

Typing `ftsk config` brings up configuration options. You can change your user directory and colour theme.

