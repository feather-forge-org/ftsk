module ftsk_api

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | The programming interface of ftsk. A program that wants to use     |
! | ftsk (the command line, the tui, your own tool) writes             |
! |   use :: ftsk_api                                                  |
! | and needs nothing else. Every name starts with ftsk_; the          |
! | procedures are generic interfaces for the procedures of the other  |
! | modules, nothing is added. Nothing here prints (except ftsk_fio    |
! | warnings on standard error); errors come back in `status`/`msg`.   |
! | Constants have the short names of ftsk_con and ftsk_ini; they are  |
! | exported with the prefix, rename them when using them:             |
! |   use :: ftsk_api, only: c_reset => ftsk_c_reset                   |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! Public interface of ftsk for command line, tui and other programs.
!!
!! Start with `ftsk_load_config()` (or `ftsk_set_task_directory(path, status, persist=.false.)`
!! to use a directory of your own without touching the user's config.json). Every call that
!! reads or writes tasks reads or writes the JSON files; there is no handle and no locking.
!! Lists returned in `intent(out)` allocatable arguments are allocated by the procedure.
!! Day numbers are Julian day numbers (integer arithmetic on dates), weekdays run from
!! 1 (Monday) to 7 (Sunday), dates are integer arrays (year, month, day) and an all-zero date
!! means "not set". Ids are of kind `ftsk_i4`.

! ==== Modules

  use :: ftsk_ini, only: ftsk_i4 => i4, ftsk_wp => wp
  use :: ftsk_con, only: ftsk_max_tag => c_max_tag, &
                          ftsk_c_esc => c_esc, ftsk_c_reset => c_reset, ftsk_c_bold => c_bold, ftsk_c_dim => c_dim, &
                          ftsk_c_red => c_red, ftsk_c_green => c_green, ftsk_c_yellow => c_yellow, ftsk_c_magenta => c_magenta, &
                          ftsk_c_cyan => c_cyan, &
                          ftsk_p_dim => p_dim, ftsk_p_red => p_red, ftsk_p_yellow => p_yellow, ftsk_p_cyan => p_cyan, &
                          ftsk_app_title => app_title, ftsk_about_ftsk => about_ftsk, ftsk_about_author => about_author, &
                          ftsk_about_code => about_code, ftsk_about_licence => about_licence, &
                          f_theme_code
  use :: ftsk_typ, only: ftsk_typ_task, ftsk_typ_query
  use :: ftsk_dat, only: s_today, f_date2num, f_num2date, s_str2date, f_date2str, f_date2key, f_num2abb, f_time2str, s_str2time, &
                          f_add_period, f_add_months, f_weekday, f_days_in_month, f_valid_date, f_lower
  use :: ftsk_fio, only: s_load_config, s_set_task_directory, s_get_task_directory, s_set_colors, s_get_colors, &
                          s_set_theme, s_get_theme, s_get_themes, s_ensure_dir, s_read_tasks, s_write_tasks
  use :: ftsk_lin, only: s_apply_line, f_task_line, s_set_field, s_split_key, f_has_tag, f_tag_text
  use :: ftsk_qry, only: s_parse_query, s_query_tasks, f_task_score, f_is_overdue
  use :: ftsk_tsk, only: s_add_task, s_read_task, s_save_task, s_finish_task, s_delete_task, &
                          s_clear_archive, s_delete_archived, s_resolve_task
  use :: ftsk_fmt, only: f_row_header, f_task_row, f_due_label, f_archive_header, f_archive_row
  use :: ftsk_sys, only: f_isatty

! ==== Options

  implicit none
  private

! ==== Public names

  ! kinds and types
  public :: ftsk_i4, ftsk_wp
  public :: ftsk_typ_task, ftsk_typ_query

  ! constants: limits, terminal codes (16 colours), palette (24-bit colours), texts
  public :: ftsk_max_tag
  public :: ftsk_c_esc, ftsk_c_reset, ftsk_c_bold, ftsk_c_dim
  public :: ftsk_c_red, ftsk_c_green, ftsk_c_yellow, ftsk_c_magenta, ftsk_c_cyan
  public :: ftsk_p_dim, ftsk_p_red, ftsk_p_yellow, ftsk_p_cyan
  public :: ftsk_app_title, ftsk_about_ftsk, ftsk_about_author, ftsk_about_code, ftsk_about_licence

  ! setup and storage
  public :: ftsk_load_config, ftsk_set_task_directory, ftsk_get_task_directory
  public :: ftsk_set_colors, ftsk_get_colors, ftsk_ensure_dir
  public :: ftsk_set_theme, ftsk_get_theme, ftsk_get_themes, ftsk_theme_code
  public :: ftsk_read_tasks, ftsk_write_tasks

  ! tasks
  public :: ftsk_add_task, ftsk_read_task, ftsk_save_task, ftsk_finish_task
  public :: ftsk_delete_task, ftsk_delete_archived, ftsk_clear_archive, ftsk_resolve_task

  ! task lines: text <-> task
  public :: ftsk_apply_line, ftsk_task_line, ftsk_set_field, ftsk_split_key, ftsk_has_tag, ftsk_tag_text

  ! filter, sort, score
  public :: ftsk_parse_query, ftsk_query_tasks, ftsk_task_score, ftsk_is_overdue

  ! dates and text
  public :: ftsk_str2time, ftsk_time2str
  public :: ftsk_today, ftsk_date2num, ftsk_num2date, ftsk_str2date, ftsk_date2str, ftsk_date2key, ftsk_num2abb
  public :: ftsk_add_period, ftsk_add_months, ftsk_weekday, ftsk_days_in_month, ftsk_valid_date, ftsk_lower

  ! rows for terminal output
  public :: ftsk_row_header, ftsk_task_row, ftsk_due_label, ftsk_archive_header, ftsk_archive_row, ftsk_isatty

! ==== Constants (exported with the prefix ftsk_)
!
!   ftsk_i4, ftsk_wp                  kinds: 4 byte integer (ids, day numbers), real64
!   ftsk_max_tag                      most tags one task can carry
!   ftsk_c_esc                        the escape character (start of every terminal code)
!   ftsk_c_reset, _bold, _dim         terminal codes: back to normal, bold, dim
!   ftsk_c_green, _yellow, _magenta, _cyan    terminal codes: the 16-colour set (follows the terminal theme)
!   ftsk_p_dim, _red, _yellow, _cyan  terminal codes: 24-bit colours of the current theme (read only)
!   ftsk_app_title, ftsk_about_*      texts of the help heading and of the Info tab

! ==== Interfaces
!
! Each block: what it does, the call, then the arguments (intent, type, meaning).
! `status` is 0 when everything is fine. Procedures with `optional` arguments can be
! called without them.

! ---------------------------------------------------------------------
! setup and storage
! ---------------------------------------------------------------------

  !! Finds the directories and reads config.json. Call it once at the start.
  !! The base directory is $FTSK_DIR, otherwise ~/.ftsk. Tasks live in its subfolder
  !! `ftsk_user` unless config.json names another `task_directory`; config.json also holds
  !! `colors` ("ansi" or "palette").
  !!
  !!     call ftsk_load_config()
  interface ftsk_load_config
    module procedure s_load_config
  end interface ftsk_load_config

  !! Sets the directory that holds tasks.json and archive.json (created if missing).
  !! The path must be absolute (start with /) and use only letters, digits, spaces and / . _ -
  !!
  !!     call ftsk_set_task_directory(path, status[, persist])
  !!
  !! - `path`    (in)  character(len=*)  the new directory
  !! - `status`  (out) integer           0 = ok, otherwise refused (config unchanged)
  !! - `persist` (in, optional) logical  save it to config.json? Default true. Use
  !!                                     `.false.` in tests and embedded programs.
  interface ftsk_set_task_directory
    module procedure s_set_task_directory
  end interface ftsk_set_task_directory

  !! The directory in use.
  !!
  !!     call ftsk_get_task_directory(path)
  !!
  !! - `path` (out) character(len=*)  the directory (blank-padded; use trim)
  interface ftsk_get_task_directory
    module procedure s_get_task_directory
  end interface ftsk_get_task_directory

  !! Sets the colours of the command line rows: "ansi" (the terminal's 16 colours, they
  !! follow its theme) or "palette" (24-bit pastels for dark backgrounds, as in the tui).
  !!
  !!     call ftsk_set_colors(scheme, status[, persist])
  !!
  !! - `scheme`  (in)  character(len=*)  "ansi" or "palette"
  !! - `status`  (out) integer           0 = ok, otherwise unknown scheme (nothing changed)
  !! - `persist` (in, optional) logical  save it to config.json? Default true.
  interface ftsk_set_colors
    module procedure s_set_colors
  end interface ftsk_set_colors

  !! Makes a theme the current one: its colours are used by ftsk_p_dim, _red, _yellow, _cyan and
  !! by ftsk_theme_code. A theme is an entry of `palettes.json` in the base directory, with
  !! colours as six hex digits (`{"my-theme": {"red": "e67d78", "bg": "383838"}}`); the built-in themes
  !! ftsk-pastels and ftsk-fortran also work without the file. Colours the theme leaves out keep their
  !! defaults.
  !!
  !!     call ftsk_set_theme(name, status[, persist])
  !!
  !! - `name`    (in)  character(len=*)  theme name (letters, digits, - and _)
  !! - `status`  (out) integer           0 = ok, otherwise there is no such theme (nothing changed)
  !! - `persist` (in, optional) logical  save it to config.json (key palette)? Default true.
  interface ftsk_set_theme
    module procedure s_set_theme
  end interface ftsk_set_theme

  !! The name of the current theme (ftsk-pastels unless config.json says otherwise).
  !!
  !!     call ftsk_get_theme(name)
  !!
  !! - `name` (out) character(len=*)  theme name
  interface ftsk_get_theme
    module procedure s_get_theme
  end interface ftsk_get_theme

  !! The names of all themes, alphabetical: the entries of `palettes.json`. The first
  !! call creates the file with the built-in themes if it does not exist.
  !!
  !!     call ftsk_get_themes(names)
  !!
  !! - `names` (out) character(len=64), allocatable  the names, one element each
  interface ftsk_get_themes
    module procedure s_get_themes
  end interface ftsk_get_themes

  !! The terminal code of a colour of the current theme, for programs with colours of their
  !! own (as ftsk-tui has for its backgrounds). A name that starts with bg gives a
  !! background code, any other a text colour.
  !!
  !!     code = ftsk_theme_code(key, fallback)
  !!
  !! - `key`      (in) character(len=*)  name of the colour in the theme file, e.g. bg_title
  !! - `fallback` (in) character(len=*)  RRGGBB (six hex digits) used if the theme has no such colour
  !! - result          character(len=19) the code, e.g. ESC[48;2;72;82;94m
  interface ftsk_theme_code
    module procedure f_theme_code
  end interface ftsk_theme_code

  !! The colour scheme in use.
  !!
  !!     call ftsk_get_colors(scheme)
  !!
  !! - `scheme` (out) character(len=*)  "ansi" or "palette"
  interface ftsk_get_colors
    module procedure s_get_colors
  end interface ftsk_get_colors

  !! Creates a directory (and its parents) if it does not exist yet.
  !!
  !!     call ftsk_ensure_dir(dir, status)
  !!
  !! - `dir`    (in)  character(len=*)  the directory
  !! - `status` (out) integer           0 = it exists now
  interface ftsk_ensure_dir
    module procedure s_ensure_dir
  end interface ftsk_ensure_dir

  !! Reads all open tasks (tasks.json), or all archived tasks (archive.json), in file order.
  !! A missing or unreadable file gives an empty list.
  !!
  !!     call ftsk_read_tasks(tasks[, archived])
  !!
  !! - `tasks`    (out) type(ftsk_typ_task), allocatable  the tasks (size 0 if none)
  !! - `archived` (in, optional) logical                  read the archive? Default false.
  interface ftsk_read_tasks
    module procedure s_read_tasks
  end interface ftsk_read_tasks

  !! Replaces the file with the given tasks (open tasks, or the archive). Most programs
  !! should use ftsk_add_task, ftsk_save_task and friends instead.
  !!
  !!     call ftsk_write_tasks(tasks[, archived])
  !!
  !! - `tasks`    (in)  type(ftsk_typ_task)(:)  the tasks to store
  !! - `archived` (in, optional) logical        write the archive? Default false.
  interface ftsk_write_tasks
    module procedure s_write_tasks
  end interface ftsk_write_tasks

! ---------------------------------------------------------------------
! tasks
! ---------------------------------------------------------------------

  !! Creates a task from a task line such as `Write report pr:1 due:fri +work`
  !! (see ftsk_apply_line for the words). The task gets the lowest id that no open or
  !! archived task uses.
  !!
  !!     call ftsk_add_task(line, id, status, msg)
  !!
  !! - `line`   (in)  character(len=*)  the task line
  !! - `id`     (out) integer(ftsk_i4)  id of the new task, 0 if none was created
  !! - `status` (out) integer           0 = ok
  !! - `msg`    (out) character(len=*)  the reason if status is not 0
  interface ftsk_add_task
    module procedure s_add_task
  end interface ftsk_add_task

  !! Reads one open task by id.
  !!
  !!     call ftsk_read_task(id, task)
  !!
  !! - `id`   (in)  integer(ftsk_i4)    the id to look for
  !! - `task` (out) type(ftsk_typ_task) the task; `task%id` is 0 if there is no such task
  interface ftsk_read_task
    module procedure s_read_task
  end interface ftsk_read_task

  !! Saves a changed task (`task%id` says which one). A task with `task%complete` set is
  !! moved to the archive instead (no undo); if it repeats, the next occurrence is created.
  !!
  !!     call ftsk_save_task(task[, next_id])
  !!
  !! - `task`    (inout) type(ftsk_typ_task)  the task to store
  !! - `next_id` (out, optional) integer(ftsk_i4)  id of the new repeat, 0 if none
  interface ftsk_save_task
    module procedure s_save_task
  end interface ftsk_save_task

  !! Finishes a task: it moves to the archive with today's date. A repeating task is
  !! created again, due one period after the old due date (moved past today if needed).
  !! A task that is not finished does not repeat.
  !!
  !!     call ftsk_finish_task(id[, next_id])
  !!
  !! - `id`      (in)  integer(ftsk_i4)  the task to finish
  !! - `next_id` (out, optional) integer(ftsk_i4)  id of the new repeat, 0 if none
  interface ftsk_finish_task
    module procedure s_finish_task
  end interface ftsk_finish_task

  !! Deletes an open task without archiving it.
  !!
  !!     call ftsk_delete_task(id)
  !!
  !! - `id` (in) integer(ftsk_i4)  the task to delete
  interface ftsk_delete_task
    module procedure s_delete_task
  end interface ftsk_delete_task

  !! Deletes one archived task for good. Its id can be used again.
  !!
  !!     call ftsk_delete_archived(id)
  !!
  !! - `id` (in) integer(ftsk_i4)  the archived task to delete
  interface ftsk_delete_archived
    module procedure s_delete_archived
  end interface ftsk_delete_archived

  !! Deletes every archived task. Their ids can be used again.
  !!
  !!     call ftsk_clear_archive(n)
  !!
  !! - `n` (out) integer  number of tasks deleted
  interface ftsk_clear_archive
    module procedure s_clear_archive
  end interface ftsk_clear_archive

  !! Finds one open task by id or by name. A reference that is all digits is an id.
  !! Anything else is a name: an exact match (any case), otherwise a unique start of a name.
  !!
  !!     call ftsk_resolve_task(reference, id, status)
  !!
  !! - `reference` (in)  character(len=*)  an id or a name
  !! - `id`        (out) integer(ftsk_i4)  the id found, 0 if none
  !! - `status`    (out) integer           0 = found, 1 = not found, 2 = more than one match
  interface ftsk_resolve_task
    module procedure s_resolve_task
  end interface ftsk_resolve_task

! ---------------------------------------------------------------------
! task lines: text <-> task
! ---------------------------------------------------------------------

  !! Reads a task line into a task. Plain words make up the name; keywords set the rest:
  !!
  !!     pr:1 .. pr:3    priority, 1 = highest (pr:0 = none)       short form  :1
  !!     sc:0 .. sc:3    scope, 1 = small ... 3 = large (0 = none) 
  !!     due:DATE        today, tomorrow, yesterday, fri, +3d, -3d, 2026-12-31, none   short form  @fri
  !!     tim:HHMM        time of day, four digits (0000-2359); needs due   short form  _1400
  !!     prog:0 .. 99    progress in percent                       short form  %40
  !!     tag:work        a tag (repeat it, or tag:work,home)       short form  +work
  !!     re:1w           repeat: 1d, 2d, 1w, 1m, 1y ... or none
  !!     note:TEXT       a note; takes the rest of the line, so it goes last
  !!
  !! The full words priority, scope, progress, time and repeat work as well as pr, sc, prog,
  !! tim and re. A word that is no keyword stays in the name. Name, pr, sc, due, tim, prog,
  !! tag, re and note are replaced by what the line says (a missing keyword clears that
  !! field); the id and the created and finished dates are kept.
  !!
  !!     call ftsk_apply_line(line, task, status, msg)
  !!
  !! - `line`   (in)    character(len=*)    the line
  !! - `task`   (inout) type(ftsk_typ_task) the task to fill in
  !! - `status` (out)   integer             0 = ok
  !! - `msg`    (out)   character(len=*)    the reason if status is not 0
  interface ftsk_apply_line
    module procedure s_apply_line
  end interface ftsk_apply_line

  !! The task written as one line that ftsk_apply_line reads back (name, then keywords).
  !!
  !!     line = ftsk_task_line(task)
  !!
  !! - `task` (in) type(ftsk_typ_task)  the task
  !! - result      character(len=:), allocatable  the line
  interface ftsk_task_line
    module procedure f_task_line
  end interface ftsk_task_line

  !! Sets one field by its keyword (used by `ftsk modify`). Fields: task, pr, sc, due, tim,
  !! prog, re, tag, note, complete, created, finished (the full words name, priority, scope,
  !! progress, time and repeat also work). Dates accept everything ftsk_str2date does.
  !!
  !!     call ftsk_set_field(task, field, val, status)
  !!
  !! - `task`   (inout) type(ftsk_typ_task)  the task to change
  !! - `field`  (in)    character(len=*)     the field name, any case
  !! - `val`    (in)    character(len=*)     the new value as text
  !! - `status` (out)   integer              0 = ok; otherwise the task is unchanged
  interface ftsk_set_field
    module procedure s_set_field
  end interface ftsk_set_field

  !! Splits one word of a command line into keyword and text. Long form `key:val`
  !! (pr:1 due:fri tag:work note:text) and short forms `+work` `@fri` `:1` `%40`; a short
  !! form only counts if the rest is valid, otherwise the word is no keyword.
  !!
  !!     call ftsk_split_key(word, key, val)
  !!
  !! - `word` (in)  character(len=*)  the word
  !! - `key`  (out) character(len=*)  the keyword in its long spelling (lower case), blank if none
  !! - `val`  (out) character(len=*)  the text of the keyword
  interface ftsk_split_key
    module procedure s_split_key
  end interface ftsk_split_key

  !! Does the task carry the tag? (any case)
  !!
  !!     yes = ftsk_has_tag(task, tag)
  !!
  !! - `task` (in) type(ftsk_typ_task)  the task
  !! - `tag`  (in) character(len=*)     the tag
  !! - result      logical
  interface ftsk_has_tag
    module procedure f_has_tag
  end interface ftsk_has_tag

  !! The tags joined by commas ("work,writing"); if longer than `width` it is cut and
  !! ends with "~".
  !!
  !!     text = ftsk_tag_text(task, width)
  !!
  !! - `task`  (in) type(ftsk_typ_task)  the task
  !! - `width` (in) integer              longest text wanted
  !! - result       character(len=:), allocatable  the text
  interface ftsk_tag_text
    module procedure f_tag_text
  end interface ftsk_tag_text

! ---------------------------------------------------------------------
! filter, sort, score
! ---------------------------------------------------------------------

  !! Reads filter words (as typed after `ftsk list`, or into the tui filter):
  !!
  !!     tag:work                       only tasks with that tag
  !!     pr:1                           only that priority (pr:0 = none set)
  !!     due:today|overdue|none         only tasks due then (or just the word overdue)
  !!     due:FROM..TO                   only tasks due from one day to another, both included (+1d..+1w, fri..+2w)
  !!     due:DATE                       only tasks due on that day (2026-12-24, tomorrow, yesterday, fri, +3d, -3d)
  !!     re:any|none|1w                 only repeating tasks, only tasks that do not repeat, or that repeat
  !!     sort:due|pr|tag|score          order (default due: overdue first, undated last)
  !!     any other word                 must occur in the name or note
  !!
  !!     call ftsk_parse_query(line, query, status, msg)
  !!
  !! - `line`   (in)  character(len=*)       the words
  !! - `query`  (out) type(ftsk_typ_query)   the parsed query
  !! - `status` (out) integer                0 = ok
  !! - `msg`    (out) character(len=*)       the reason if status is not 0
  interface ftsk_parse_query
    module procedure s_parse_query
  end interface ftsk_parse_query

  !! Keeps the tasks that match a query and puts them in the order the query asks for.
  !!
  !!     call ftsk_query_tasks(tasks, query, result)
  !!
  !! - `tasks`  (in)  type(ftsk_typ_task)(:)             all tasks
  !! - `query`  (in)  type(ftsk_typ_query)               filter and order
  !! - `result` (out) type(ftsk_typ_task), allocatable   the matching tasks, in order
  interface ftsk_query_tasks
    module procedure s_query_tasks
  end interface ftsk_query_tasks

  !! How much a task deserves attention now (higher = sooner); the order of sort:score.
  !! Priority counts most (1 = highest), then how close or late the due date is, a started
  !! task gets a small boost, and a larger scope adds up to 32 points, less as progress grows.
  !!
  !!     score = ftsk_task_score(task, today_number)
  !!
  !! - `task`         (in) type(ftsk_typ_task)  the task
  !! - `today_number` (in) integer(ftsk_i4)     day number of today (ftsk_date2num)
  !! - result              integer              the score
  interface ftsk_task_score
    module procedure f_task_score
  end interface ftsk_task_score

  !! True if the task has a due date before today.
  !!
  !!     late = ftsk_is_overdue(task, today_number)
  !!
  !! - `task`         (in) type(ftsk_typ_task)  the task
  !! - `today_number` (in) integer(ftsk_i4)     day number of today
  !! - result              logical
  interface ftsk_is_overdue
    module procedure f_is_overdue
  end interface ftsk_is_overdue

! ---------------------------------------------------------------------
! dates and text
! ---------------------------------------------------------------------

  !! Today's date from the clock (read on every call).
  !!
  !!     call ftsk_today(date)
  !!
  !! - `date` (out) integer(ftsk_i4)(3)  year, month, day
  interface ftsk_today
    module procedure s_today
  end interface ftsk_today

  !! Julian day number of a date. Date arithmetic becomes integer arithmetic: three days
  !! later is `+ 3`, and dates compare with .lt. and .gt.
  !!
  !!     n = ftsk_date2num(date)
  !!
  !! - `date` (in) integer(ftsk_i4)(3)  year, month, day
  !! - result      integer(ftsk_i4)     the day number
  interface ftsk_date2num
    module procedure f_date2num
  end interface ftsk_date2num

  !! The date of a Julian day number; the inverse of ftsk_date2num.
  !!
  !!     date = ftsk_num2date(n)
  !!
  !! - `n` (in) integer(ftsk_i4)  the day number
  !! - result   integer(ftsk_i4)(3)  year, month, day
  interface ftsk_num2date
    module procedure f_num2date
  end interface ftsk_num2date

  !! Reads a date from text: YYYY-MM-DD, today, tomorrow, yesterday, a weekday (mon ... sun,
  !! friday; always the NEXT such day, never today), +Nd +Nw +Nm +Ny (from today), -Nd -Nw -Nm -Ny (back
  !! from today), or none (an all-zero date).
  !!
  !!     call ftsk_str2date(text, date, status[, ref])
  !!
  !! - `text`   (in)  character(len=*)       the text
  !! - `date`   (out) integer(ftsk_i4)(3)    year, month, day (all zero for none)
  !! - `status` (out) integer                0 = ok, 1 = not understood
  !! - `ref`    (in, optional) integer(ftsk_i4)(3)  the date "today" means (for tests)
  interface ftsk_str2date
    module procedure s_str2date
  end interface ftsk_str2date

  !! A date as YYYY-MM-DD; an empty string for a date that is not set.
  !!
  !!     text = ftsk_date2str(date)
  !!
  !! - `date` (in) integer(ftsk_i4)(3)  year, month, day
  !! - result      character(len=:), allocatable  the text
  interface ftsk_date2str
    module procedure f_date2str
  end interface ftsk_date2str

  !! Reads a time of day written as exactly four digits, HHMM (0000 to 2359). An empty
  !! text or none gives -1 (not set).
  !!
  !!     call ftsk_str2time(text, time, status)
  !!
  !! - `text`   (in)  character(len=*)     the text, e.g. 1400
  !! - `time`   (out) integer(ftsk_i4)     the time as HHMM (1400), -1 = not set
  !! - `status` (out) integer              0 = ok, 1 = not a time
  interface ftsk_str2time
    module procedure s_str2time
  end interface ftsk_str2time

  !! A time as HHMM (four digits); an empty string for a time that is not set (-1).
  !!
  !!     text = ftsk_time2str(time)
  !!
  !! - `time` (in) integer(ftsk_i4)  the time as HHMM, -1 = not set
  !! - result      character(len=:), allocatable  the text
  interface ftsk_time2str
    module procedure f_time2str
  end interface ftsk_time2str

  !! An integer that sorts like the date; 0 for a date that is not set. Use it to ask
  !! "is a date set?" (`ftsk_date2key(date) .ne. 0`) or to compare dates.
  !!
  !!     key = ftsk_date2key(date)
  !!
  !! - `date` (in) integer(ftsk_i4)(3)  year, month, day
  !! - result      integer(ftsk_i4)     the key
  interface ftsk_date2key
    module procedure f_date2key
  end interface ftsk_date2key

  !! Three-letter weekday name (Mon, Tue ...) of a day number.
  !!
  !!     abbr = ftsk_num2abb(n)
  !!
  !! - `n` (in) integer(ftsk_i4)  the day number
  !! - result   character(len=3)  the name
  interface ftsk_num2abb
    module procedure f_num2abb
  end interface ftsk_num2abb

  !! Weekday of a day number: 1 = Monday ... 7 = Sunday.
  !!
  !!     w = ftsk_weekday(n)
  !!
  !! - `n` (in) integer(ftsk_i4)  the day number
  !! - result   integer(ftsk_i4)  1 to 7
  interface ftsk_weekday
    module procedure f_weekday
  end interface ftsk_weekday

  !! Number of days in a month (leap years included).
  !!
  !!     n = ftsk_days_in_month(y, m)
  !!
  !! - `y` (in) integer(ftsk_i4)  the year
  !! - `m` (in) integer(ftsk_i4)  the month, 1 to 12
  !! - result   integer(ftsk_i4)  28 to 31
  interface ftsk_days_in_month
    module procedure f_days_in_month
  end interface ftsk_days_in_month

  !! True if the date exists (year 1 to 9999).
  !!
  !!     ok = ftsk_valid_date(date)
  !!
  !! - `date` (in) integer(ftsk_i4)(3)  year, month, day
  !! - result      logical
  interface ftsk_valid_date
    module procedure f_valid_date
  end interface ftsk_valid_date

  !! A date plus k days (d), weeks (w), months (m) or years (y). Months and years clamp
  !! the day to the target month (31 Jan + 1 month = 28 or 29 Feb).
  !!
  !!     later = ftsk_add_period(date, unit, k)
  !!
  !! - `date` (in) integer(ftsk_i4)(3)  year, month, day
  !! - `unit` (in) character(len=1)     d, w, m or y
  !! - `k`    (in) integer(ftsk_i4)     how many (negative goes back)
  !! - result      integer(ftsk_i4)(3)  the new date
  interface ftsk_add_period
    module procedure f_add_period
  end interface ftsk_add_period

  !! A date plus k months; the day is clamped to the length of the target month.
  !!
  !!     later = ftsk_add_months(date, k)
  !!
  !! - `date` (in) integer(ftsk_i4)(3)  year, month, day
  !! - `k`    (in) integer(ftsk_i4)     months to add (negative goes back)
  !! - result      integer(ftsk_i4)(3)  the new date
  interface ftsk_add_months
    module procedure f_add_months
  end interface ftsk_add_months

  !! Text in lower case (letters A-Z only); useful for comparing what the user typed.
  !!
  !!     out = ftsk_lower(s)
  !!
  !! - `s` (in) character(len=*)  the text
  !! - result   character(len=len(s))  the text in lower case
  interface ftsk_lower
    module procedure f_lower
  end interface ftsk_lower

! ---------------------------------------------------------------------
! rows for terminal output (the same ones the command line and the tui print)
! ---------------------------------------------------------------------

  !! The column headings that go with ftsk_task_row:
  !! `  ID  PR  SC  DUE         TIM   PROG  RE    TAG         TASK`
  !!
  !!     line = ftsk_row_header()
  interface ftsk_row_header
    module procedure f_row_header
  end interface ftsk_row_header

  !! One open task as one line in the column layout of ftsk_row_header (the first 56
  !! characters are fixed columns, the name follows). With `color` priority 1 is red
  !! (magenta in the 16 colours), 2 yellow; due today or overdue is red, tomorrow and the
  !! day after yellow; tags are cyan.
  !!
  !!     row = ftsk_task_row(task, today_number, color, width[, base][, palette])
  !!
  !! - `task`         (in) type(ftsk_typ_task)  the task
  !! - `today_number` (in) integer(ftsk_i4)     day number of today
  !! - `color`        (in) logical              add terminal colour codes?
  !! - `width`        (in) integer              cut or pad to this many visible characters (0 = no limit)
  !! - `base`         (in, optional) character(len=*)  the colour code every cell returns to
  !!                                            (text and background of the row; default: the terminal's)
  !! - `palette`      (in, optional) logical    use the 24-bit palette instead of the 16 colours?
  !! - result                character(len=:), allocatable  the line
  interface ftsk_task_row
    module procedure f_task_row
  end interface ftsk_task_row

  !! The due date in words: today, tomorrow, a weekday within the next week, "3d late",
  !! otherwise YYYY-MM-DD; a dash if there is no due date.
  !!
  !!     label = ftsk_due_label(task, today_number)
  !!
  !! - `task`         (in) type(ftsk_typ_task)  the task
  !! - `today_number` (in) integer(ftsk_i4)     day number of today
  !! - result              character(len=10)    the label
  interface ftsk_due_label
    module procedure f_due_label
  end interface ftsk_due_label

  !! The column headings that go with ftsk_archive_row.
  !!
  !!     line = ftsk_archive_header()
  interface ftsk_archive_header
    module procedure f_archive_header
  end interface ftsk_archive_header

  !! One finished task as one line: id, finish date, tags, name.
  !!
  !!     row = ftsk_archive_row(task, color[, width][, base][, palette])
  !!
  !! - `task`    (in) type(ftsk_typ_task)  the task
  !! - `color`   (in) logical              add terminal colour codes?
  !! - `width`   (in, optional) integer    visible width (absent or 0 = no limit)
  !! - `base`    (in, optional) character(len=*)  as in ftsk_task_row
  !! - `palette` (in, optional) logical    as in ftsk_task_row
  !! - result           character(len=:), allocatable  the line
  interface ftsk_archive_row
    module procedure f_archive_row
  end interface ftsk_archive_row

  !! True if a file descriptor is a terminal. Use it to decide whether to add colours.
  !!
  !!     tty = ftsk_isatty(fd)
  !!
  !! - `fd` (in) integer  0 = standard input, 1 = standard output
  !! - result    logical
  interface ftsk_isatty
    module procedure f_isatty
  end interface ftsk_isatty

end module ftsk_api
