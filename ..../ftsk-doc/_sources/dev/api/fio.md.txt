---
title: "FIO: Files and I/O"
---

# FIO: Files and I/O

This is the API documentation for all procedures that set up the task directory, the colours and the themes, and read or write the task files.

## Load Configuration

### `ftsk_load_config`

#### Description
Finds the directories and reads `config.json`. Call it once at the start. The base directory is $FTSK_DIR, otherwise ~/.ftsk. Tasks are stored in its subfolder `ftsk_user` unless `config.json` names another `task_directory`. The same file also lists available colour palettes, which are stored in the subfolder `palettes`.

#### Syntax
`call ftsk_load_config()`

#### Parameters
None.

#### Returns
Nothing is returned.


## Set Task Directory

### `ftsk_set_task_directory`

#### Description
Sets the directory that holds `tasks.json` and `archive.json` (created if missing). The path must be absolute (start with /) and use only letters, digits, spaces and / . _ -

#### Syntax
`call ftsk_set_task_directory(path, status[, persist])`

#### Parameters
`path`: A scalar of type `character(len=*)`. The new directory.

`persist`: A scalar of type `logical`. Save it to config.json? Default true. Use `.false.` in tests and embedded programs. Optional.

#### Returns
`status`: A scalar of type `integer`. 0 = ok, otherwise refused (config unchanged).


## Get Task Directory

### `ftsk_get_task_directory`

#### Description
The directory in use.

#### Syntax
`call ftsk_get_task_directory(path)`

#### Parameters
None.

#### Returns
`path`: A scalar of type `character(len=*)`. The directory (blank-padded; use trim).


## Set Colours

### `ftsk_set_colors`

#### Description
Sets the colours of the command line rows: "ansi" (the terminal's 16 colours, they follow its theme) or colours of the selected palette (24-bit pastels for dark backgrounds, as in the tui).

#### Syntax
`call ftsk_set_colors(scheme, status[, persist])`

#### Parameters
`scheme`: A scalar of type `character(len=*)`. "ansi" or "palette".

`persist`: A scalar of type `logical`. Save it to config.json? Default true. Optional.

#### Returns
`status`: A scalar of type `integer`. 0 = ok, otherwise unknown scheme (nothing changed).


## Get Colours

### `ftsk_get_colors`

#### Description
The colour scheme in use.

#### Syntax
`call ftsk_get_colors(scheme)`

#### Parameters
None.

#### Returns
`scheme`: A scalar of type `character(len=*)`. "ansi" or "palette".


## Set Theme

### `ftsk_set_theme`

#### Description
Makes a theme the current one: its colours are used by ftsk_p_dim, _red, _yellow, _cyan and by ftsk_theme_code. A theme is an entry of `palettes.json` in the base directory, with colours as six hex digits (`{"my-theme": {"red": "e67d78", "bg": "383838"}}`); the built-in themes ftsk-pastels and ftsk-fortran also work without the file. Colours the theme leaves out keep their defaults.

#### Syntax
`call ftsk_set_theme(name, status[, persist])`

#### Parameters
`name`: A scalar of type `character(len=*)`. Theme name (letters, digits, - and _).

`persist`: A scalar of type `logical`. Save it to config.json (key palette)? Default true. Optional.

#### Returns
`status`: A scalar of type `integer`. 0 = ok, otherwise there is no such theme (nothing changed).


## Get Theme

### `ftsk_get_theme`

#### Description
The name of the current theme (ftsk-pastels unless config.json says otherwise).

#### Syntax
`call ftsk_get_theme(name)`

#### Parameters
None.

#### Returns
`name`: A scalar of type `character(len=*)`. Theme name.


## Get Themes

### `ftsk_get_themes`

#### Description
The names of all themes, alphabetical: the entries of `palettes.json`. The first call creates the file with the built-in themes if it does not exist.

#### Syntax
`call ftsk_get_themes(names)`

#### Parameters
None.

#### Returns
`names`: An allocatable scalar of type `character(len=64)`. The names, one element each.


## Theme Colour Code

### `ftsk_theme_code`

#### Description
The terminal code of a colour of the current theme, for programs with colours of their own (as ftsk-tui has for its backgrounds). A name that starts with bg gives a background code, any other a text colour.

#### Syntax
`code = ftsk_theme_code(key, fallback)`

#### Parameters
`key`: A scalar of type `character(len=*)`. Name of the colour in the theme file, e.g. bg_title.

`fallback`: A scalar of type `character(len=*)`. RRGGBB (six hex digits) used if the theme has no such colour.

#### Returns
A scalar of type `character(len=19)`. The code, e.g. ESC[48;2;72;82;94m.


## Ensure Directory

### `ftsk_ensure_dir`

#### Description
Creates a directory (and its parents) if it does not exist yet.

#### Syntax
`call ftsk_ensure_dir(dir, status)`

#### Parameters
`dir`: A scalar of type `character(len=*)`. The directory.

#### Returns
`status`: A scalar of type `integer`. 0 = it exists now.


## Read Tasks

### `ftsk_read_tasks`

#### Description
Reads all open tasks (tasks.json), or all archived tasks (archive.json), in file order. A missing or unreadable file gives an empty list.

#### Syntax
`call ftsk_read_tasks(tasks[, archived])`

#### Parameters
`archived`: A scalar of type `logical`. Read the archive? Default false. Optional.

#### Returns
`tasks`: An allocatable rank-1 array of derived type `ftsk_typ_task`. The tasks (size 0 if none).


## Write Tasks

### `ftsk_write_tasks`

#### Description
Replaces the file with the given tasks (open tasks, or the archive). Most programs should use ftsk_add_task, ftsk_save_task and friends instead.

#### Syntax
`call ftsk_write_tasks(tasks[, archived])`

#### Parameters
`tasks`: A rank-1 array of derived type `ftsk_typ_task`. The tasks to store.

`archived`: A scalar of type `logical`. Write the archive? Default false. Optional.

#### Returns
Nothing is returned.

