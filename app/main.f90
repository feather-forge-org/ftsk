program main

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | Program entry point.                                               |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

  ! load modules
  use :: ftsk_cli, only: ftsk_run

  ! basic options
  implicit none

! ==== Instructions
  call ftsk_run()

end program main
