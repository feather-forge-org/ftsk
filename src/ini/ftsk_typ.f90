module ftsk_typ

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | Data types shared by all modules.                                  |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! Task and query types.

  ! load modules
  use :: ftsk_ini, only: i4
  use :: ftsk_con, only: c_max_tag

  ! basic options
  implicit none
  private

  ! declare public types
  public :: ftsk_typ_task, ftsk_typ_query

  ! one task
  type :: ftsk_typ_task
    integer(i4)         :: id              = 0       !! task number
    character(len=64)   :: name            = 'task'  !! task name
    character(len=1024) :: note            = ''      !! note
    integer(i4)         :: date_i(3)       = 0       !! created (year, month, day)
    integer(i4)         :: date_d(3)       = 0       !! due
    integer(i4)         :: date_f(3)       = 0       !! finished
    integer(i4)         :: time            = -1      !! time of day on the due date as HHMM (0830 = 830), -1 = not set
    integer(i4)         :: priority        = 0       !! 0 = unset, 1 = highest ... 3 = lowest
    integer(i4)         :: scope           = 0       !! 0 = unset (small), 1 = small ... 3 = large (expected effort)
    character(len=64)   :: tags(c_max_tag) = ''      !! tags
    integer(i4)         :: progress        = 0       !! percent done
    logical             :: complete        = .false. !! finished?
    character(len=16)   :: repeat          = ''      !! '' or every N days/weeks/months/years: 1d, 2w, 1m, 1y ...
  end type ftsk_typ_task

  ! filter and sort settings shared by `ftsk list` and the tui's filter
  type :: ftsk_typ_query
    character(len=16)  :: sort      = 'due' !! due, pr, tag or score
    character(len=64)  :: tag       = ''    !! only tasks carrying this tag
    integer(i4)        :: priority  = -1    !! only this priority (-1 = any)
    character(len=16)  :: due       = ''    !! '', today, overdue, none, date or range
    integer(i4)        :: date_d(3) = 0     !! the day, if due is date, or the first day of a range (year, month, day)
    integer(i4)        :: date_e(3) = 0     !! the last day of a range, if due is range
    character(len=16)  :: repeat    = ''    !! '', any, none or a repeat (1w ...)
    character(len=128) :: text      = ''    !! substring of name or note
  end type ftsk_typ_query

end module ftsk_typ
