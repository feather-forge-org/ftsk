module ftsk_tsk

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | Tasks: add, save, finish, delete and look up tasks, keep the       |
! | archive and create the next occurrence of repeating tasks. Works   |
! | on tasks.json and archive.json through ftsk_fio. Nothing in here   |
! | prints; problems are reported through status and msg.              |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! Task operations.

  ! load modules
  use :: ftsk_ini, only: i4
  use :: ftsk_typ, only: ftsk_typ_task
  use :: ftsk_dat, only: f_date2num, f_date2key, f_add_period, f_lower, f_all_digits, &
                          s_today, s_str2period
  use :: ftsk_fio, only: s_read_tasks, s_write_tasks
  use :: ftsk_lin, only: s_apply_line

  ! basic options
  implicit none
  private

  ! declare public procedures
  public :: s_add_task, s_read_task, s_save_task, s_finish_task, s_delete_task
  public :: s_clear_archive, s_delete_archived, s_resolve_task

contains

! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_add_task(line, id, status, msg)

! ==== Description
!! Creates a task from a task line such as: Write report pr:1 due:fri tag:work
!! The task gets the lowest id that no open or archived task has.

! ==== Declarations
  character(len=*)   , intent(in)  :: line             !! task line
  integer(i4)        , intent(out) :: id               !! id of the new task (0 if not created)
  integer            , intent(out) :: status           !! 0 = ok
  character(len=*)   , intent(out) :: msg              !! reason if not ok
  type(ftsk_typ_task)              :: task             !! the new task
  type(ftsk_typ_task), allocatable :: todo(:), done(:) !! open and archived tasks

! ==== Instructions

! ---- read the line

  id = 0
  ! parse the line into the task fields; stop on the first error
  call s_apply_line(line, task, status, msg)
  if (status .ne. 0) return

! ---- add it to the open tasks

  ! both lists are read so that the new id is free in each
  call s_read_tasks(todo)
  call s_read_tasks(done, archived=.true.)
  task%id = f_lowest_free_id(todo, done)
  ! the creation date is today
  call s_today(task%date_i)
  ! append to the open tasks and save
  todo = [todo, task]
  call s_write_tasks(todo)
  id = task%id

end subroutine s_add_task


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_read_task(id, task)

! ==== Description
!! Reads one open task. `task%id` is 0 if there is no such task.

! ==== Declarations
  integer(i4)        , intent(in)  :: id      !! id to look for
  type(ftsk_typ_task), intent(out) :: task    !! the task
  type(ftsk_typ_task), allocatable :: todo(:) !! open tasks
  integer                          :: k       !! position of the task

! ==== Instructions
  ! the open task with this id, or an empty task if there is none
  call s_read_tasks(todo)
  k = f_position(todo, id)
  if (k .gt. 0) task = todo(k)

end subroutine s_read_task


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_save_task(task, next_id)

! ==== Description
!! Saves a changed task. A finished task is moved to the archive instead (no undo). If it
!! repeats, the next occurrence is created and its id returned in `next_id` (0 otherwise).

! ==== Declarations
  type(ftsk_typ_task), intent(inout)         :: task             !! the task (id says which one)
  integer(i4)        , intent(out), optional :: next_id          !! id of the next occurrence
  type(ftsk_typ_task), allocatable           :: todo(:), done(:) !! open and archived tasks
  type(ftsk_typ_task)                        :: next             !! next occurrence of a repeating task
  integer(i4)                                :: today(3)         !! today
  integer(i4)                                :: k0               !! repeat length
  character(len=1)                           :: unit             !! repeat unit
  integer                                    :: k, st            !! position of the task, parse status

! ==== Instructions

! ---- find the task

  if (present(next_id)) next_id = 0
  ! the task has to be among the open tasks
  call s_read_tasks(todo)
  k = f_position(todo, task%id)
  if (k .eq. 0) return

! ---- not finished: replace it

  if (.not. task%complete) then
    todo(k) = task
    call s_write_tasks(todo)
    return
  endif

! ---- finished: append to the archive (written first, so a crash cannot lose the task)

  call s_today(today)
  task%progress = 100
  if (f_date2key(task%date_f) .eq. 0) task%date_f = today
  call s_read_tasks(done, archived=.true.)
  done = [done, task]
  call s_write_tasks(done, archived=.true.)

! ---- remove it from the open tasks

  todo = pack(todo, todo%id .ne. task%id)

! ---- repeating: add the next occurrence

  ! a valid repeat interval creates the next occurrence
  call s_str2period(task%repeat, k0, unit, st)
  if (len_trim(task%repeat) .gt. 0 .and. st .eq. 0) then
    ! the copy starts fresh with the next due date
    next = task
    next%id = f_lowest_free_id(todo, done)
    next%complete = .false.
    next%progress = 0
    next%date_i = today
    next%date_f = 0
    next%date_d = f_next_due(task%date_d, k0, unit, today)
    todo = [todo, next]
    if (present(next_id)) next_id = next%id
  endif
  call s_write_tasks(todo)

end subroutine s_save_task


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_finish_task(id, next_id)

! ==== Description
!! Finishes a task: it is moved to the archive, and a repeating task is created again.

! ==== Declarations
  integer(i4)        , intent(in)            :: id      !! task to finish
  integer(i4)        , intent(out), optional :: next_id !! id of the next occurrence (0 if none)
  type(ftsk_typ_task)                        :: task    !! the task
  integer(i4)                                :: nid     !! id of the next occurrence

! ==== Instructions
  nid = 0
  ! finishing is a save with the complete flag set
  call s_read_task(id, task)
  if (task%id .ne. 0) then
    task%complete = .true.
    call s_save_task(task, nid)
  endif
  if (present(next_id)) next_id = nid

end subroutine s_finish_task


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_delete_task(id)

! ==== Description
!! Deletes an open task without archiving it.

! ==== Declarations
  integer(i4)        , intent(in)  :: id      !! task to delete
  type(ftsk_typ_task), allocatable :: todo(:) !! open tasks

! ==== Instructions
  ! write back all open tasks except this one
  call s_read_tasks(todo)
  call s_write_tasks(pack(todo, todo%id .ne. id))

end subroutine s_delete_task


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_clear_archive(n)

! ==== Description
!! Deletes every archived task. Their ids can be used again.

! ==== Declarations
  integer            , intent(out) :: n       !! number of tasks deleted
  type(ftsk_typ_task), allocatable :: done(:) !! archived tasks

! ==== Instructions
  ! count and remove everything in the archive
  call s_read_tasks(done, archived=.true.)
  n = size(done)
  call s_write_tasks(done(1:0), archived=.true.)

end subroutine s_clear_archive


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_delete_archived(id)

! ==== Description
!! Deletes one archived task for good. Its id can be used again.

! ==== Declarations
  integer(i4)        , intent(in)  :: id      !! task to delete
  type(ftsk_typ_task), allocatable :: done(:) !! archived tasks

! ==== Instructions
  ! write back all archived tasks except this one
  call s_read_tasks(done, archived=.true.)
  call s_write_tasks(pack(done, done%id .ne. id), archived=.true.)

end subroutine s_delete_archived


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_resolve_task(reference, id, status)

! ==== Description
!! Finds an open task by id or name. A reference that is all digits is an id. Anything else
!! is a name: an exact match (ignoring case), otherwise a unique prefix.
!! status: 0 found, 1 not found, 2 more than one match.

! ==== Declarations
  character(len=*)   , intent(in)  :: reference                               !! id or name
  integer(i4)        , intent(out) :: id                                      !! id found (0 if none)
  integer            , intent(out) :: status                                  !! 0, 1 or 2 (see above)
  type(ftsk_typ_task), allocatable :: todo(:)                                 !! open tasks
  character(len=:)   , allocatable :: ref                                     !! reference, lower case
  integer                          :: i, nexact, nprefix, exact_at, prefix_at !! loop index, match counts and positions

! ==== Instructions

! ---- an id

  id = 0
  status = 1
  ! a reference of digits is an id, it has to exist
  ref = trim(adjustl(reference))
  if (len(ref) .eq. 0) return
  call s_read_tasks(todo)
  if (f_all_digits(ref) .and. len(ref) .le. 9) then
    read(ref,*) id
    if (f_position(todo, id) .gt. 0) then
      status = 0
    else
      id = 0
    endif
    return
  endif

! ---- a name: count exact and prefix matches

  ref = f_lower(ref)
  nexact = 0
  nprefix = 0
  exact_at = 0
  prefix_at = 0
  do i = 1, size(todo)
    ! exact name matches and name-prefix matches are counted separately
    if (f_lower(trim(todo(i)%name)) .eq. ref) then
      nexact = nexact + 1
      exact_at = i
    elseif (index(f_lower(trim(todo(i)%name)), ref) .eq. 1) then
      nprefix = nprefix + 1
      prefix_at = i
    endif
  enddo

! ---- decide

  ! one exact match wins, then one prefix match; several matches are ambiguous (status 2)
  if (nexact .eq. 1) then
    id = todo(exact_at)%id
    status = 0
  elseif (nexact .gt. 1) then
    status = 2
  elseif (nprefix .eq. 1) then
    id = todo(prefix_at)%id
    status = 0
  elseif (nprefix .gt. 1) then
    status = 2
  endif

end subroutine s_resolve_task


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_position(tasks, id) result(k)

! ==== Description
!! Position of the task with this id in the list (0 if there is none).

! ==== Declarations
  type(ftsk_typ_task), intent(in) :: tasks(:) !! tasks
  integer(i4)        , intent(in) :: id       !! id to look for
  integer                         :: k        !! position
  integer                         :: i        !! loop index

! ==== Instructions
  k = 0
  ! linear search by id; zero if not found
  do i = 1, size(tasks)
    if (tasks(i)%id .eq. id) then
      k = i
      return
    endif
  enddo

end function f_position


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_lowest_free_id(todo, done) result(id)

! ==== Description
!! The lowest id (1, 2, 3 ...) that no open and no archived task has. Ids freed by deleting
!! tasks, or by clearing the archive, are used again.

! ==== Declarations
  type(ftsk_typ_task), intent(in) :: todo(:), done(:) !! open and archived tasks
  integer(i4)                     :: id               !! the id

! ==== Instructions
  id = 1
  ! the first id that neither list uses
  do while (any(todo%id .eq. id) .or. any(done%id .eq. id))
    id = id + 1
  enddo

end function f_lowest_free_id


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_next_due(due, k0, unit, today) result(next)

! ==== Description
!! Next due date of a repeating task: one period after the old due date (after today if
!! there was none), moving on by whole periods until it lies after today. Every candidate
!! is counted from the old due date, so catching up is exact (monthly from 31 Jan, finished
!! in December, comes back 31 Dec). Limitation: a monthly task due on the 31st moves to the
!! 28th/29th after February and stays there when it is finished on time each month.

! ==== Declarations
  integer(i4)     , intent(in) :: due(3)     !! old due date (all zero if none)
  integer(i4)     , intent(in) :: k0         !! repeat length
  character(len=1), intent(in) :: unit       !! repeat unit: d, w, m or y
  integer(i4)     , intent(in) :: today(3)   !! today
  integer(i4)                  :: next(3)    !! new due date
  integer(i4)                  :: base(3), j !! date counted from, number of periods

! ==== Instructions
  ! a task without a due date repeats from today
  base = due
  if (f_date2key(due) .eq. 0) base = today
  j = 1
  ! step forward until the date lies after today
  next = f_add_period(base, unit, k0*j)
  do while (f_date2num(next) .le. f_date2num(today) .and. j .lt. 10000)
    j = j + 1
    next = f_add_period(base, unit, k0*j)
  enddo

end function f_next_due

end module ftsk_tsk
