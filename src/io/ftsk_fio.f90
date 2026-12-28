module ftsk_fio

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | JSON storage. Files in the task directory:                         |
! |   tasks.json    the open tasks      {"tasks": [ {...}, {...} ]}    |
! |   archive.json  the finished tasks  (same layout)                  |
! | A whole file is read or written at once.                           |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! JSON storage.

  ! load modules
  use :: ftsk_ini, only: i4, std_e
  use :: ftsk_con, only: c_max_tag
  use :: ftsk_thm, only: s_load_theme, s_list_themes, f_valid_theme
  use :: ftsk_typ, only: ftsk_typ_task
  use :: ftsk_dat, only: f_date2str, f_time2str, s_str2date, s_str2time
  use :: json_module, only: json_core, json_file, json_value
  use :: ftsk_sys, only: s_make_dir

  ! basic options
  implicit none
  private

  ! declare public procedures
  public :: s_read_tasks, s_write_tasks
  public :: s_load_config, s_set_task_directory, s_get_task_directory
  public :: s_set_colors, s_get_colors
  public :: s_set_theme, s_get_theme, s_get_themes
  public :: s_ensure_dir

  ! base directory (config.json lives here) and task directory (tasks.json, archive.json)
  character(len=512), save :: base_directory = ''
  character(len=512), save :: task_directory = ''

  ! colours of the command line rows: 'ansi' (the 16 terminal colours) or 'palette' (24-bit pastels)
  character(len=8), save :: color_scheme = 'ansi'

  ! theme in use (a set of colours in <base>/palettes.json, see ftsk_thm)
  character(len=32), save :: theme_name = 'ftsk-pastels'

contains

! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_read_tasks(tasks, archived)

! ==== Description
!! Reads all tasks of tasks.json (or archive.json if `archived` is true), in file order.
!! A missing or unreadable file gives no tasks.

! ==== Declarations
  type(ftsk_typ_task), allocatable, intent(out) :: tasks(:)       !! tasks read
  logical            , intent(in), optional     :: archived       !! read the archive?
  type(json_file)                               :: doc            !! json document
  character(len=:)   , allocatable              :: filename       !! file to read
  character(len=24)                             :: path           !! json path of one task
  logical                                       :: exists, found  !! file exists, key found
  integer                                       :: i, n, var_type !! loop index, task count, json type

! ==== Instructions

! ---- check the file

  ! an empty list is returned if there is no file or it cannot be read
  allocate(tasks(0))
  filename = f_filename(archived)
  inquire(file=filename, exist=exists)
  if (.not. exists) return

! ---- load it

  call doc%initialize()
  call doc%load(filename)
  if (doc%failed()) then
    write(std_e,'(A)') 'ftsk: could not parse '//filename
    call doc%destroy()
    return
  endif

! ---- read every task

  ! number of entries in the "tasks" array
  call doc%info('tasks', found, var_type, n)
  if (.not. found) n = 0
  deallocate(tasks)
  allocate(tasks(n))
  ! each entry is read into its task
  do i = 1, n
    write(path,'("tasks(",I0,").")') i
    call s_get_task(doc, trim(path), tasks(i))
  enddo
  call doc%destroy()

end subroutine s_read_tasks


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_get_task(doc, path, task)

! ==== Description
!! Reads one task from the array element named by `path` (for example "tasks(3).").

! ==== Declarations
  type(json_file)    , intent(inout) :: doc      !! loaded document
  character(len=*)   , intent(in)    :: path     !! prefix of the task's keys
  type(ftsk_typ_task), intent(out)   :: task     !! task read
  character(len=:)   , allocatable   :: text     !! a string value
  character(len=64)  , allocatable   :: svals(:) !! the tags
  logical                            :: found    !! key found?
  integer                            :: n        !! number of tags
  integer                            :: status   !! parse status

! ==== Instructions

! ---- text and number fields

  ! a missing key leaves the default of the task type
  call doc%get(path//'id', task%id, found)
  call doc%get(path//'name', text, found)
  if (found) task%name = text
  call doc%get(path//'note', text, found)
  if (found) task%note = text
  call doc%get(path//'repeat', text, found)
  if (found) task%repeat = text
  call doc%get(path//'priority', task%priority, found)
  call doc%get(path//'scope', task%scope, found)
  ! files from older versions may hold larger values: priority and scope go up to 3
  task%priority = max(0, min(task%priority, 3))
  task%scope = max(0, min(task%scope, 3))
  ! progress and completion flag
  call doc%get(path//'progress', task%progress, found)
  call doc%get(path//'complete', task%complete, found)

! ---- dates

  call s_get_date(doc, path//'date_i', task%date_i)
  call s_get_date(doc, path//'date_d', task%date_d)
  call s_get_date(doc, path//'date_f', task%date_f)

! ---- time of day ("HHMM" or "" if not set; a missing key leaves it not set)

  call doc%get(path//'time', text, found)
  if (found) call s_str2time(text, task%time, status)

! ---- tags

  call doc%get(path//'tags', svals, found)
  if (found .and. allocated(svals)) then
    n = min(c_max_tag, size(svals))
    if (n .gt. 0) task%tags(1:n) = svals(1:n)
  endif

end subroutine s_get_task


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_get_date(doc, key, date)

! ==== Description
!! Reads a date stored as "YYYY-MM-DD" (an empty string when it is not set).
!! The date is left as it was if the key is missing or the text is not a date.

! ==== Declarations
  type(json_file) , intent(inout) :: doc       !! loaded document
  character(len=*), intent(in)    :: key       !! full json path
  integer(i4)     , intent(inout) :: date(3)   !! date read
  character(len=:), allocatable   :: text      !! stored text
  integer(i4)                     :: parsed(3) !! date parsed from the text
  integer                         :: status    !! parse status
  logical                         :: found     !! key found?

! ==== Instructions
  call doc%get(key, text, found)
  if (.not. found) return
  call s_str2date(text, parsed, status)
  if (status .eq. 0) date = parsed

end subroutine s_get_date


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_write_tasks(tasks, archived)

! ==== Description
!! Writes all tasks to tasks.json (or archive.json if `archived` is true), replacing the file.
!! The file that is replaced is first copied to tasks.json.bak (archive.json.bak).

! ==== Declarations
  type(ftsk_typ_task), intent(in)           :: tasks(:)           !! tasks to write
  logical            , intent(in), optional :: archived           !! write the archive?
  type(json_core)                           :: json               !! json builder
  type(json_value)   , pointer              :: root, list, item   !! document, task array, one task
  type(json_value)   , pointer              :: tarr               !! tag array of one task
  character(len=:)   , allocatable          :: filename           !! file to write
  character(len=64)                         :: tags(c_max_tag)    !! tags that are set
  integer                                   :: i, j, status, ntag !! loop indices, status, tag count
  logical                                   :: failed             !! write failed?

! ==== Instructions

! ---- make sure the directory exists

  call s_ensure_dir(f_dir(), status)
  if (status .ne. 0) then
    write(std_e,'(A)') 'ftsk: unable to create the task directory.'
    return
  endif
  filename = f_filename(archived)

! ---- build the document

  call json%initialize()
  call json%create_object(root, '')
  call json%create_array(list, 'tasks')
  call json%add(root, list)
  ! one JSON object per task
  do i = 1, size(tasks)

    ! only tags that are set are stored
    ntag = 0
    do j = 1, c_max_tag
      if (len_trim(tasks(i)%tags(j)) .gt. 0) then
        ntag = ntag + 1
        tags(ntag) = tasks(i)%tags(j)
      endif
    enddo

    ! one object per task, with every key even if empty: dates are "YYYY-MM-DD" or "",
    ! the time is "HHMM" or "", tags are a (possibly empty) array
    call json%create_object(item, '')
    call json%add(item, 'id', int(tasks(i)%id))
    call json%add(item, 'name', trim(tasks(i)%name))
    call json%add(item, 'note', trim(tasks(i)%note))
    call json%add(item, 'date_i', f_date2str(tasks(i)%date_i))
    call json%add(item, 'date_d', f_date2str(tasks(i)%date_d))
    call json%add(item, 'date_f', f_date2str(tasks(i)%date_f))
    call json%add(item, 'time', f_time2str(tasks(i)%time))
    call json%add(item, 'priority', int(tasks(i)%priority))
    call json%add(item, 'scope', int(tasks(i)%scope))
    if (ntag .gt. 0) then
      call json%add(item, 'tags', tags(1:ntag), trim_str=.true.)
    else
      call json%create_array(tarr, 'tags')
      call json%add(item, tarr)
    endif
    call json%add(item, 'progress', int(tasks(i)%progress))
    call json%add(item, 'complete', tasks(i)%complete)
    call json%add(item, 'repeat', trim(tasks(i)%repeat))
    call json%add(list, item)
  enddo

! ---- keep a copy of the current file (tasks.json.bak), then write the file

  ! backup first, so that a failed write never loses the previous file
  call s_backup_file(filename)
  ! write the file and check for errors
  call json%print(root, filename)
  failed = json%failed()
  call json%destroy(root)
  if (failed) write(std_e,'(A)') 'ftsk: JSON write failed.'

end subroutine s_write_tasks


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_backup_file(filename)

! ==== Description
!! Copies `filename` to `filename`.bak (replacing an older backup) before the file is written.
!! Nothing happens if the file does not exist or is empty, so an empty file never replaces a
!! good backup.

! ==== Declarations
  character(len=*), intent(in)  :: filename !! file to copy
  character(len=:), allocatable :: text     !! content of the file
  integer                       :: n, unit  !! size in bytes, unit
  integer                       :: ios      !! status of the file operations
  logical                       :: exists   !! the file exists?

! ==== Instructions

! ---- read the whole file as bytes

  inquire(file=filename, exist=exists, size=n)
  if (.not. exists .or. n .lt. 1) return
  ! the file is copied as one block of bytes
  allocate(character(len=n) :: text)
  open(newunit=unit, file=filename, status='old', action='read', access='stream', form='unformatted', iostat=ios)
  if (ios .ne. 0) return
  read(unit, iostat=ios) text
  close(unit)
  if (ios .ne. 0) return

! ---- write it to the backup

  ! the copy replaces any older backup
  open(newunit=unit, file=filename//'.bak', status='replace', action='write', access='stream', form='unformatted', iostat=ios)
  if (ios .ne. 0) then
    write(std_e,'(A)') 'ftsk: could not write '//filename//'.bak'
    return
  endif
  write(unit) text
  close(unit)

end subroutine s_backup_file


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_load_config()

! ==== Description
!! Finds the directories and reads config.json. The base directory is $FTSK_DIR, or ~/.ftsk.
!! Tasks are stored in its subfolder ftsk_user unless config.json in the base directory names
!! another task_directory (an absolute path, see `ftsk config`). config.json can also hold
!! colors: "ansi" or "palette" and palette: the name of the theme (see ftsk_thm), which is loaded
!! here. The result does not depend on where ftsk is started from.

! ==== Declarations
  type(json_file)                 :: config        !! config.json
  character(len=512)              :: val           !! environment variable
  character(len=:)  , allocatable :: path          !! task_directory from config.json
  character(len=:)  , allocatable :: scheme        !! colors from config.json
  character(len=:)  , allocatable :: theme         !! palette from config.json
  integer                         :: n, status     !! variable length, status
  logical                         :: exists, found !! file exists, key found

! ==== Instructions

! ---- base directory

  ! FTSK_DIR if set, else a folder in the home directory
  call get_environment_variable('FTSK_DIR', val, n, status)
  if (status .eq. 0 .and. n .gt. 0) then
    base_directory = val
  else
    call get_environment_variable('HOME', val, n, status)
    if (status .eq. 0 .and. n .gt. 0) then
      base_directory = trim(val)//'/.ftsk'
    else
      base_directory = '.ftsk'
    endif
  endif
  ! defaults used when config.json is missing or incomplete
  task_directory = trim(base_directory)//'/ftsk_user'
  color_scheme = 'ansi'
  theme_name = 'ftsk-pastels'

! ---- optional settings from config.json

  ! each setting is only used if it is valid
  inquire(file=trim(base_directory)//'/config.json', exist=exists)
  if (exists) then
    call config%initialize()
    call config%load(trim(base_directory)//'/config.json')
    if (.not. config%failed()) then
      call config%get('task_directory', path, found)
      if (found) then
        if (f_valid_directory(path)) task_directory = trim(path)
      endif
      call config%get('colors', scheme, found)
      if (found) then
        if (scheme .eq. 'ansi' .or. scheme .eq. 'palette') color_scheme = scheme
      endif
      call config%get('palette', theme, found)
      if (found) then
        if (f_valid_theme(theme)) theme_name = theme
      endif
    endif
    call config%destroy()
  endif

! ---- the theme

  ! colours of the chosen theme
  call s_load_theme(trim(base_directory), trim(theme_name), status)

end subroutine s_load_config


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_save_config(status)

! ==== Description
!! Writes the task directory, the colours and the theme to config.json.

! ==== Declarations
  integer        , intent(out) :: status !! 0 = ok
  type(json_file)              :: config !! config.json

! ==== Instructions
  ! the base directory must exist before config.json can be written
  call s_ensure_dir(trim(base_directory), status)
  if (status .ne. 0) return
  ! all three settings are written, so the file is always complete
  call config%initialize()
  call config%add('task_directory', trim(task_directory))
  call config%add('colors', trim(color_scheme))
  call config%add('palette', trim(theme_name))
  call config%print(trim(base_directory)//'/config.json')
  if (config%failed()) status = 1
  call config%destroy()

end subroutine s_save_config


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_set_task_directory(path, status, persist)

! ==== Description
!! Sets the task directory. It is saved to config.json unless `persist` is false (used by tests).

! ==== Declarations
  character(len=*)  , intent(in)           :: path        !! new task directory
  integer           , intent(out)          :: status      !! 0 = ok
  logical           , intent(in), optional :: persist     !! save to config.json? (default true)
  character(len=512)                       :: old_path    !! directory to go back to on failure
  logical                                  :: save_config !! save to config.json?

! ==== Instructions

! ---- check and create the directory

  ! persist is optional; the default is to save
  save_config = .true.
  if (present(persist)) save_config = persist
  if (len_trim(task_directory) .eq. 0) call s_load_config()
  old_path = task_directory
  ! invalid or uncreatable paths keep the old directory
  if (.not. f_valid_directory(path)) then
    status = 1
    return
  endif
  task_directory = trim(path)
  call s_ensure_dir(trim(task_directory), status)
  if (status .ne. 0) then
    task_directory = old_path
    return
  endif
  if (.not. save_config) return

! ---- remember it in config.json

  call s_save_config(status)
  if (status .ne. 0) task_directory = old_path

end subroutine s_set_task_directory


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_get_task_directory(path)

! ==== Description
!! The directory that holds tasks.json and archive.json.

! ==== Declarations
  character(len=*), intent(out) :: path !! task directory

! ==== Instructions
  path = f_dir()

end subroutine s_get_task_directory


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_set_colors(scheme, status, persist)

! ==== Description
!! Sets the colours of the command line rows: "ansi" (the 16 colours of the terminal, they
!! follow its theme) or "palette" (24-bit pastels, made for dark backgrounds, as in the tui).
!! It is saved to config.json unless `persist` is false (used by tests).

! ==== Declarations
  character(len=*), intent(in)           :: scheme      !! "ansi" or "palette"
  integer         , intent(out)          :: status      !! 0 = ok
  logical         , intent(in), optional :: persist     !! save to config.json? (default true)
  character(len=8)                       :: old_scheme  !! scheme to go back to on failure
  logical                                :: save_config !! save to config.json?

! ==== Instructions
  save_config = .true.
  if (present(persist)) save_config = persist
  if (len_trim(task_directory) .eq. 0) call s_load_config()
  status = 1
  ! only the two known schemes are accepted
  if (scheme .ne. 'ansi' .and. scheme .ne. 'palette') return
  old_scheme = color_scheme
  color_scheme = scheme
  status = 0
  if (.not. save_config) return
  ! a failed save undoes the change
  call s_save_config(status)
  if (status .ne. 0) color_scheme = old_scheme

end subroutine s_set_colors


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_get_colors(scheme)

! ==== Description
!! The colours of the command line rows: "ansi" or "palette".

! ==== Declarations
  character(len=*), intent(out) :: scheme !! the scheme

! ==== Instructions
  if (len_trim(task_directory) .eq. 0) call s_load_config()
  scheme = color_scheme

end subroutine s_get_colors


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_set_theme(name, status, persist)

! ==== Description
!! Makes the theme `name` (an entry in <base>/palettes.json, or a built-in theme) the current
!! one. It is saved to config.json unless `persist` is false (used by tests). If there is no
!! such theme, status is 1 and nothing changes.

! ==== Declarations
  character(len=*) , intent(in)           :: name        !! theme name
  integer          , intent(out)          :: status      !! 0 = ok
  logical          , intent(in), optional :: persist     !! save to config.json? (default true)
  character(len=32)                       :: old_name    !! theme to go back to on failure
  logical                                 :: save_config !! save to config.json?

! ==== Instructions
  save_config = .true.
  if (present(persist)) save_config = persist
  if (len_trim(task_directory) .eq. 0) call s_load_config()
  old_name = theme_name
  ! an unknown theme restores the previous one
  call s_load_theme(trim(base_directory), trim(name), status)
  if (status .ne. 0) then
    call s_load_theme(trim(base_directory), trim(old_name), status)
    status = 1
    return
  endif
  theme_name = trim(name)
  if (.not. save_config) return
  call s_save_config(status)

end subroutine s_set_theme


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_get_theme(name)

! ==== Description
!! The name of the current theme.

! ==== Declarations
  character(len=*), intent(out) :: name !! theme name

! ==== Instructions
  if (len_trim(task_directory) .eq. 0) call s_load_config()
  name = theme_name

end subroutine s_get_theme


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_get_themes(names)

! ==== Description
!! The names of all themes, alphabetical (the first call creates <base>/palettes.json with the
!! built-in themes if it does not exist).

! ==== Declarations
  character(len=64), allocatable, intent(out) :: names(:) !! theme names

! ==== Instructions
  if (len_trim(task_directory) .eq. 0) call s_load_config()
  call s_list_themes(trim(base_directory), names)

end subroutine s_get_themes


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_dir() result(dir)

! ==== Description
!! The task directory, found on first use.

! ==== Declarations
  character(len=:), allocatable :: dir !! task directory

! ==== Instructions
  if (len_trim(task_directory) .eq. 0) call s_load_config()
  dir = trim(task_directory)

end function f_dir


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_filename(archived) result(filename)

! ==== Description
!! tasks.json, or archive.json if `archived` is true, with its directory.

! ==== Declarations
  logical         , intent(in), optional :: archived !! the archive?
  character(len=:), allocatable          :: filename !! path of the file

! ==== Instructions
  filename = f_dir()//'/tasks.json'
  if (present(archived)) then
    if (archived) filename = f_dir()//'/archive.json'
  endif

end function f_filename


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_valid_directory(path) result(ok)

! ==== Description
!! True if the path is a full path (starts with /) with only letters, digits, space and
!! / . _ - so that it is safe inside quotes in a shell command. A relative path would
!! depend on where ftsk is started from.

! ==== Declarations
  character(len=*), intent(in) :: path !! directory
  logical                      :: ok   !! acceptable?
  integer                      :: i, k !! loop index, character code

! ==== Instructions
  ok = len_trim(path) .gt. 0 .and. len_trim(path) .le. 256
  if (.not. ok) return
  ! only absolute paths are accepted
  ok = path(1:1) .eq. '/'
  if (.not. ok) return
  ! only letters, digits, space and . _ - / are allowed
  do i = 1, len_trim(path)
    k = iachar(path(i:i))
    if (.not. ((k .ge. iachar('a') .and. k .le. iachar('z')) .or. &
               (k .ge. iachar('A') .and. k .le. iachar('Z')) .or. &
               (k .ge. iachar('0') .and. k .le. iachar('9')) .or. &
               index('/._- ', path(i:i)) .gt. 0)) then
      ok = .false.
      return
    endif
  enddo

end function f_valid_directory


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_ensure_dir(dir, status)

! ==== Description
!! Creates a directory (and parents) if it does not exist.

! ==== Declarations
  character(len=*), intent(in)  :: dir    !! directory
  integer         , intent(out) :: status !! 0 = ok

! ==== Instructions
  call s_make_dir(trim(dir), status)

end subroutine s_ensure_dir

end module ftsk_fio
