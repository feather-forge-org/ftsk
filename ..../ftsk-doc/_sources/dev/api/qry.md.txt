---
title: "QRY: Queries"
---

# QRY: Queries

This is the API documentation for all procedures that filter and sort tasks (`due:today..+1w tag:work sort:score`) and compute the score.

## Parse Query

### `ftsk_parse_query`

#### Description
Reads filter words (as typed after `ftsk list`, or into the tui filter):

```text
tag:work                       only tasks with that tag
pr:1                           only that priority (pr:0 = none set)
due:today|overdue|none         only tasks due then (or just the word overdue)
due:FROM..TO                   only tasks due from one day to another, both included (+1d..+1w, fri..+2w)
re:any|none|1w                only repeating tasks, only tasks that do not repeat, or that repeat
due:DATE                       only tasks due on that day (2026-12-24, tomorrow, yesterday, fri, +3d, -3d)
sort:due|pr|tag|score          order (default due: overdue first, undated last)
any other word                 must occur in the name or note
```

#### Syntax
`call ftsk_parse_query(line, query, status, msg)`

#### Parameters
`line`: A scalar of type `character(len=*)`. The words.

#### Returns
`query`: A scalar of derived type `ftsk_typ_query`. The parsed query.

`status`: A scalar of type `integer`. 0 = ok.

`msg`: A scalar of type `character(len=*)`. The reason if status is not 0.


## Query Tasks

### `ftsk_query_tasks`

#### Description
Keeps the tasks that match a query and puts them in the order the query asks for.

#### Syntax
`call ftsk_query_tasks(tasks, query, result)`

#### Parameters
`tasks`: A rank-1 array of derived type `ftsk_typ_task`. All tasks.

`query`: A scalar of derived type `ftsk_typ_query`. Filter and order.

#### Returns
An allocatable rank-1 array of derived type `ftsk_typ_task`. The matching tasks, in order.


## Score

### `ftsk_task_score`

#### Description
How much a task deserves attention now (higher = sooner); the order of sort:score. Priority counts most (1 = highest), then how close or late the due date is, a started task gets a small boost, and a larger scope adds up to 32 points, less as progress grows.

#### Syntax
`score = ftsk_task_score(task, today_number)`

#### Parameters
`task`: A scalar of derived type `ftsk_typ_task`. The task.

`today_number`: A scalar of type `integer(ftsk_i4)`. Day number of today (ftsk_date2num).

#### Returns
A scalar of type `integer`. The score.


## Overdue

### `ftsk_is_overdue`

#### Description
True if the task has a due date before today.

#### Syntax
`late = ftsk_is_overdue(task, today_number)`

#### Parameters
`task`: A scalar of derived type `ftsk_typ_task`. The task.

`today_number`: A scalar of type `integer(ftsk_i4)`. Day number of today.

#### Returns
A scalar of type `logical`.

