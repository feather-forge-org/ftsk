module ftsk_fmt

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | One-line display of a task, shared by the command line (list,      |
! | dashboard, archive) and the tui. Columns: ID PR SC DUE TIM PROG RE |
! | TAG TASK. The headings are also the keywords of a task line. Rows  |
! | can be coloured with the 16 terminal colours or with the palette;  |
! | colours are only added on request, so output for files and pipes   |
! | stays plain. Also tells whether output goes to a terminal.         |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! Task rows.

  ! load modules
  use :: ftsk_ini, only: i4
  use :: ftsk_con, only: c_reset, c_bold, c_dim, c_yellow, c_magenta, c_cyan, &
                          p_dim, p_red, p_yellow, p_cyan
  use :: ftsk_typ, only: ftsk_typ_task
  use :: ftsk_dat, only: f_date2num, f_date2key, f_date2str, f_num2abb, f_time2str
  use :: ftsk_lin, only: f_tag_text

  ! basic options
  implicit none
  private

  ! declare public procedures
  public :: f_row_header, f_task_row, f_due_label
  public :: f_archive_header, f_archive_row

  ! the fixed columns (id to tag, with their separators) take this many characters
  integer, parameter :: head_width = 56

contains

! ==================================================================== !
! -------------------------------------------------------------------- !
function f_row_header() result(header)

! ==== Description
!! Column headings of `f_task_row`.

! ==== Declarations
  character(len=:), allocatable :: header !! the headings

! ==== Instructions
  ! the column headings match f_task_row
  header = '  ID  PR  SC  DUE         TIM   PROG  RE    TAG         TASK'

end function f_row_header


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_due_label(task, today_number) result(label)

! ==== Description
!! Due date in words: today, tomorrow, a weekday within the next week, "3d late",
!! otherwise YYYY-MM-DD. A dash if there is no due date.

! ==== Declarations
  type(ftsk_typ_task), intent(in) :: task         !! the task
  integer(i4)        , intent(in) :: today_number !! day number of today
  character(len=10)               :: label        !! the label
  integer                         :: days         !! days until due (negative = overdue)

! ==== Instructions
  ! unset dates show a dash; near dates show words or the weekday
  label = '-'
  if (f_date2key(task%date_d) .eq. 0) return
  days = f_date2num(task%date_d) - today_number
  if (days .lt. 0) then
    write(label,'(I0,"d late")') -days
  elseif (days .eq. 0) then
    label = 'today'
  elseif (days .eq. 1) then
    label = 'tomorrow'
  elseif (days .le. 6) then
    label = f_num2abb(f_date2num(task%date_d))
  else
    label = f_date2str(task%date_d)
  endif

end function f_due_label


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_task_row(task, today_number, color, width, base, palette) result(row)

! ==== Description
!! One line in the column layout of `f_row_header`. The first 56 characters are the fixed
!! columns, so the name always starts at the same place. With `color`: priority 1
!! magenta, 2 yellow, 3 none; overdue bold magenta, today magenta, tomorrow
!! and the day after yellow, any other due date none; tags cyan. Progress (percent) and
!! repeat have no colour.
!! With `width` the row is cut or padded to exactly that many visible characters (the
!! escape sequences are not counted); 0 means no limit.
!! With `palette` the colours come from the palette in ftsk_con (coral red instead of
!! magenta, and so on) instead of the 16 terminal colours. With `base` (the tui) every cell
!! returns to `base`, the text and background colour of the row, instead of the terminal default.

! ==== Declarations
  type(ftsk_typ_task), intent(in)           :: task                                 !! the task
  integer(i4)        , intent(in)           :: today_number                         !! day number of today
  logical            , intent(in)           :: color                                !! add colours?
  integer            , intent(in)           :: width                                !! visible width (0 = no limit)
  character(len=*)   , intent(in), optional :: base                                 !! colours of the row (what a cell returns to)
  logical            , intent(in), optional :: palette                              !! use the palette instead of the 16 colours?
  character(len=:)   , allocatable          :: row                                  !! the row
  character(len=:)   , allocatable          :: name                                 !! name, cut to the room left
  character(len=:)   , allocatable          :: plain                                !! row without colours
  character(len=4)                          :: idc                                  !! id column
  character(len=4)                          :: prog                                 !! progress column (percentage)
  character(len=2)                          :: pri, sco                             !! priority and scope columns
  character(len=10)                         :: due, tagcol                          !! due and tag columns
  character(len=4)                          :: rep, tim                             !! repeat and time columns
  character(len=:)   , allocatable          :: due_style, pri_style                 !! colours of the due and priority cells
  character(len=:)   , allocatable          :: st_dim, st_hot, st_warn, st_tag, rst !! colours: dim, important, warning, tag; reset
  integer                                   :: days, room                           !! days until due, room left for the name

! ==== Instructions

! ---- cell texts (fixed lengths keep the columns aligned)

  ! cell texts have fixed widths so that the columns align
  write(idc,'(I4)') task%id
  pri = ''
  if (task%priority .gt. 0) write(pri,'(I0)') task%priority
  sco = ''
  if (task%scope .gt. 0) write(sco,'(I0)') task%scope
  due = f_due_label(task, today_number)
  prog = ''
  if (task%progress .gt. 0 .and. task%progress .lt. 100) write(prog,'(I3,"%")') task%progress
  rep = task%repeat(1:4)
  tim = f_time2str(task%time)
  tagcol = f_tag_text(task, 10)
  name = trim(task%name)

! ---- narrow: no colours, cut to the width

  ! narrow rows get no colours and are cut to the width
  plain = idc//'  '//pri//'  '//sco//'  '//due//'  '//tim//'  '//prog//'  '//rep//'  '//tagcol//'  '//name
  if (width .gt. 0 .and. width .le. head_width) then
    row = plain(1:width)
    return
  endif

! ---- colours (the 16 colours of the terminal, or the palette)

  ! terminal colours by default, the palette if asked for
  st_dim = c_dim
  st_hot = c_magenta
  st_warn = c_yellow
  st_tag = c_cyan
  rst = c_reset
  if (present(palette)) then
    if (palette) then
      st_dim = p_dim
      st_hot = p_red
      st_warn = p_yellow
      st_tag = p_cyan
    endif
  endif
  ! base is the style to return to after a cell
  if (present(base)) rst = c_reset//base

! ---- colours of the cells that depend on the task

  ! priority 1 and 2 are highlighted
  pri_style = st_dim
  select case (task%priority)
  case (1); pri_style = st_hot
  case (2); pri_style = st_warn
  case (3); pri_style = ''
  end select
  ! due date: late is bold, today hot, the next two days warn
  due_style = st_dim
  if (f_date2key(task%date_d) .ne. 0) then
    days = f_date2num(task%date_d) - today_number
    if (days .lt. 0) then
      due_style = c_bold//st_hot
    elseif (days .eq. 0) then
      due_style = st_hot
    elseif (days .le. 2) then
      due_style = st_warn
    else
      due_style = ''
    endif
  endif

! ---- name: cut to the room that is left, padded to fill the width

  ! the name takes the room that is left
  if (width .gt. 0) then
    room = width - head_width
    if (len(name) .gt. room) name = name(1:room)
  endif

! ---- put the row together

  ! join the cells
  row = f_cell(color, st_dim, idc, rst)//'  '//f_cell(color, pri_style, pri, rst)//'  '//sco//'  '// &
        f_cell(color, due_style, due, rst)//'  '//tim//'  '//f_cell(color, '', prog, rst)//'  '// &
        f_cell(color, '', rep, rst)//'  '//f_cell(color, st_tag, tagcol, rst)//'  '
  row = row//name
  if (width .gt. 0) row = row//repeat(' ', room - len(name))

end function f_task_row


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_archive_header() result(header)

! ==== Description
!! Column headings of `f_archive_row`.

! ==== Declarations
  character(len=:), allocatable :: header !! the headings

! ==== Instructions
  header = '  ID  FINISHED    TAG         TASK'

end function f_archive_header


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_archive_row(task, color, width, base, palette) result(row)

! ==== Description
!! One line for a finished task: id, finish date (plain), tags, name. With `width` the row is cut or
!! padded to exactly that many visible characters (0 or absent: no limit). `palette` and `base`
!! work as in f_task_row.

! ==== Declarations
  type(ftsk_typ_task), intent(in)           :: task                      !! the task
  logical            , intent(in)           :: color                     !! add colours?
  integer            , intent(in), optional :: width                     !! visible width (absent or 0 = no limit)
  character(len=*)   , intent(in), optional :: base                      !! colours of the row (what a cell returns to)
  logical            , intent(in), optional :: palette                   !! use the palette instead of the 16 colours?
  character(len=:)   , allocatable          :: row                       !! the row
  character(len=:)   , allocatable          :: name, rst, st_dim, st_tag !! name; reset; colours
  character(len=4)                          :: idc                       !! id column
  character(len=10)                         :: fin, tagcol               !! finished and tag columns (fixed length: left-aligned)
  integer                                   :: room                      !! room for the name (the fixed columns take 30)

! ==== Instructions
  ! the cells of an archived task
  write(idc,'(I4)') task%id
  fin = f_date2str(task%date_f)
  tagcol = f_tag_text(task, 10)
  name = trim(task%name)
  ! colours as in f_task_row
  st_dim = c_dim
  st_tag = c_cyan
  rst = c_reset
  if (present(palette)) then
    if (palette) then
      st_dim = p_dim
      st_tag = p_cyan
    endif
  endif
  if (present(base)) rst = c_reset//base
  ! cut and pad the name to the width
  if (present(width)) then
    if (width .gt. 0) then
      room = max(width - 30, 0)
      if (len(name) .gt. room) name = name(1:room)
      name = name//repeat(' ', room - len(name))
    endif
  endif
  ! join the cells
  row = f_cell(color, st_dim, idc, rst)//'  '//fin//'  '// &
        f_cell(color, st_tag, tagcol, rst)//'  '//name

end function f_archive_row


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_cell(color, style, text, reset) result(out)

! ==== Description
!! The text in the given style followed by `reset`, or unchanged if colours are off or there
!! is no style.

! ==== Declarations
  logical         , intent(in)  :: color !! colours on?
  character(len=*), intent(in)  :: style !! escape sequence
  character(len=*), intent(in)  :: text  !! the text
  character(len=*), intent(in)  :: reset !! what ends the style (the reset, then the base colours)
  character(len=:), allocatable :: out   !! styled text

! ==== Instructions
  ! colour only if asked for
  if (color .and. len(style) .gt. 0) then
    out = style//text//reset
  else
    out = text
  endif

end function f_cell

end module ftsk_fmt
