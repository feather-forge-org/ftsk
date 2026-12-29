module ftsk_qry

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | Queries: filter tasks by tag, priority, due date or text, and sort |
! | them by due date, priority, tag or score.                          |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! Filtering and sorting.

  ! load modules
  use :: ftsk_ini, only: i4
  use :: ftsk_typ, only: ftsk_typ_task, ftsk_typ_query
  use :: ftsk_dat, only: f_date2num, f_date2key, f_lower, s_today, s_str2date
  use :: ftsk_lin, only: s_next_word, s_split_key, s_parse_int, f_has_tag

  ! basic options
  implicit none
  private

  ! declare public procedures
  public :: s_parse_query, s_query_tasks
  public :: f_is_overdue, f_task_score

contains

! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_parse_query(line, query, status, msg)

! ==== Description
!! Reads query words (`ftsk list`, `ftsk archive` and the tui's filter), for example:
!!   tag:work sort:pr pr:1 due:today..+1w overdue report
!!   tag:work                      only that tag
!!   pr:1                          only that priority (pr:0 = none set)
!!   due:today|overdue|none       only tasks due then (or just the word overdue)
!!   due:FROM..TO                  only tasks due from one day to another, both included (+1d..+1w, fri..+2w, -3d..today)
!!   due:DATE                      only tasks due on that day (2026-12-24, tomorrow, yesterday, fri, +3d, -3d ...)
!!   re:any|none|1w                only repeating tasks, only tasks that do not repeat, or that repeat
!!   sort:due|pr|tag|score         order (default due: overdue first, undated last)
!!   any other word                must occur in the name or note

! ==== Declarations
  character(len=*)                 , intent(in)  :: line       !! query words
  type(ftsk_typ_query)             , intent(out) :: query      !! the query
  integer                          , intent(out) :: status     !! 0 = ok
  character(len=*)                 , intent(out) :: msg        !! reason if not ok
  character(len=len(line))                       :: word, val  !! current word and its text
  character(len=max(len(line), 16))              :: key        !! its keyword (long spelling, can be longer than a short word)
  character(len=:)                 , allocatable :: text       !! search text collected so far
  integer(i4)                                    :: number     !! parsed number
  integer(i4)                                    :: date_end(3) !! last day of a range
  integer                                        :: k          !! position of the range dots
  integer(i4)                                    :: date(3)    !! parsed day
  integer                                        :: pos, start !! position in the line, start of word

! ==== Instructions
  ! start with no filter
  status = 0
  msg = ''
  text = ''
  pos = 1
  do
    ! go through the words of the line
    call s_next_word(line, pos, word, start)
    if (len_trim(word) .eq. 0) exit
    ! words with a keyword (key:val or a short form) become filters, all others search text
    call s_split_key(word, key, val)
    select case (trim(key))

    ! filters
    ! ---- filters
    case ('tag')
      query%tag = trim(val)
    case ('pr', 'priority')
      call s_parse_int(val, 0, 3, number, status)
      if (status .ne. 0) then
        msg = 'pr must be 0 to 3'
        return
      endif
      query%priority = number
    case ('due')
      select case (f_lower(trim(val)))
      case ('today', 'overdue', 'none')
        query%due = f_lower(trim(val))
      case default
        if (index(val, '..') .gt. 0) then
          ! a range FROM..TO: both ends are dates (2026-12-24, tomorrow, fri, +1d, -3d ...), the last day counts too
          k = index(val, '..')
          call s_str2date(trim(val(1:k-1)), date, status)
          if (status .eq. 0) call s_str2date(trim(val(k+2:)), date_end, status)
          if (status .ne. 0 .or. f_date2key(date) .eq. 0 .or. f_date2key(date_end) .eq. 0) then
            status = 1
            msg = 'a range needs a start and an end date (due:+1d..+1w)'
            return
          endif
          if (f_date2num(date_end) .lt. f_date2num(date)) then
            status = 1
            msg = 'the end of the range is before its start'
            return
          endif
          query%due = 'range'
          query%date_d = date
          query%date_e = date_end
        else
          ! any other value must be a day (2026-12-24, tomorrow, yesterday, fri, +3d, -3d ...)
          call s_str2date(trim(val), date, status)
          if (status .ne. 0 .or. f_date2key(date) .eq. 0) then
            status = 1
            msg = 'due must be today, overdue, none, a date (2026-12-24) or a range (+1d..+1w)'
            return
          endif
          query%due = 'date'
          query%date_d = date
        endif
      end select
    case ('re', 'repeat')
      query%repeat = f_lower(trim(val))

    ! order
    ! ---- order
    case ('sort')
      select case (f_lower(trim(val)))
      case ('due', 'overdue')
        query%sort = 'due'
      case ('pr', 'priority')
        query%sort = 'pr'
      case ('tag', 'score')
        query%sort = f_lower(trim(val))
      case default
        status = 1
        msg = 'sort must be due, pr, tag or score'
        return
      end select

    ! search text: any other word; the word overdue is a filter
    ! ---- search text
    case default
      if (f_lower(trim(word)) .eq. 'overdue') then
        query%due = 'overdue'
      else
        if (len(text) .gt. 0) text = text//' '
        text = text//trim(word)
      endif
    end select
  enddo
  ! the search text has to fit into the query
  if (len(text) .gt. len(query%text)) then
    status = 1
    msg = 'search text is too long'
  else
    query%text = text
  endif

end subroutine s_parse_query


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_query_tasks(tasks, query, result)

! ==== Description
!! Keeps the tasks that match the query and puts them in the requested order.

! ==== Declarations
  type(ftsk_typ_task) , intent(in)               :: tasks(:)               !! all tasks
  type(ftsk_typ_query), intent(in)               :: query                  !! filter and order
  type(ftsk_typ_task) , allocatable, intent(out) :: result(:)              !! matching tasks, in order
  integer             , allocatable              :: order(:)               !! positions of the matching tasks
  integer                                        :: i, j, n, current       !! loop indices, count, position
  integer(i4)                                    :: today(3), today_number !! today

! ==== Instructions

! ---- today

  ! today decides what is overdue and what is due soon
  call s_today(today)
  today_number = f_date2num(today)

! ---- filter: order(1:n) holds the positions of the tasks that pass

  ! filter: keep the positions of the tasks that pass
  allocate(order(size(tasks)))
  n = 0
  do i = 1, size(tasks)
    if (f_matches(tasks(i), query, today_number)) then
      n = n + 1
      order(n) = i
    endif
  enddo

! ---- sort: insertion sort on the positions (stable, and moves integers instead of tasks)

  ! sort: insertion sort on the positions
  do i = 2, n
    current = order(i)
    j = i - 1
    do while (j .ge. 1)
      if (.not. f_before(tasks(current), tasks(order(j)), query%sort, today_number)) exit
      order(j+1) = order(j)
      j = j - 1
    enddo
    order(j+1) = current
  enddo

! ---- collect

  ! build the result from the sorted positions
  allocate(result(n))
  do i = 1, n
    result(i) = tasks(order(i))
  enddo

end subroutine s_query_tasks


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_matches(task, query, today_number) result(match)

! ==== Description
!! True if the task passes every filter of the query.

! ==== Declarations
  type(ftsk_typ_task) , intent(in) :: task         !! the task
  type(ftsk_typ_query), intent(in) :: query        !! the filters
  integer(i4)         , intent(in) :: today_number !! day number of today
  logical                          :: match        !! passes?
  integer                          :: days         !! days until due (negative = overdue)
  logical                          :: has_due      !! has a due date?

! ==== Instructions

! ---- tag and priority

  match = .false.
  ! tag and priority filters
  if (len_trim(query%tag) .gt. 0) then
    if (.not. f_has_tag(task, query%tag)) return
  endif
  if (query%priority .ge. 0) then
    if (task%priority .ne. query%priority) return
  endif

! ---- due date

  ! days from today decide the due filters
  has_due = f_date2key(task%date_d) .ne. 0
  days = 0
  if (has_due) days = f_date2num(task%date_d) - today_number
  select case (trim(query%due))
  case ('today')
    if (.not. has_due) return
    if (days .ne. 0) return
  case ('overdue')
    if (.not. has_due) return
    if (days .ge. 0) return
  case ('range')
    ! from the first to the last day of the range, both included
    if (.not. has_due) return
    if (f_date2key(task%date_d) .lt. f_date2key(query%date_d)) return
    if (f_date2key(task%date_d) .gt. f_date2key(query%date_e)) return
  case ('none')
    if (has_due) return
  case ('date')
    if (f_date2key(task%date_d) .ne. f_date2key(query%date_d)) return
  end select

! ---- repeat

  ! repeat filter: any, none or an exact interval
  select case (trim(query%repeat))
  case ('')
    continue
  case ('any')
    if (len_trim(task%repeat) .eq. 0) return
  case ('none')
    if (len_trim(task%repeat) .gt. 0) return
  case default
    if (trim(task%repeat) .ne. trim(query%repeat)) return
  end select

! ---- text

  ! text filter: the search text may be in the name or the note
  if (len_trim(query%text) .gt. 0) then
    if (index(f_lower(trim(task%name)//' '//trim(task%note)), &
              f_lower(trim(query%text))) .eq. 0) return
  endif
  match = .true.

end function f_matches


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_before(a, b, key, today_number) result(first)

! ==== Description
!! True if task a belongs strictly before task b. Each order falls back on a second
!! key, so ties stay readable. The key 'none' keeps the stored order.

! ==== Declarations
  type(ftsk_typ_task), intent(in) :: a, b         !! the two tasks
  character(len=*)   , intent(in) :: key          !! order: due, pr, tag, score or none
  integer(i4)        , intent(in) :: today_number !! day number of today
  logical                         :: first        !! a first?
  character(len=64)               :: ta, tb       !! first tags

! ==== Instructions
  ! the sort key picks the comparison
  select case (trim(key))

  ! ---- stored order
  case ('none')
    first = .false.

  ! ---- priority: 1 first, then soonest due
  case ('pr')
    if (f_pr_rank(a) .ne. f_pr_rank(b)) then
      first = f_pr_rank(a) .lt. f_pr_rank(b)
    else
      first = f_due_rank(a) .lt. f_due_rank(b)
    endif

  ! ---- first tag A-Z, untagged last, then soonest due
  case ('tag')
    ta = f_lower(a%tags(1))
    tb = f_lower(b%tags(1))
    if (len_trim(ta) .eq. 0) ta = char(127)
    if (len_trim(tb) .eq. 0) tb = char(127)
    if (ta .ne. tb) then
      first = ta .lt. tb
    else
      first = f_due_rank(a) .lt. f_due_rank(b)
    endif

  ! ---- score: most pressing first
  case ('score')
    if (f_task_score(a, today_number) .ne. f_task_score(b, today_number)) then
      first = f_task_score(a, today_number) .gt. f_task_score(b, today_number)
    else
      first = f_due_rank(a) .lt. f_due_rank(b)
    endif

  ! ---- due (default): overdue first, undated last, then time of day, then priority
  case default
    if (f_due_rank(a) .ne. f_due_rank(b)) then
      first = f_due_rank(a) .lt. f_due_rank(b)
    elseif (a%time .ne. b%time) then
      ! same day: tasks without a time (-1) come before timed ones, then earlier times
      first = a%time .lt. b%time
    else
      first = f_pr_rank(a) .lt. f_pr_rank(b)
    endif
  end select

end function f_before


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_due_rank(task) result(rank)

! ==== Description
!! Sort key for due dates: undated tasks come after every dated one.

! ==== Declarations
  type(ftsk_typ_task), intent(in) :: task !! the task
  integer(i4)                     :: rank !! sort key

! ==== Instructions
  ! undated tasks rank last
  rank = f_date2key(task%date_d)
  if (rank .eq. 0) rank = huge(1_i4)

end function f_due_rank


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_pr_rank(task) result(rank)

! ==== Description
!! Sort key for priorities: 1 (highest) first, tasks without a priority last.

! ==== Declarations
  type(ftsk_typ_task), intent(in) :: task !! the task
  integer                         :: rank !! sort key

! ==== Instructions
  ! unset priority ranks after 3
  rank = task%priority
  if (rank .eq. 0) rank = 4

end function f_pr_rank


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_is_overdue(task, today_number) result(late)

! ==== Description
!! True if the task has a due date before today.

! ==== Declarations
  type(ftsk_typ_task), intent(in) :: task         !! the task
  integer(i4)        , intent(in) :: today_number !! day number of today
  logical                         :: late         !! overdue?

! ==== Instructions
  late = .false.
  ! an undated task is never late
  if (f_date2key(task%date_d) .eq. 0) return
  late = f_date2num(task%date_d) .lt. today_number

end function f_is_overdue


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_task_score(task, today_number) result(score)

! ==== Description
!! How much a task deserves attention now (higher = sooner), used by sort:score. Priority
!! counts most (1 = highest), then how close or late the due date is, and a started task
!! gets a small boost. Scope (1 small to 3 large, none = small) adds up to 32 points, so a
!! big project of low priority can still score high; progress reduces that: a large task
!! that is 90 percent done counts almost like a small one that has not been started.

! ==== Declarations
  type(ftsk_typ_task), intent(in) :: task         !! the task
  integer(i4)        , intent(in) :: today_number !! day number of today
  integer                         :: score        !! the score
  integer                         :: days         !! days until due (negative = overdue)

! ==== Instructions

! ---- priority and progress

  score = 0
  ! priority gives the base points, started tasks a few more
  if (task%priority .gt. 0) score = 20*(4 - task%priority)
  if (task%progress .gt. 0 .and. task%progress .lt. 100) score = score + 5

! ---- scope, reduced by the progress made (integer arithmetic: 16 points per scope step above 1)

  if (task%scope .gt. 1) then
    score = score + (16*(task%scope - 1)*(100 - task%progress))/100
  endif

! ---- due date

  if (f_date2key(task%date_d) .eq. 0) return
  ! the closer or later the due date, the more points
  days = f_date2num(task%date_d) - today_number
  if (days .lt. 0) then
    score = score + 100 + min(-days, 30)
  elseif (days .eq. 0) then
    score = score + 60
  elseif (days .le. 3) then
    score = score + 40
  elseif (days .le. 7) then
    score = score + 20
  endif

end function f_task_score

end module ftsk_qry
