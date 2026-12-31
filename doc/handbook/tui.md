---
title: TUI
---

# Terminal User Interface (TUI)

:::{note}
Information about `task line` construction, filter and sorting options, date formats, data storage, etc. are relevant to all interfaces and therefore provided in the general [FTSK Reference](./ref.md).
:::


## Window Tabs

The command `ftsk-tui` opens a full-screen interface with five tabs: **Tasks**, **Calendar**, **Archive**, **Config** and **Info**. You can switch tabs with `h` / `l` or the left / right arrow keys. Generally, the screen is laid out from top to bottom as:

- **Banner**: tabs and app name. 
- **Title bar**: the date and tab-specific information, such as the applied filter and the position in the list (e.g., `3/12`).
- **Body**: task lists, task details, etc.
- **Key bdindings**, so you do not have to remember any of them.
- A row for messages and a prompt row at the very bottom.

### Tasks

The Tasks tab displays open tasks with the columns `ID PR SC DUE TIM PROG RE TAG TASK` for task ID, priority, scope, due date, time, progress, repeat period, tag, and task name, respectively. (This is the same list you get when executing the command `ftsk list`.)

![The FTSK-TUI Tasks tab](../media/screens/tui_tasks.png)

The details block shows all ten task attributes in seperate lines. A terminal needs 22 rows for all of the contents to be displayed; fewer lines will drop the last lines (the empty row first, then the note) rather than the list or the keys. Below the keys are two rows: the message row (for feedback to user input) and the prompt row (`new>`, `modify>`, `filter>`, `directory>`). 

The filter (`filter:none` when empty) applies to the task tab and uses the same words as the commend `ftsk list` (e.g., `due:1w` and `re:any`). Typing `none` or an empty line clears it. The sort cycles with `s` through due, pr, tag, and score. 


### Calendar

The days of the month are displayed at the top as a regular calendar grid, with the weekdays (Mo to Su, weeks start on Monday) as column labels. Days with open tasks are written in yellow and the currently selected date is highlighted. Below the grid, the open tasks for the selected day are displayed. This follows the same style of list as Tasks tab.

![The FTSK-TUI Calendar tab](../media/screens/tui_calendar.png)

The down arrow or `k` moves to the next date, the up arrow or `j` moves to the previous one. Months switch when stepping into days of the next or previous month. Also,`b` jumps to the next month and `v` to the previous one. `g` goes to today. `f` filters as in the Task tab. (Each day is implemented as the query `due:YYYY-MM-DD` of `ftsk list`, so the same view can be achieved by command line). 


### Archive

The archive tab shows finished tasks (newest first), with the columns `ID FINISHED TAG TASK`. The archive ignores the sort. Only moving, filtering, reloading and deleting work: `d` deletes the selected task for good (and frees its ID), `c` clears the whole archive (all tasks, not just the filtered ones). Both ask for a confirmation first.

![The FTSK-TUI Archive tab](../media/screens/tui_archive.png)


### Config

`j` / `k` select a line. On **User Directory**, `m` or Enter asks for a new directory (a full path; an empty line cancels; existing task files are not moved). On a theme, `m` or Enter applies it (the one in use is marked `*`).

![The FTSK-TUI Config tab](../media/screens/tui_config.png)

The TUI uses the theme chosen here. The default (shown here) is `ftsk-pastels`; the `ftsk-fortran` theme (shown below) uses purple colour accents. The themes are entries of `palettes.json` in the base directory, and the choice is saved in `config.json`. (The module `src/ftsk_pal.f90` reads the colours from the theme). A terminal with true colour is needed, such as as KDE Konsole (shown here), GNOME Terminal, Macintosh Terminal, or similar is needed.

![The FTSK-TUI with the ftsk-fortran theme](../media/screens/tui_fortran_theme.png)

### Info

**About FTSK** shows some general information about the software, and the **Cheat Sheet** (a list of the keywords for a task line).

![The FTSK-TUI Info tab](../media/screens/tui_info.png)


## Key Bindings

The following are the general key bindings for the TUI:

| Key | Action |
|---|---|
| `j` `k`, up/down arrows, `g` `G`, PgUp/PgDn | move (Calendar: `k` next date, `j` previous, `b`/`v` next/previous month, `g` today) |
| `h` `l`, left/right arrows | switch tab (Tasks, Calendar, Archive, Config, Info) |
| `space` or `x` | finish, after a `yes/no [y/n]` confirmation (repeating tasks reappear) |
| `n` | new: type a task line |
| `m` | modify: the selected task as a line (name, pr, sc, due, tim, prog, tag, re, note); in the Config tab, change the user directory or apply the selected theme |
| `c` | in the Archive tab: delete all archived tasks, after a confirmation |
| `d` or Delete | delete (an open or, in the Archive tab, an archived task), after a `yes/no [y/n]` confirmation (Esc is no) |
| `0` to `3` | set priority (1 = highest, 0 = none) |
| `s` | cycle the sort: due, pr, tag, score |
| `f` | filter, with the same words as `ftsk list` (empty clears) |
| `r` | reload from disk (all tabs) |
| `q` or Ctrl-C | quit |

In a prompt: left/right, Home/End (or Ctrl-A/Ctrl-E), Backspace, Delete, Ctrl-U clears the line, Enter accepts, Esc cancels. A line with a mistake stays on screen with the error shown, so you can fix it. In `modify` the note is the end of the line, so text typed at the end becomes part of the note. The window size and the date are checked about once a second, so resizing redraws shortly after and the screen stays right past midnight. If the program is killed while the TUI is open and the terminal is left without echo, `stty sane` or `reset` restores it.


