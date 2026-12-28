---
title: Terminal User Interface (TUI)
---

# Terminal User Interface

`ftsk-tui` is a full-screen terminal interface for ftsk. It is a separate package that uses `ftsk` as a library (through `ftsk_api` only), so it reads and writes the same task files as the command line. It is plain Fortran; the terminal is handled with `stty` and `/dev/tty`, so it needs a POSIX terminal (Linux, macOS, WSL) with true colour.

:::{note}
The folder `ftsk-tui` and the folder `ftsk` must sit side by side (`fpm.toml` points to `../ftsk`).
:::

## Start

```bash
cd ftsk-tui
fpm run
```

Put the executable `ftsk-tui` on your `PATH` to use it as a command (`fpm install` works too). It uses the alternate screen, so the terminal history is untouched.

## Tabs

Switch with `h` / `l` or the left / right arrow keys.

| Tab | Content |
| --- | ------- |
| Tasks | the open tasks, with the same columns as `ftsk list` |
| Calendar | a month grid and the tasks due on the selected day |
| Archive | finished tasks, newest first |
| Config | the user directory and the themes; `m` or Enter changes the directory or applies the selected theme |
| Info | about the program |

## Screen

From top to bottom: the banner (tabs and name), the title bar (date, counts, sort, filter, position in the list such as `3/12`), the column headings, the list, a rule with the details of the selected task, the key help, a message row and a prompt row.

```text
 Tasks  Calendar  Archive  Config  Info | FTSK - Fast Tasks
  Wed 2026-12-23  open 4  overdue 1  sort:due  filter:none                              1/4
  ID  PR  SC  DUE         TIM   PROG  RE    TAG         TASK
   4  1   3   9d late     1400   30%        code        Fix PR404
--- details -------------------------------------------------------
 task:     Fix PR404
 id:       4
 priority: 1
 scope:    3
 due:      2026-12-10 1400 (9d late)
 progress: 30%
 repeat:   -
 tag:      code
 created:  2026-12-19
 note:     -
--- keys ----------------------------------------------------------
 finish [space] -- new [n] -- modify [m] -- delete [d] -- priority [0-3]
 filter [f] -- sort [s] -- reload [r] -- move [j/k] -- tabs [h/l] -- quit [q]
 (message row)
new> (prompt row)
```

The details block has 11 lines (ten fields and an empty row) and needs 22 rows of terminal for all of them. A shorter terminal drops the last lines (the empty row first, then the note), never the list or the keys. The list keeps at least 2 rows and scrolls.

## Keys

| Key | Action |
| --- | ------ |
| `j` `k`, up/down arrows, `g` `G`, PgUp/PgDn | move |
| `h` `l`, left/right arrows | switch tab |
| `space` or `x` | finish, after a `yes/no [y/n]` confirmation (repeating tasks reappear) |
| `n` | new: type a task line |
| `m` | modify: the selected task as a line; in the Config tab, change the user directory or apply the selected theme |
| `c` | in the Archive tab: delete all archived tasks, after a confirmation |
| `d` or Delete | delete (an open task, or in the Archive tab an archived one), after a confirmation |
| `0` to `3` | set priority (1 = highest, 0 = none) |
| `s` | cycle the sort: due, pr, tag, score |
| `f` | filter, with the same words as `ftsk list` (empty or `none` clears) |
| `r` | reload from disk |
| `q` or Ctrl-C | quit |

Keys that do not work in a tab say so in the message row.

### Prompts

`new>`, `modify>`, `filter>` and `directory>` read one line. The line is a [task line](./usage.md#task-lines) (or a query for the filter). Left/right, Home/End (or Ctrl-A/Ctrl-E), Backspace, Delete, Ctrl-U (clear), Enter (accept) and Esc (cancel) work. A line with a mistake stays on screen with the error shown, so you can fix it. In `modify` the note is the end of the line, so text typed at the end becomes part of the note.

### Filter

The filter applies to both task tabs and the Calendar. It is highlighted in yellow when active. The Archive ignores the sort.

## Calendar

The Calendar shows the month of the selected date as a grid (weeks start on Monday). Today has the grey background of the column headings, the selected date the blue of the title bar. Days with open tasks are written in yellow. Below the grid are the open tasks due on the selected day, in the same columns as the Tasks tab (undated tasks never appear). The tab is view only.

| Key | Action |
| --- | ------ |
| `k` or down | next date |
| `j` or up | previous date |
| `b` | next month |
| `v` | previous month |
| `g` | today |
| `f` | filter (a `due:` word in the filter is replaced by the selected day) |

Each day is the query `due:YYYY-MM-DD` of `ftsk list`. On a short terminal the grid shows fewer weeks (always including the selected one).

## Colours

The interface uses the theme chosen in the Config tab (24-bit colour; the default `ftsk-pastels` has soft pastels on a slate grey, `ftsk-fortran` cool pastels on slate with purple accents). Themes are entries of `palettes.json` in the ftsk base folder, and the choice is saved in `config.json`. Coral red marks priority 1, overdue and today; yellow marks priority 2, tomorrow and the day after, messages and an active filter; the overdue count in the title bar is coral red. `ftsk_pal` reads the colours from the theme through `ftsk_theme_code`, and the command line shares the theme (`ftsk config`, choice 2).

## Troubleshooting

The window size and the date are checked about once a second, so resizing redraws shortly after. If the program is killed while the interface is open and the terminal is left without echo, `stty sane` or `reset` restores it.

## Code layout

| Module | Purpose |
| ------ | ------- |
| `ftsk_pal` | colours only the interface needs |
| `ftsk_tty` | terminal input via `stty` and `/dev/tty` |
| `ftsk_tui` | the screen, keys and actions |

Everything else (tasks, parsing, queries, storage, rows) comes from the library through `ftsk_api`. The auto-generated documentation of these modules is in the [developer section](../dev/index.md).
