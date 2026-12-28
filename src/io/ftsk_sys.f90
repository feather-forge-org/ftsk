module ftsk_sys

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | The only place that talks to the operating system: creating        |
! | directories and asking if an output is a terminal. Both call the   |
! | C library directly through iso_c_binding (posix; no C source and  |
! | no shell). Another system only needs changes in this module.       |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! Operating system access.

  ! load modules
  use, intrinsic :: iso_c_binding, only: c_int, c_char, c_null_char

  ! basic options
  implicit none
  private

  ! declare public procedures
  public :: s_make_dir, f_isatty

  ! the C library functions (posix)
  interface
    function c_mkdir(path, mode) bind(C, name='mkdir') result(res)
      import :: c_int, c_char
      character(kind=c_char), intent(in) :: path(*) !! null-terminated path
      integer(c_int)        , value      :: mode    !! permissions (before the umask)
      integer(c_int)                     :: res     !! 0 = created
    end function c_mkdir
    function c_isatty(fd) bind(C, name='isatty') result(res)
      import :: c_int
      integer(c_int), value :: fd  !! file descriptor
      integer(c_int)        :: res !! 1 = terminal
    end function c_isatty
  end interface

contains

! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_make_dir(dir, status)

! ==== Description
!! Creates a directory and the parents that are missing (like `mkdir -p`). Folders that exist
!! already are fine. status is 0 if the directory exists afterwards.

! ==== Declarations
  character(len=*), intent(in)  :: dir    !! directory
  integer         , intent(out) :: status !! 0 = ok
  integer                       :: i, n   !! position, length
  integer(c_int)                :: res    !! result of mkdir
  logical                       :: exists !! the directory exists?

! ==== Instructions

! ---- every level in turn; errors (e.g. "exists") are ignored, the check at the end counts

  n = len_trim(dir)
  do i = 2, n
    if (dir(i:i) .eq. '/') res = c_mkdir(dir(1:i-1)//c_null_char, 511_c_int)
  enddo
  res = c_mkdir(dir(1:n)//c_null_char, 511_c_int)

! ---- does it exist now

  inquire(file=dir(1:n)//'/.', exist=exists)
  status = 1
  if (exists) status = 0

end subroutine s_make_dir


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_isatty(fd) result(tty)

! ==== Description
!! True if file descriptor fd (0 = stdin, 1 = stdout) is a terminal. Colours are only used
!! when the output goes to one.

! ==== Declarations
  integer, intent(in) :: fd  !! file descriptor
  logical             :: tty !! is a terminal?

! ==== Instructions
  tty = c_isatty(int(fd, c_int)) .eq. 1_c_int

end function f_isatty

end module ftsk_sys
