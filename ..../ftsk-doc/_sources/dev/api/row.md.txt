---
title: "ROW: Rows"
---

# ROW: Rows

This is the API documentation for all procedures that build the one-line display of a task (as used by the command line).

## Row Header

### `ftsk_row_header`

#### Description
The column headings that go with ftsk_task_row: `  ID  PR  SC  DUE         TIM   PROG  RE    TAG         TASK`

#### Syntax
`line = ftsk_row_header()`

#### Parameters
None.

#### Returns
Nothing is returned.


## Task Row

### `ftsk_task_row`

#### Description
One open task as one line in the column layout of ftsk_row_header (the first 56 characters are fixed columns, the name follows). With `color` priority 1 is red (magenta in the 16 colours), 2 yellow; due today or overdue is red, tomorrow and the day after yellow; tags are cyan.

#### Syntax
`row = ftsk_task_row(task, today_number, color, width[, base][, palette])`

#### Parameters
`task`: A scalar of derived type `ftsk_typ_task`. The task.

`today_number`: A scalar of type `integer(ftsk_i4)`. Day number of today.

`color`: A scalar of type `logical`. Add terminal colour codes?

`width`: A scalar of type `integer`. Cut or pad to this many visible characters (0 = no limit).

`base`: A scalar of type `character(len=*)`. The colour code every cell returns to (text and background of the row; default: the terminal's). Optional.

`palette`: A scalar of type `logical`. Use the 24-bit palette instead of the 16 colours? Optional.

#### Returns
An allocatable scalar of type `character(len=:)`. The line.


## Due Label

### `ftsk_due_label`

#### Description
The due date in words: today, tomorrow, a weekday within the next week, "3d late", otherwise YYYY-MM-DD; a dash if there is no due date.

#### Syntax
`label = ftsk_due_label(task, today_number)`

#### Parameters
`task`: A scalar of derived type `ftsk_typ_task`. The task.

`today_number`: A scalar of type `integer(ftsk_i4)`. Day number of today.

#### Returns
A scalar of type `character(len=10)`. The label.


## Archive Header

### `ftsk_archive_header`

#### Description
The column headings that go with ftsk_archive_row.

#### Syntax
`line = ftsk_archive_header()`

#### Parameters
None.

#### Returns
Nothing is returned.


## Archive Row

### `ftsk_archive_row`

#### Description
One finished task as one line: id, finish date, tags, name.

#### Syntax
`row = ftsk_archive_row(task, color[, width][, base][, palette])`

#### Parameters
`task`: A scalar of derived type `ftsk_typ_task`. The task.

`color`: A scalar of type `logical`. Add terminal colour codes?

`width`: A scalar of type `integer`. Visible width (absent or 0 = no limit). Optional.

`base`: A scalar of type `character(len=*)`. As in ftsk_task_row. Optional.

`palette`: A scalar of type `logical`. As in ftsk_task_row. Optional.

#### Returns
An allocatable scalar of type `character(len=:)`. The line.


## Terminal Check

### `ftsk_isatty`

#### Description
True if a file descriptor is a terminal. Use it to decide whether to add colours.

#### Syntax
`tty = ftsk_isatty(fd)`

#### Parameters
`fd`: A scalar of type `integer`. 0 = standard input, 1 = standard output.

#### Returns
A scalar of type `logical`.

