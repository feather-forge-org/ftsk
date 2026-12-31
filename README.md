# FTSK - Fast Task

![FTSK Logo](./doc/media/logo/FTSK_icon.svg)

`FTSK - Fast Task` is Free and Open-Source Software (FOSS) that lets you manage your tasks efficiently. It is fast, lightweight, clutter-free, versatile, and powered by `Fortran`. Tasks are stored as simple `.json` files using [json-fortran](https://github.com/jacobwilliams/json-fortran). It comes with a Command Line Interface for creating and managing tasks, and offers a public application programming interface that lets you integrate `ftsk`'s functionality into your own software.

If you want to use `ftsk` with a terminal user interface or graphical user interface, see the packages [`ftsk-tui`](https://github.com/sebastian-mutz/ftsk-tui) and [`ftsk-gui`](https://github.com/sebastian-mutz/ftsk-gui).

## <span style="color:#734f96">Commands</span>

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


## <span style="color:#734f96">The Task Line</span>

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


## <span style="color:#734f96">Details and Examples</span>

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


## <span style="color:#734f96">Good-to-Know's</span>

### Dates

The following are valid entries for dates:

- An iso date in the format YYYY-MM-DD (e.g., `2026-12-31`).
- `today`, `tomorrow`, `yesterday`, and `none`.
- A weekday (`fri`, `friday`, `thu` ...) weekday always means the **next** such day, never today; e.g., on a Friday, `due:fri` is a week away. 
- A specified time period from today written as +Np or -Np, where N is the number and p is the period. E.g., `-3d`, `+2w`, `+1m`, `+1y`. `+1d` is the same as `tomorrow`, `-1d` is the same as `yesterday`. Valid periods are `d`(days), `w`(weeks), `m`(months), and `y`(years). 


**Note**:
The current date ("today") is always read from the clock each time `ftsk` runs. 


### Score

For each task, a `score` is calculated. It is higher for high priority, large scope scope and an approaching due date. Making progress on a large task reduces its score. The score can be used for ranking tasks using `sort:score`.

**Details.** `sort:score` ranks by priority first (20 points per level: 60, 40, 20; 1 = highest, 3 = lowest), then the due date (overdue 100+, today 60, within 3 days 40, within a week 20), with a small bonus for tasks that are already started. **Scope** adds up to 32 points (16 for every step above 1; no scope counts as 1), reduced by the progress made: `16 * (scope - 1) * (100 - progress) / 100`. A large project of low priority can therefore still rank high, while a large task that is 90% done is rated almost like a small one that has not been started.


### Storage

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


### Compatibility between FTSK, FTSK-TUI and FTSK-TUI

All versions of `FTSK` (`ftsk`, `ftsk.tui` and `ftsk-gui`) share the same style of configuration files and task storage. If the user directories are set to the same (or left as default), you can manage the same tasks with different interfaces (CLI, TUI, GUI). For example, a task created through command line will show up in the TUI and GUI versions, and vice versa.


### Gotcha's

There are a few things to watch out for:

- **The keyword `note:` comes last.** It takes the rest of the line, so `+work` or `@fri` written after it become part of the note and aren't recognised as keywords. This allows your more freedom in writing your task description.
- **Do not use short forms in the title.** A word of the name that starts with `+`, `@`, `_`, `:` or `%` and could be read as a keyword is read as one: `Buy +delicious seebs` creates the tag `delicious`, and `Meet @fri` sets a due date. Words that are not valid keywords stay in the name (`+2`, `@home`, `:)`, `%d`, `100%`), so a typo such as `@frday` also ends up in the name. Use the long forms or reword the title if in doubt. 
- **A weekday is always the upcoming one**, so `due:fri` on a Friday means next Friday.
- **Full words work too** for keywords `pr`, `sc`, `prog`, `re` and `tim`, you can also use `priority:`, `scope:`, `progress:`, `repeat:`, `time:`.
- **Quotes are only for the shell.** Put the whole line in quotes if it has `( ) & ; *` and similar characters, once around the line; `ftsk` itself has no quoting.

Keywords can be in any case and anywhere before the note. Any other word, including `Meeting:` or a keyword without a value (`due:`), is simply part of the name.


## <span style="color:#734f96">Using the FTSK API</span>

`FTSK` also offers a public API, so you can build your own apps around its functionality. To do so, add `ftsk` as an fpm dependency in your fpm.toml file:

```toml
[dependencies]
ftsk = { git = "https://github.com/sebastian-mutz/ftsk.git" }
```

In your code, `use :: ftsk_api`. That module (`src/ui/ftsk_api.f90`) is the interface, and the only one you need: every name starts with `ftsk_` (to avoid name conflicts) and is a generic interface. Every interface is documented in that file (what it does, the call, each argument with intent and type). Nothing in it prints; errors come back in `status` (and `msg`).

The command line interface (`ftsk_cli`) uses only `ftsk_api`, so it is a working example. 


### Hints

- Call `ftsk_load_config` or `ftsk_set_task_directory` first. With `persist = .false.` the user's `config.json` is not touched.
- Every call reads and writes the JSON files; there is no in-memory handle and no locking, so two programs changing the tasks at the same moment can lose an update (the files themselves are replaced whole, never half-written).
- Lists that come back (`tasks`, `found`) are allocated by the procedure. Day numbers are Julian day numbers, weekdays run 1 (Monday) to 7 (Sunday), a date that is all zero is "not set".
- `ftsk_fio` writes a line to standard error when a file cannot be read or written.
- The row procedures and the terminal codes are part of the interface so that programs built on the library can print the same rows as the command line; a program that does not print to a terminal can ignore them.
- `test/test_api.f90` shows the main groups in use.

For detailed API documentation, see the associated docs.

## <span style="color:#734f96">Code Layout</span>

```
app/main.f90            program entry
src/ini/  ftsk_ini      kinds and standard units
          ftsk_con      limits, texts, terminal escape codes (16 colours, the colours of the current theme)
          ftsk_typ      task and query types
src/io/   ftsk_fio      JSON storage: tasks.json, archive.json, task directory, config (directory, colors, theme)
          ftsk_sys      the only operating system access: creating directories, is-a-terminal (libc through iso_c_binding)
          ftsk_thm      colour themes: palettes.json, the built-in ftsk-pastels and ftsk-fortran
src/core/ ftsk_dat      dates: day numbers, weekdays (Monday = 1), month arithmetic, due:fri-style parsing, periods (2d, 1w ...)
          ftsk_lin      task lines (pr: sc: due: tim: prog: tag: re: note:), single fields, tags
          ftsk_qry      filters, sort orders, score
          ftsk_tsk      add, save, finish, delete, archive, repeat, lookup. Prints nothing
src/ui/   ftsk_api      the interface (ftsk_* names, see above); the command line uses only this module
          ftsk_fmt      one-line task rows with colours (reached through ftsk_api)
          ftsk_cli      command line, written only against ftsk_api
test/     test_dat      test_lin  test_qry  test_tsk  test_api      (fpm test)
```

### Licence

`ftsk-tui` is released under the MIT licence.


## <span style="color:#734f96">Get and Install</span>

### Single Line Install

To skip building, install the ready-made package from the channel:

```sh
pixi global install -c https://prefix.dev/channels/@sebastian-mutz/feather-forge/ -c conda-forge ftsk
```

### Build, Run and Install (Pixi)

[Pixi](https://pixi.sh) provides the compiler, fpm and all other tools from conda-forge, so
nothing else needs to be installed. In the folder of the package:

```sh
pixi run update               # fetch or refresh the dependencies
pixi run build                # build ftsk
pixi run cli                  # run it (arguments are passed on, e.g. `pixi run cli list`)
pixi run install              # build and copy ftsk to ~/.local/bin
pixi run install /usr/local   # ... or to another prefix (/usr/local/bin)
```

`build`, `cli` and `install` run `update` first. The installed program finds its libraries
through the pixi environment of the package folder, so keep the folder after installing.

### Build, Run and Install (FPM)

Requires a Fortran compiler (gfortran), the [Fortran Package Manager](https://github.com/fortran-lang/fpm) and git (fpm fetches JSON-Fortran 9.3.1).

In the folder of the package, you can ...

1. ... build the package with:

    ```sh
    fpm build --profile release                      # compile only
    ```

2. ... run the package (without installation) with:

    ```sh
    fpm run --profile release -- list                # build if needed, then run from the build folder (arguments after `--`)
    ```

3. ... or install the package with:

    ```sh
    fpm install --profile release --prefix ~/.local  # build if needed, then copy ftsk to ~/.local/bin
    ```

`--profile release` makes an optimised build (without it fpm makes a slower debug build); use it in every command so the build is reused. The tests run with `fpm test`.

### Use FTSK

Once installed, you simply run the command `ftsk` in a terminal (see commands below).

### Supported Platforms

`FTSK` currently work on Linux distributions and macOS.


## <span style="color:#734f96">Technology</span>

Modern `Fortran`, [json-fortran](https://github.com/jacobwilliams/json-fortran), [Fortran Package Manager](https://github.com/fortran-lang/fpm)

![FTSK Logo](./doc/media/logo/powered_by_Fortran_wide.png)

