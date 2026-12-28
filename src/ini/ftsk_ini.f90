module ftsk_ini

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | Kinds and the standard input, output and error units.              |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! Kinds and standard units.

  ! basic options
  use, intrinsic :: iso_fortran_env, only: int32, real64, input_unit, output_unit, error_unit
  implicit none
  private

  ! declare public entities
  public :: wp, wi, i4
  public :: std_i, std_o, std_e, std_rw

  ! kinds
  integer, parameter :: wp = real64 !! working precision
  integer, parameter :: wi = int32  !! working integer
  integer, parameter :: i4 = int32  !! 4 byte integer

  ! units
  integer, parameter :: std_i  = input_unit  !! standard input
  integer, parameter :: std_o  = output_unit !! standard output
  integer, parameter :: std_e  = error_unit  !! standard error
  integer, parameter :: std_rw = 21          !! scratch unit

end module ftsk_ini
