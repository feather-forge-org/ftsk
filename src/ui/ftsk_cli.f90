module ftsk_cli

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | Command line front end. The task logic is in ftsk_tsk, ftsk_lin    |
! | and ftsk_qry; this module reads the arguments and prints.          |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! Command line interface.

  ! load modules
  use :: ftsk_api, only: i4 => ftsk_i4, &
                          c_reset => ftsk_c_reset, c_bold => ftsk_c_bold, c_dim => ftsk_c_dim, &
                          c_red => ftsk_c_red, p_red => ftsk_p_red, c_green => ftsk_c_green, &
                          app_title => ftsk_app_title, about_ftsk => ftsk_about_ftsk, about_author => ftsk_about_author, &
                          about_code => ftsk_about_code, about_licence => ftsk_about_licence, &
                          ftsk_typ_task, ftsk_typ_query, &
                          ftsk_today, ftsk_date2num, ftsk_date2key, ftsk_date2str, ftsk_num2abb, ftsk_lower, &
                          ftsk_read_tasks, ftsk_load_config, ftsk_set_theme, ftsk_get_theme, ftsk_get_themes, &
                          ftsk_set_task_directory, ftsk_get_task_directory, &
                          ftsk_set_colors, ftsk_get_colors, &
                          ftsk_set_field, ftsk_task_line, ftsk_split_key, &
                          ftsk_parse_query, ftsk_query_tasks, ftsk_is_overdue, &
                          ftsk_add_task, ftsk_read_task, ftsk_save_task, ftsk_finish_task, ftsk_delete_task, &
                          ftsk_clear_archive, ftsk_resolve_task, &
                          ftsk_row_header, ftsk_task_row, ftsk_archive_header, ftsk_archive_row, ftsk_isatty
  use, intrinsic :: iso_fortran_env, only: std_i => input_unit, std_o => output_unit, std_e => error_unit

  ! basic options
  implicit none
  private

  ! declare public procedures
  public :: ftsk_run

  ! colour only when writing to a terminal (and NO_COLOR is unset)
  logical, save :: use_color = .false.
  ! the rows use the palette instead of the 16 terminal colours (`ftsk config`)
  logical, save :: use_palette = .false.

contains

! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine ftsk_run()

! ==== Description
!! Entry point: reads the first argument and runs the command it names. The text a command
!! prints starts and ends with an empty line.

! ==== Declarations
  integer                       :: nargs, n, status !! argument count, variable length, status
  character(len=8)              :: scheme           !! colours: ansi or palette
  character(len=:), allocatable :: command          !! first argument, lower case

! ==== Instructions

! ---- directories and colour

  call ftsk_load_config()
  call ftsk_get_colors(scheme)
  use_palette = scheme .eq. 'palette'
  call get_environment_variable('NO_COLOR', length=n, status=status)
  use_color = ftsk_isatty(1) .and. .not. (status .eq. 0 .and. n .gt. 0)

! ---- the command (none: the dashboard)

  nargs = command_argument_count()
  command = ''
  if (nargs .ge. 1) command = ftsk_lower(f_get_arg(1))

! ---- everything else prints an empty line first and last

  write(std_o,'(A)') ''
  call s_dispatch(command, nargs)
  write(std_o,'(A)') ''

end subroutine ftsk_run


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_dispatch(command, nargs)

! ==== Description
!! Runs the command (lower case); an empty command is the dashboard.

! ==== Declarations
  character(len=*), intent(in) :: command !! first argument, lower case
  integer         , intent(in) :: nargs   !! number of arguments

! ==== Instructions
  ! one case per command, with its short flag
  select case (command)
  case ('')
    call s_dashboard()
  case ('help', '-h', '--help')
    call s_print_help()
  case ('new', '-n')
    call s_new(nargs)
  case ('list', '-l')
    call s_list(nargs, .false.)
  ! "archive clear" is a command of its own, any other form lists the archive
  case ('archive', '-a')
    if (nargs .eq. 2) then
      if (ftsk_lower(f_get_arg(2)) .eq. 'clear') then
        call s_archive_clear()
        return
      endif
    endif
    call s_list(nargs, .true.)
  case ('finish', '-f')
    call s_finish(nargs)
  case ('delete', '-d')
    call s_delete(nargs)
  case ('modify', '-m')
    call s_modify(nargs)
  case ('config', '-c')
    call s_config()
  ! anything else is an error followed by the help
  case default
    write(std_e,'(3A)') 'ftsk: unknown command "', command, '".'
    call s_print_help()
  end select

end subroutine s_dispatch


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_dashboard()

! ==== Description
!! Plain "ftsk": counts, then the overdue tasks, the tasks due today and the next few
!! upcoming ones.

! ==== Declarations
  type(ftsk_typ_task) , allocatable :: tasks(:), found(:)             !! open tasks, query result
  type(ftsk_typ_query)              :: query                          !! query
  integer(i4)                       :: today(3), today_number         !! today
  integer                           :: noverdue, ntoday, nupcoming, i !! counts, loop index
  character(len=12)                 :: number                         !! a count as text

! ==== Instructions

! ---- nothing to show

  ! a first start has no tasks, so a hint is shown
  call ftsk_read_tasks(tasks)
  if (size(tasks) .eq. 0) then
    write(std_o,'(A)') 'No open tasks.'
    write(std_o,'(A)') 'Create one:  '//f_cmd('ftsk new')//' Write report pr:3 due:fri tag:work'
    return
  endif
  call ftsk_today(today)
  today_number = ftsk_date2num(today)

! ---- counts for the heading

  noverdue = 0
  ntoday = 0
  ! overdue and due-today tasks are counted
  do i = 1, size(tasks)
    if (ftsk_is_overdue(tasks(i), today_number)) noverdue = noverdue + 1
    if (ftsk_date2key(tasks(i)%date_d) .ne. 0) then
      if (ftsk_date2num(tasks(i)%date_d) .eq. today_number) ntoday = ntoday + 1
    endif
  enddo
  write(number,'(I0)') size(tasks)
  ! heading line: date, open tasks, overdue (red) and due today
  write(std_o,'(A)') f_paint(c_bold)//'ftsk  '//ftsk_num2abb(today_number)//' '//ftsk_date2str(today)// &
                     f_paint(c_reset)//'   open '//trim(number)//'   '//f_count('overdue', noverdue, f_red())// &
                     '   '//f_count('due today', ntoday, '')

! ---- overdue and due today

  query%sort = 'due'
  ! overdue tasks, sorted by date
  if (noverdue .gt. 0) then
    query%due = 'overdue'
    call ftsk_query_tasks(tasks, query, found)
    call s_print_section('OVERDUE', found, today_number)
  endif
  ! tasks due today, sorted by priority
  if (ntoday .gt. 0) then
    query%due = 'today'
    query%sort = 'pr'
    call ftsk_query_tasks(tasks, query, found)
    call s_print_section('DUE TODAY', found, today_number)
  endif

! ---- upcoming: the next five tasks with a due date after today

  query = ftsk_typ_query()
  call ftsk_query_tasks(tasks, query, found)
  nupcoming = 0
  ! the first five tasks after today, in date order
  do i = 1, size(found)
    if (ftsk_date2key(found(i)%date_d) .eq. 0) cycle
    if (ftsk_date2num(found(i)%date_d) .le. today_number) cycle
    if (nupcoming .eq. 0) write(std_o,'(/,A)') 'UPCOMING'
    call s_print_row(found(i), today_number)
    nupcoming = nupcoming + 1
    if (nupcoming .ge. 5) exit
  enddo
  if (noverdue + ntoday + nupcoming .eq. 0) write(std_o,'(/,A)') 'Nothing due or upcoming.'

! ---- reminder of the commands

  write(std_o,'(/,A)') f_cmd('ftsk new')//' TITLE pr:1 due:fri tag:work  |  '//f_cmd('list')//'  |  '// &
                       f_cmd('finish')//' ID  |  '//f_cmd('help')

end subroutine s_dashboard


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_print_section(title, tasks, today_number)

! ==== Description
!! A heading, then one row for every task.

! ==== Declarations
  character(len=*)   , intent(in) :: title        !! heading
  type(ftsk_typ_task), intent(in) :: tasks(:)     !! tasks to show
  integer(i4)        , intent(in) :: today_number !! day number of today
  integer                         :: i            !! loop index

! ==== Instructions
  write(std_o,'(/,A)') title
  ! one row per task
  do i = 1, size(tasks)
    call s_print_row(tasks(i), today_number)
  enddo

end subroutine s_print_section


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_print_row(task, today_number)

! ==== Description
!! Prints one task row (coloured if colour is on).

! ==== Declarations
  type(ftsk_typ_task), intent(in) :: task         !! the task
  integer(i4)        , intent(in) :: today_number !! day number of today

! ==== Instructions
  write(std_o,'(A)') ftsk_task_row(task, today_number, use_color, 0, palette=use_palette)

end subroutine s_print_row


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_count(label, n, style) result(text)

! ==== Description
!! "label n" for the dashboard heading, in the given colour if n is not zero.

! ==== Declarations
  character(len=*) , intent(in)  :: label  !! what is counted
  integer          , intent(in)  :: n      !! the count
  character(len=*) , intent(in)  :: style  !! colour used when n is not zero
  character(len=:) , allocatable :: text   !! the text
  character(len=12)              :: number !! n as text

! ==== Instructions
  write(number,'(I0)') n
  text = label//' '//trim(number)
  ! the count is only coloured if there is something to count
  if (n .gt. 0) text = f_paint(style)//text//f_paint(c_reset)

end function f_count


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_red() result(code)

! ==== Description
!! The red of the current colour scheme: the theme red with palette colours, else terminal red.

! ==== Declarations
  character(len=:), allocatable :: code !! escape sequence

! ==== Instructions
  if (use_palette) then
    code = p_red
  else
    code = c_red
  endif

end function f_red


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_paint(code) result(text)

! ==== Description
!! The escape sequence if colour is on, otherwise nothing.

! ==== Declarations
  character(len=*), intent(in)  :: code !! escape sequence
  character(len=:), allocatable :: text !! sequence or nothing

! ==== Instructions
  if (use_color) then
    text = code
  else
    text = ''
  endif

end function f_paint


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_cmd(text) result(out)

! ==== Description
!! A command in an example, such as "ftsk new", in bold green if colour is on.

! ==== Declarations
  character(len=*), intent(in)  :: text !! the command
  character(len=:), allocatable :: out  !! command with colour codes

! ==== Instructions
  out = f_paint(c_bold//c_green)//text//f_paint(c_reset)

end function f_cmd


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_new(nargs)

! ==== Description
!! ftsk new LINE: creates a task and shows it as it was stored.

! ==== Declarations
  integer            , intent(in) :: nargs  !! number of arguments
  type(ftsk_typ_task)             :: task   !! the new task
  integer(i4)                     :: id     !! its id
  integer                         :: status !! 0 = ok
  character(len=256)              :: msg    !! reason if not ok

! ==== Instructions

! ---- usage

  if (nargs .lt. 2) then
    write(std_e,'(A)') 'Usage: ftsk new NAME [pr:1-3] [sc:1-3] [due:DATE] [tim:HHMM] [prog:0-99] [tag:NAME] [re:EVERY] [note:TEXT]'
    write(std_e,'(A)') 'Example: ftsk new Write report pr:3 due:fri tag:work'
    return
  endif

! ---- create and show it (so that a date such as due:fri is shown as the date it became)

  ! everything after "new" is the task line
  call ftsk_add_task(f_join_arguments(2, nargs), id, status, msg)
  if (status .ne. 0) then
    write(std_e,'(2A)') 'ftsk: ', trim(msg)
    return
  endif
  call ftsk_read_task(id, task)
  write(std_o,'(A,I0,2A)') 'Created task ', id, ': ', ftsk_task_line(task)

end subroutine s_new


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_list(nargs, archived)

! ==== Description
!! ftsk list [QUERY] and ftsk archive [QUERY]: prints the matching tasks.

! ==== Declarations
  integer             , intent(in)  :: nargs                  !! number of arguments
  logical             , intent(in)  :: archived               !! list the archive?
  type(ftsk_typ_task) , allocatable :: tasks(:), found(:)     !! all tasks, matching tasks
  type(ftsk_typ_query)              :: query                  !! the query
  character(len=256)                :: msg                    !! reason if the query is wrong
  character(len=:)    , allocatable :: line                   !! query words
  integer(i4)                       :: today(3), today_number !! today
  integer                           :: status, i              !! status, loop index

! ==== Instructions

! ---- read the query

  line = ''
  if (nargs .ge. 2) line = f_join_arguments(2, nargs)
  call ftsk_parse_query(line, query, status, msg)
  if (status .ne. 0) then
    write(std_e,'(2A)') 'ftsk: ', trim(msg)
    return
  endif
  ! archive: stored order, shown newest first
  if (archived) query%sort = 'none'            ! archive: stored order, shown newest first

! ---- find the tasks

  ! filter and sort with the query
  call ftsk_read_tasks(tasks, archived)
  call ftsk_query_tasks(tasks, query, found)
  if (size(found) .eq. 0) then
    if (size(tasks) .eq. 0) then
      write(std_o,'(A)') 'No tasks.'
    else
      write(std_o,'(A)') 'No matching tasks.'
    endif
    return
  endif

! ---- print them

  call ftsk_today(today)
  today_number = ftsk_date2num(today)
  ! archived tasks are printed from the newest, open ones in query order
  if (archived) then
    write(std_o,'(A)') f_paint(c_dim)//ftsk_archive_header()//f_paint(c_reset)
    do i = size(found), 1, -1
      write(std_o,'(A)') ftsk_archive_row(found(i), use_color, palette=use_palette)
    enddo
  else
    write(std_o,'(A)') f_paint(c_bold)//ftsk_row_header()//f_paint(c_reset)
    do i = 1, size(found)
      call s_print_row(found(i), today_number)
    enddo
  endif

end subroutine s_list


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_archive_clear()

! ==== Description
!! ftsk archive clear: deletes all finished tasks after a yes/no question (no undo).

! ==== Declarations
  type(ftsk_typ_task), allocatable :: done(:) !! archived tasks
  character(len=16)                :: answer  !! the reply
  integer                          :: n, ios  !! tasks deleted, read status

! ==== Instructions
  call ftsk_read_tasks(done, archived=.true.)
  if (size(done) .eq. 0) then
    write(std_o,'(A)') 'The archive is empty.'
    return
  endif
  ! a confirmation is needed, as this cannot be undone
  write(std_o,'(A,I0,A)', advance='no') 'Delete ', size(done), ' archived tasks for good? [y/N] '
  read(std_i,'(A)', iostat=ios) answer
  if (ios .ne. 0) return
  if (ftsk_lower(trim(adjustl(answer))) .ne. 'y') then
    write(std_o,'(A)') 'Nothing deleted.'
    return
  endif
  call ftsk_clear_archive(n)
  write(std_o,'(A,I0,A)') 'Deleted ', n, ' archived tasks.'

end subroutine s_archive_clear


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_finish(nargs)

! ==== Description
!! ftsk finish REF: finishes a task, which is moved to the archive. A repeating task comes back.

! ==== Declarations
  integer            , intent(in) :: nargs       !! number of arguments
  type(ftsk_typ_task)             :: task, next  !! the task, its next occurrence
  integer(i4)                     :: id, next_id !! ids

! ==== Instructions
  if (nargs .lt. 2) then
    write(std_e,'(A)') 'Usage: ftsk finish TASK_NAME_OR_ID'
    return
  endif
  ! the argument is a task id or name
  call s_find_task(f_join_arguments(2, nargs), id)
  if (id .eq. 0) return
  call ftsk_read_task(id, task)
  call ftsk_finish_task(id, next_id)
  write(std_o,'(A,I0,2A)') 'Finished task ', id, ': ', trim(task%name)//'  (moved to the archive)'
  ! a repeating task creates its next occurrence
  if (next_id .gt. 0) then
    call ftsk_read_task(next_id, next)
    write(std_o,'(A,I0,2A)') 'Repeats as task ', next_id, ': ', ftsk_task_line(next)
  endif

end subroutine s_finish


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_delete(nargs)

! ==== Description
!! ftsk delete REF: deletes a task without archiving it.

! ==== Declarations
  integer            , intent(in) :: nargs !! number of arguments
  type(ftsk_typ_task)             :: task  !! the task
  integer(i4)                     :: id    !! its id

! ==== Instructions
  if (nargs .lt. 2) then
    write(std_e,'(A)') 'Usage: ftsk delete TASK_NAME_OR_ID'
    return
  endif
  ! the argument is a task id or name
  call s_find_task(f_join_arguments(2, nargs), id)
  if (id .eq. 0) return
  call ftsk_read_task(id, task)
  call ftsk_delete_task(id)
  write(std_o,'(A,I0,2A)') 'Deleted task ', id, ': ', trim(task%name)

end subroutine s_delete


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_find_task(reference, id)

! ==== Description
!! Looks a task up by id or name and reports a problem; id = 0 if there is no single match.

! ==== Declarations
  character(len=*), intent(in)  :: reference !! id or name
  integer(i4)     , intent(out) :: id        !! id found
  integer                       :: status    !! 0 found, 1 not found, 2 ambiguous

! ==== Instructions
  call ftsk_resolve_task(reference, id, status)
  ! unknown and ambiguous references are reported
  select case (status)
  case (1)
    write(std_e,'(2A)') 'ftsk: task not found: ', trim(reference)
  case (2)
    write(std_e,'(2A)') 'ftsk: more than one task matches: ', trim(reference)
  end select

end subroutine s_find_task


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_modify(nargs)

! ==== Description
!! ftsk modify REF FIELD:VAL [FIELD:VAL ...] (FIELD=VAL and the short forms +tag @date :pr
!! %prog work too), or the older form
!! ftsk modify REF FIELD [VAL]. Nothing is saved unless every value is valid.

! ==== Declarations
  integer            , intent(in)  :: nargs                 !! number of arguments
  type(ftsk_typ_task)              :: task, next            !! the task, its next occurrence
  integer(i4)                      :: id, next_id           !! ids
  character(len=:)   , allocatable :: arg, field, val, tags !! an argument, field name, new value, tags
  character(len=1024)              :: input_text            !! value typed at the prompt
  character(len=1024)              :: key, text             !! keyword and text of one argument
  integer                          :: i, sep, status, ios   !! loop index, separator position, status

! ==== Instructions

! ---- usage

  if (nargs .lt. 3) then
    write(std_e,'(A)') 'Usage: ftsk modify REF FIELD:VAL [FIELD:VAL ...]'
    write(std_e,'(A)') 'Fields: task, pr, sc, due, tim, prog, re, tag, note, complete, created, finished'
    write(std_e,'(A)') 'Example: ftsk modify 3 pr:2 due:fri prog:40'
    return
  endif
  ! the task to change, read from the file
  call s_find_task(f_get_arg(2), id)
  if (id .eq. 0) return
  call ftsk_read_task(id, task)

! ---- FIELD:VAL pairs, FIELD=VAL pairs and short forms (a first argument that is one of those)
!      or the older FIELD [VAL]

  arg = f_get_arg(3)
  call ftsk_split_key(arg, key, text)
  ! new form: every argument is a FIELD:VAL pair
  if (len_trim(key) .gt. 0 .or. scan(arg, ':=') .gt. 1) then
    ! tags are collected over all pairs
    tags = ''
    do i = 3, nargs
      arg = f_get_arg(i)
      call ftsk_split_key(arg, key, text)
      if (len_trim(key) .eq. 0) then
        ! FIELD=VAL; field names contain neither character, so the first one splits
        sep = scan(arg, ':=')
        if (sep .lt. 2) then
          write(std_e,'(3A)') 'ftsk: expected FIELD:VAL, got "', arg, '".'
          return
        endif
        key = arg(1:sep-1)
        text = arg(sep+1:)
      endif
      ! tags are collected, so that +a +b (or tag:a tag:b) sets both
      if (trim(key) .eq. 'tag') then
        tags = tags//','//trim(text)
        cycle
      endif
      call ftsk_set_field(task, trim(key), trim(text), status)
      if (status .ne. 0) then
        write(std_e,'(3A)') 'ftsk: invalid value for "', trim(key), '".'
        return
      endif
    enddo
    if (len(tags) .gt. 0) then
      ! all collected tags are set at once
      call ftsk_set_field(task, 'tag', tags(2:), status)
      if (status .ne. 0) then
        write(std_e,'(A)') 'ftsk: invalid value for "tag".'
        return
      endif
    endif
  else
    ! older form: FIELD and then the value, asked for if missing
    field = arg
    if (nargs .ge. 4) then
      val = f_join_arguments(4, nargs)
    else
      write(std_o,'(2A)', advance='no') 'New value for ', field//': '
      read(std_i,'(A)', iostat=ios) input_text
      if (ios .ne. 0) return
      val = trim(input_text)
    endif
    call ftsk_set_field(task, field, val, status)
    if (status .ne. 0) then
      write(std_e,'(3A)') 'ftsk: invalid value for "', field, '".'
      return
    endif
  endif

! ---- save and report

  ! finishing a task moves it to the archive
  call ftsk_save_task(task, next_id)
  if (task%complete) then
    write(std_o,'(A,I0,2A)') 'Finished task ', id, ': ', trim(task%name)//'  (moved to the archive)'
    if (next_id .gt. 0) then
      call ftsk_read_task(next_id, next)
      write(std_o,'(A,I0,2A)') 'Repeats as task ', next_id, ': ', ftsk_task_line(next)
    endif
  else
    write(std_o,'(A,I0,2A)') 'Updated task ', id, ': ', ftsk_task_line(task)
  endif

end subroutine s_modify


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_config()

! ==== Description
!! ftsk config: shows or changes the task directory, the colours and the theme, under the heading "FTSK Configuration".

! ==== Instructions
  ! the menu is shown once
  write(std_o,'(A)') 'FTSK Configuration'
  write(std_o,'(A)') ''
  call s_config_menu()

end subroutine s_config


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_config_menu()

! ==== Description
!! The menu of ftsk config: the current task directory, colours and theme, and the choice to change them.

! ==== Declarations
  character(len=256)              :: path                   !! task directory
  character(len=8)                :: scheme                 !! colours
  character(len=32)               :: theme                  !! theme in use
  character(len=64) , allocatable :: themes(:)              !! names of the themes
  integer                         :: choice, ios, status, i !! menu choice, read status, set status, loop index

! ==== Instructions

! ---- show the menu

  ! current settings and the menu
  call ftsk_get_task_directory(path)
  call ftsk_get_colors(scheme)
  write(std_o,'(2A)') 'Current task directory: ', trim(path)
  call ftsk_get_theme(theme)
  write(std_o,'(A)') 'Current theme: '//trim(f_theme_label(scheme, theme))
  write(std_o,'(A)') '  1. Change task directory'
  write(std_o,'(A)') '  2. Change theme'
  write(std_o,'(A)') '  0. Exit'
  write(std_o,'(A)', advance='no') 'config> '
  read(std_i,*, iostat=ios) choice
  if (ios .ne. 0 .or. choice .eq. 0) return

! ---- change the theme (the terminal colours or one of the themes)

  ! themes: "ansi" first, then every theme of palettes.json
  if (choice .eq. 2) then
    call ftsk_get_themes(themes)
    write(std_o,'(A)') '  1. ansi (the colours of your terminal)'
    do i = 1, size(themes)
      write(std_o,'(I3,2A)') i + 1, '. ', trim(themes(i))
    enddo
    write(std_o,'(A)') 'Theme number (0 cancels):'
    write(std_o,'(A)', advance='no') 'config> '
    read(std_i,*, iostat=ios) choice
    if (ios .ne. 0 .or. choice .eq. 0) return
    if (choice .lt. 1 .or. choice .gt. size(themes) + 1) then
      write(std_e,'(A)') 'ftsk: invalid theme number.'
      return
    endif
    if (choice .eq. 1) then
      call ftsk_set_colors('ansi', status)
      if (status .ne. 0) then
        write(std_e,'(A)') 'ftsk: could not save the colours.'
      else
        write(std_o,'(A)') 'Theme changed to ansi.'
      endif
    else
      call ftsk_set_colors('palette', status)
      if (status .eq. 0) call ftsk_set_theme(trim(themes(choice - 1)), status)
      if (status .ne. 0) then
        write(std_e,'(A)') 'ftsk: could not load that theme.'
      else
        write(std_o,'(2A)') 'Theme changed to ', trim(themes(choice - 1))
      endif
    endif
    return
  endif
  ! only 1 (directory) is left
  if (choice .ne. 1) then
    write(std_e,'(A)') 'ftsk: invalid configuration choice.'
    return
  endif

! ---- change the directory

  write(std_o,'(A)') 'New directory, full path starting with / (letters, digits, space and . _ - only).'
  write(std_o,'(A)') 'An empty line cancels.'
  write(std_o,'(A)', advance='no') 'config> '
  read(std_i,'(A)', iostat=ios) path
  if (ios .ne. 0 .or. len_trim(path) .eq. 0) return
  call ftsk_set_task_directory(trim(path), status)
  if (status .ne. 0) then
    write(std_e,'(A)') 'ftsk: could not set the task directory (it must be a full path starting with /).'
  else
    write(std_o,'(2A)') 'Task directory changed to ', trim(path)
    write(std_o,'(A)') 'Existing task files are not moved automatically.'
  endif

end subroutine s_config_menu


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_theme_label(scheme, theme) result(label)

! ==== Description
!! The name of the theme in use for the menu: "ansi" when the terminal colours are used,
!! otherwise the name of the palette theme.

! ==== Declarations
  character(len=*) , intent(in) :: scheme !! colours (ansi or palette)
  character(len=*) , intent(in) :: theme  !! name of the palette theme
  character(len=32)             :: label  !! text for the menu

! ==== Instructions
  ! the terminal colours have no theme name
  if (trim(scheme) .eq. 'ansi') then
    label = 'ansi'
  else
    label = theme
  endif

end function f_theme_label


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_get_arg(i) result(arg)

! ==== Description
!! Command line argument number i.

! ==== Declarations
  integer         , intent(in)  :: i   !! argument number
  character(len=:), allocatable :: arg !! the argument
  integer                       :: n   !! its length

! ==== Instructions
  ! the argument is read at its exact length
  call get_command_argument(i, length=n)
  allocate(character(len=n) :: arg)
  if (n .gt. 0) call get_command_argument(i, arg)

end function f_get_arg


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_join_arguments(first, last) result(val)

! ==== Description
!! Arguments first..last joined with single spaces.

! ==== Declarations
  integer         , intent(in)  :: first, last !! range of arguments
  character(len=:), allocatable :: val         !! the joined text
  integer                       :: i           !! loop index

! ==== Instructions
  val = ''
  ! arguments are joined with single spaces
  do i = first, last
    if (i .gt. first) val = val//' '
    val = val//f_get_arg(i)
  enddo

end function f_join_arguments


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_print_help()

! ==== Description
!! Prints the help text.

! ==== Instructions
  ! ---- heading in a box (the empty line before it is printed by ftsk_run)
  write(std_o,'(A)') '+'//repeat('-', len(app_title) + 2)//'+'
  write(std_o,'(A)') '| '//app_title//' |'
  write(std_o,'(A)') '+'//repeat('-', len(app_title) + 2)//'+'
  write(std_o,'(A)') ''

  ! ---- commands
  write(std_o,'(A)') 'COMMANDS'
  write(std_o,'(A)') '  ftsk                          Dashboard: overdue, due today, upcoming'
  write(std_o,'(A)') '  ftsk new LINE                 Create a task                        (-n)'
  write(std_o,'(A)') '  ftsk list [QUERY]             List open tasks                      (-l)'
  write(std_o,'(A)') '  ftsk finish REF               Finish a task and archive it         (-f)'
  write(std_o,'(A)') '  ftsk delete REF               Delete a task without archiving      (-d)'
  write(std_o,'(A)') '  ftsk modify REF KEY:VAL ...   Change one or more fields            (-m)'
  write(std_o,'(A)') '  ftsk archive [QUERY]          List finished tasks, newest first    (-a)'
  write(std_o,'(A)') '  ftsk archive clear            Delete all finished tasks for good'
  write(std_o,'(A)') '  ftsk config                   Task directory and theme             (-c)'
  write(std_o,'(A)') '  ftsk help                     Show this text                       (-h)'
  write(std_o,'(A)') ''
  write(std_o,'(A)') '  The flag in brackets at the end of a line is a short form of the command (ftsk -n ...).'
  write(std_o,'(A)') '  REF is a task id, a task name, or the start of a unique task name.'
  write(std_o,'(A)') ''

  ! ---- task line
  write(std_o,'(A)') 'TASK LINE'
  write(std_o,'(A)') '  A task line is used by new and by the new and modify prompts in the TUI.'
  write(std_o,'(A)') '  Plain words are the task name. These keywords set the other fields:'
  write(std_o,'(A)') ''
  write(std_o,'(A)') '    pr:1       :1      priority, 1 to 3 (1 = highest); pr:0 clears it'
  write(std_o,'(A)') '    sc:3               expected effort, 1 (small) to 3 (large); none = small'
  write(std_o,'(A)') '    due:fri    @fri    due date: today, tomorrow, a weekday (the next one),'
  write(std_o,'(A)') '                       +3d, +2w, +1m, 2026-12-31, or none'
  write(std_o,'(A)') '    tim:1400   _1400   time of day, four digits (0000-2359); needs a due date'
  write(std_o,'(A)') '    prog:40    %40     progress in percent, 0 to 99'
  write(std_o,'(A)') '    tag:work   +work   a tag; repeat it or write tag:work,home'
  write(std_o,'(A)') '    re:2d              every 1d, 2d, 1w, 2w, 1m, 3m, 1y ... or none'
  write(std_o,'(A)') '    note:TEXT          a note; it takes the rest of the line, so it goes last'
  write(std_o,'(A)') ''
  write(std_o,'(A)') '  The short forms (second column) and the long forms mean the same. Do not start'
  write(std_o,'(A)') '  a word of the name with + @ _ : or % if it could be read as one of them.'
  write(std_o,'(A)') ''
  write(std_o,'(A)') '  Examples'
  write(std_o,'(A)') '    '//f_cmd('ftsk new')//' Write report pr:3 due:fri tag:work'
  write(std_o,'(A)') '    '//f_cmd('ftsk new')//' Get birb food due:tomorrow tag:home'
  write(std_o,'(A)') '    '//f_cmd('ftsk new')//' "Exercise (rowing) due:today re:2d tag:health tag:home"'
  write(std_o,'(A)') '    '//f_cmd('ftsk new')//' Fix PR404 pr:2 prog:30 tag:code'
  write(std_o,'(A)') '    '//f_cmd('ftsk new')//' Team meeting @fri _1400 tag:work'
  write(std_o,'(A)') '    '//f_cmd('ftsk new')//' Fix PR404 :2 %30 +code            same, with short forms'
  write(std_o,'(A)') ''
  write(std_o,'(A)') '  Put the line in quotes if it has characters your shell treats specially,'
  write(std_o,'(A)') '  such as ( ) & ; or *.'
  write(std_o,'(A)') ''

  ! ---- modify
  write(std_o,'(A)') 'MODIFY'
  write(std_o,'(A)') '  Takes the same keywords as a task line, plus task: complete: created: finished:'
  write(std_o,'(A)') '    '//f_cmd('ftsk modify')//' 3 pr:2 due:mon'
  write(std_o,'(A)') '    '//f_cmd('ftsk modify')//' Write prog:60 tag:work,deep'
  write(std_o,'(A)') '    '//f_cmd('ftsk modify')//' 3 complete:yes          same as: '//f_cmd('ftsk finish')//' 3'
  write(std_o,'(A)') ''

  ! ---- list
  write(std_o,'(A)') 'LIST'
  write(std_o,'(A)') '  The words below filter and sort the output of list and archive.'
  write(std_o,'(A)') '    tag:work    pr:1    due:today|week|overdue|none|DATE    re:any|none|1w    overdue    report'
  write(std_o,'(A)') '    +work       :1      @today|@week|@overdue|@none|@DATE'
  write(std_o,'(A)') '    sort:due (default) | pr | tag | score'
  write(std_o,'(A)') '  Words that are not keywords are searched in the name and note.'
  write(std_o,'(A)') ''
  write(std_o,'(A)') '  Examples'
  write(std_o,'(A)') '    '//f_cmd('ftsk list')//' tag:work sort:pr'
  write(std_o,'(A)') '    '//f_cmd('ftsk list')//' overdue'
  write(std_o,'(A)') '    '//f_cmd('ftsk list')//' due:week report'
  write(std_o,'(A)') '    '//f_cmd('ftsk list')//' due:2026-12-24        DATE: 2026-12-24, tomorrow, fri, +3d ...'
  write(std_o,'(A)') ''
  write(std_o,'(A)') 'The column headings (ID PR SC DUE TIM PROG RE TAG TASK) are the keywords above.'
  write(std_o,'(A)') ''

  ! ---- info
  write(std_o,'(A)') 'INFO'
  write(std_o,'(A)') '  About:   '//about_ftsk
  write(std_o,'(A)') '  Author:  '//about_author
  write(std_o,'(A)') '  Code:    '//about_code
  write(std_o,'(A)') '  Licence: '//about_licence

end subroutine s_print_help

end module ftsk_cli
