module ftsk_con

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | Limits, texts, the ANSI escape sequences used for colour and the   |
! | colours of the current theme (see ftsk_thm).                       |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! Constants: limits and terminal colours.

  ! load modules
  use :: ftsk_ini, only: i4

  ! basic options
  implicit none
  private

  ! declare public entities
  public :: c_max_tag
  public :: c_esc, c_reset, c_bold, c_dim
  public :: c_red, c_green, c_yellow, c_magenta, c_cyan
  public :: app_title, about_ftsk, about_author, about_code, about_licence
  public :: p_dim, p_red, p_yellow, p_cyan
  public :: s_theme_reset, s_theme_set, s_theme_apply, f_theme_code

  ! texts shown by `ftsk help` and by the Info tab of the tui
  character(len=*), parameter :: app_title     = 'FTSK - Fast Task'
  character(len=*), parameter :: about_ftsk    = 'FTSK is a lightweight task manager powered by Fortran.'
  character(len=*), parameter :: about_author  = 'Sebastian Gerhard Mutz'
  character(len=*), parameter :: about_code    = 'https://github.com/sebastian-mutz/ftsk/'
  character(len=*), parameter :: about_licence = 'MIT'

  ! limits
  integer(i4), parameter :: c_max_tag = 16_i4 !! most tags on one task

  ! ansi escape sequences (list and dashboard output, and the tui)
  character(len=*), parameter :: c_esc     = achar(27)    !! escape character
  character(len=*), parameter :: c_reset   = c_esc//'[0m' !! reset all styles
  character(len=*), parameter :: c_bold    = c_esc//'[1m' !! bold
  character(len=*), parameter :: c_dim     = c_esc//'[2m' !! dim
  character(len=*), parameter :: c_green   = c_esc//'[32m'
  character(len=*), parameter :: c_red     = c_esc//'[31m'
  character(len=*), parameter :: c_yellow  = c_esc//'[33m'
  character(len=*), parameter :: c_magenta = c_esc//'[35m'
  character(len=*), parameter :: c_cyan    = c_esc//'[36m'

  ! theme: 24-bit colours (ESC[38;2;R;G;Bm text, ESC[48;2;R;G;Bm background) that the command
  ! line uses when `ftsk config` switches the colours to "palette" (by default it keeps the 16
  ! colours above, which follow the terminal theme). They are set from the theme file (see
  ! ftsk_thm); the values here are the default theme. The backgrounds and other colours that
  ! only the tui needs are asked for with f_theme_code in ftsk_pal (the ftsk-tui package).
  character(len=19), protected, save :: p_dim    = c_esc//'[38;2;143;143;143m' !! ids, rules, help text
  character(len=19), protected, save :: p_red    = c_esc//'[38;2;230;125;120m' !! priority 1, overdue, today (coral)
  character(len=19), protected, save :: p_yellow = c_esc//'[38;2;245;220;150m' !! priority 2, the next two days, messages
  character(len=19), protected, save :: p_cyan   = c_esc//'[38;2;140;208;211m' !! tags, labels

  ! the colours of the current theme: a name (dim, red, bg_title, ...) and six hex digits each
  integer          , parameter :: theme_max            = 16 !! most colours in a theme
  integer          , save      :: theme_n              = 0  !! colours set
  character(len=16), save      :: theme_key(theme_max) = '' !! their names
  character(len=6) , save      :: theme_hex(theme_max) = '' !! their values (RRGGBB)

contains

! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_theme_reset()

! ==== Description
!! Forgets all colours of the theme, so that every colour is its default again.

! ==== Instructions
  ! no theme entries: back to the default colours
  theme_n = 0
  call s_theme_apply()

end subroutine s_theme_reset


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_theme_set(key, hex, status)

! ==== Description
!! Sets one colour of the theme: `key` is its name (letters, digits and _ ; a name that starts
!! with bg is a background, any other a text colour) and `hex` six hex digits, RRGGBB. Nothing
!! is set (status 1) for anything else, so that only colour codes can get into the output.

! ==== Declarations
  character(len=*), intent(in)  :: key    !! name of the colour
  character(len=*), intent(in)  :: hex    !! RRGGBB
  integer         , intent(out) :: status !! 0 = ok, 1 = refused
  integer                       :: i, k   !! loop index, position of the key

! ==== Instructions
  status = 1
  ! the key and the colour have to be valid
  if (len_trim(key) .lt. 1 .or. len_trim(key) .gt. 16) return
  do i = 1, len_trim(key)
    if (index('abcdefghijklmnopqrstuvwxyz0123456789_', key(i:i)) .eq. 0) return
  enddo
  if (len_trim(hex) .ne. 6) return
  do i = 1, 6
    if (index('0123456789abcdefABCDEF', hex(i:i)) .eq. 0) return
  enddo

! ---- replace the colour if it is there, otherwise add it

  k = 0
  do i = 1, theme_n
    if (theme_key(i) .eq. key) k = i
  enddo
  if (k .eq. 0) then
    if (theme_n .ge. theme_max) return
    theme_n = theme_n + 1
    k = theme_n
  endif
  theme_key(k) = trim(key)
  theme_hex(k) = hex(1:6)
  status = 0

end subroutine s_theme_set


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_theme_apply()

! ==== Description
!! Sets the four colours of the command line from the theme (a colour that the theme does not
!! have stays at its default).

! ==== Instructions
  p_dim    = f_theme_code('dim', '8f8f8f')
  p_red    = f_theme_code('red', 'e67d78')
  p_yellow = f_theme_code('yellow', 'f5dc96')
  p_cyan   = f_theme_code('cyan', '8cd0d3')

end subroutine s_theme_apply


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_theme_code(key, fallback) result(code)

! ==== Description
!! The escape sequence of a colour of the theme (or of `fallback`, six hex digits, if the theme
!! does not have it): a background (ESC[48;2;R;G;Bm) if the name starts with bg, otherwise a
!! text colour (ESC[38;2;R;G;Bm).

! ==== Declarations
  character(len=*) , intent(in) :: key        !! name of the colour
  character(len=*) , intent(in) :: fallback   !! RRGGBB if the theme has no such colour
  character(len=19)             :: code       !! escape sequence
  character(len=6)              :: hex        !! the colour
  character(len=2)              :: layer      !! 38 (text) or 48 (background)
  integer                       :: i, r, g, b !! loop index, red, green, blue

! ==== Instructions
  ! the colour of the key, or the fallback
  hex = fallback(1:6)
  do i = 1, theme_n
    if (theme_key(i) .eq. key) hex = theme_hex(i)
  enddo
  layer = '38'
  ! background keys (bg...) use layer 48, others 38
  if (key(1:min(2, len(key))) .eq. 'bg') layer = '48'
  read(hex,'(Z2,Z2,Z2)') r, g, b
  ! hex digits to red, green and blue
  ! every number has three digits (leading zeros are fine), so every code is exactly 19 characters long
  write(code,'(A,A,A,I3.3,A,I3.3,A,I3.3,A)') c_esc//'[', layer, ';2;', r, ';', g, ';', b, 'm'

end function f_theme_code


end module ftsk_con
