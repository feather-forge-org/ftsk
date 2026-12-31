---
title: "TSK: Tasks"
---

# TSK: Tasks

This is the API documentation for all procedures that add, read, change, finish and delete tasks. Finishing a task moves it to the archive.

## Add Task

### `ftsk_add_task`

#### Description
Creates a task from a task line such as `Write report pr:1 due:fri +work` (see ftsk_apply_line for the words). The task gets the lowest id that no open or archived task uses.

#### Syntax
`call ftsk_add_task(line, id, status, msg)`

#### Parameters
`line`: A scalar of type `character(len=*)`. The task line.

#### Returns
`id`: A scalar of type `integer(ftsk_i4)`. Id of the new task, 0 if none was created.

`status`: A scalar of type `integer`. 0 = ok.

`msg`: A scalar of type `character(len=*)`. The reason if status is not 0.


## Read Task

### `ftsk_read_task`

#### Description
Reads one open task by id.

#### Syntax
`call ftsk_read_task(id, task)`

#### Parameters
`id`: A scalar of type `integer(ftsk_i4)`. The id to look for.

#### Returns
`task`: A scalar of derived type `ftsk_typ_task`. The task; `task%id` is 0 if there is no such task.


## Save Task

### `ftsk_save_task`

#### Description
Saves a changed task (`task%id` says which one). A task with `task%complete` set is moved to the archive instead (no undo); if it repeats, the next occurrence is created.

#### Syntax
`call ftsk_save_task(task[, next_id])`

#### Parameters
`task`: A scalar of derived type `ftsk_typ_task`. The task to store. It is modified (`intent(inout)`).

`next_id`: A scalar of type `integer(ftsk_i4)`. Id of the new repeat, 0 if none. Optional.

#### Returns
Nothing is returned.


## Finish Task

### `ftsk_finish_task`

#### Description
Finishes a task: it moves to the archive with today's date. A repeating task is created again, due one period after the old due date (moved past today if needed). A task that is not finished does not repeat.

#### Syntax
`call ftsk_finish_task(id[, next_id])`

#### Parameters
`id`: A scalar of type `integer(ftsk_i4)`. The task to finish.

`next_id`: A scalar of type `integer(ftsk_i4)`. Id of the new repeat, 0 if none. Optional.

#### Returns
Nothing is returned.


## Delete Task

### `ftsk_delete_task`

#### Description
Deletes an open task without archiving it.

#### Syntax
`call ftsk_delete_task(id)`

#### Parameters
`id`: A scalar of type `integer(ftsk_i4)`. The task to delete.

#### Returns
Nothing is returned.


## Delete Archived Task

### `ftsk_delete_archived`

#### Description
Deletes one archived task for good. Its id can be used again.

#### Syntax
`call ftsk_delete_archived(id)`

#### Parameters
`id`: A scalar of type `integer(ftsk_i4)`. The archived task to delete.

#### Returns
Nothing is returned.


## Clear Archive

### `ftsk_clear_archive`

#### Description
Deletes every archived task. Their ids can be used again.

#### Syntax
`call ftsk_clear_archive(n)`

#### Parameters
None.

#### Returns
`n`: A scalar of type `integer`. Number of tasks deleted.


## Resolve Task

### `ftsk_resolve_task`

#### Description
Finds one open task by id or by name. A reference that is all digits is an id. Anything else is a name: an exact match (any case), otherwise a unique start of a name.

#### Syntax
`call ftsk_resolve_task(reference, id, status)`

#### Parameters
`reference`: A scalar of type `character(len=*)`. An id or a name.

#### Returns
`id`: A scalar of type `integer(ftsk_i4)`. The id found, 0 if none.

`status`: A scalar of type `integer`. 0 = found, 1 = not found, 2 = more than one match.

