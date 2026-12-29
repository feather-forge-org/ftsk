module ftsk_dat

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | Dates: day numbers, weekdays, month arithmetic and parsing.        |
! | A date is integer(3): year, month, day. All zero = not set.        |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! Date helpers.

  ! load modules
  use :: ftsk_ini, only: i4

  ! basic options
  implicit none
  private

  ! declare public procedures
  public :: f_date2num, f_num2date, f_days_in_month, f_valid_date, f_weekday
  public :: f_date2key, f_date2str, f_add_months, f_add_period, f_num2abb
  public :: f_time2str, s_str2time, s_today, s_str2date, s_str2period, f_lower, f_all_digits

  ! weekday names, monday first
  character(len=9), parameter :: day_names(7) = [character(len=9) :: &
    'monday','tuesday','wednesday','thursday','friday','saturday','sunday']

contains

! ==================================================================== !
! -------------------------------------------------------------------- !
pure function f_date2num(date) result(n)

! ==== Description
!! Julian day number of a date. It turns date arithmetic into integer arithmetic:
!! adding 3 days is "+ 3", and two dates compare with .lt./.gt.

! ==== Declarations
  integer(i4), intent(in) :: date(3)   !! year, month, day
  integer(i4)             :: n         !! day number
  integer(i4)             :: a, yy, mm !! work variables

! ==== Instructions
  ! day count from the civil date (integer arithmetic, no tables)
  a  = (14 - date(2)) / 12
  yy = date(1) + 4800 - a
  mm = date(2) + 12*a - 3
  n  = date(3) + (153*mm + 2)/5 + 365*yy + yy/4 - yy/100 + yy/400 - 32045

end function f_date2num


! ==================================================================== !
! -------------------------------------------------------------------- !
pure function f_num2date(n) result(date)

! ==== Description
!! Date (year, month, day) of a Julian day number; the inverse of `f_date2num`.

! ==== Declarations
  integer(i4), intent(in) :: n                !! day number
  integer(i4)             :: date(3)          !! year, month, day
  integer(i4)             :: a, b, c, d, e, m !! work variables

! ==== Instructions
  ! civil date from the day count (inverse of f_date2num)
  a = n + 32044
  b = (4*a + 3) / 146097
  c = a - 146097*b/4
  d = (4*c + 3) / 1461
  e = c - 1461*d/4
  m = (5*e + 2) / 153
  date(3) = e - (153*m + 2)/5 + 1
  date(2) = m + 3 - 12*(m/10)
  date(1) = 100*b + d - 4800 + m/10

end function f_num2date


! ==================================================================== !
! -------------------------------------------------------------------- !
pure function f_weekday(n) result(w)

! ==== Description
!! Weekday of a day number: 1 = Monday ... 7 = Sunday.

! ==== Declarations
  integer(i4), intent(in) :: n !! day number
  integer(i4)             :: w !! weekday

! ==== Instructions
  ! the day count modulo 7 gives the weekday, 1 = Monday
  w = modulo(n, 7_i4) + 1

end function f_weekday


! ==================================================================== !
! -------------------------------------------------------------------- !
pure function f_num2abb(n) result(abbr)

! ==== Description
!! Three-letter weekday name (Mon, Tue ...) of a day number.

! ==== Declarations
  integer(i4)     , intent(in) :: n    !! day number
  character(len=3)             :: abbr !! abbreviated weekday name

! ==== Instructions

  ! first three letters, first one in upper case
  abbr = day_names(f_weekday(n))(1:3)
  abbr(1:1) = achar(iachar(abbr(1:1)) - 32)

end function f_num2abb


! ==================================================================== !
! -------------------------------------------------------------------- !
pure function f_days_in_month(y, m) result(n)

! ==== Description
!! Number of days in a month, with leap years.

! ==== Declarations
  integer(i4), intent(in) :: y !! year
  integer(i4), intent(in) :: m !! month
  integer(i4)             :: n !! days in the month

! ==== Instructions
  ! days per month
  select case (m)
  case (4, 6, 9, 11)
    n = 30
  case (2)
    ! leap year: divisible by 4, except centuries that are not divisible by 400
    if ((modulo(y,4_i4) .eq. 0 .and. modulo(y,100_i4) .ne. 0) .or. modulo(y,400_i4) .eq. 0) then
      n = 29
    else
      n = 28
    endif
  case default
    n = 31
  end select

end function f_days_in_month


! ==================================================================== !
! -------------------------------------------------------------------- !
pure function f_valid_date(date) result(ok)

! ==== Description
!! True if the date exists (year 1 to 9999).

! ==== Declarations
  integer(i4), intent(in) :: date(3) !! year, month, day
  logical                 :: ok      !! valid?

! ==== Instructions
  ok = .false.
  ! year, month and day have to be in range
  if (date(1) .lt. 1 .or. date(1) .gt. 9999) return
  if (date(2) .lt. 1 .or. date(2) .gt. 12) return
  if (date(3) .lt. 1 .or. date(3) .gt. f_days_in_month(date(1),date(2))) return
  ok = .true.

end function f_valid_date


! ==================================================================== !
! -------------------------------------------------------------------- !
pure function f_date2key(date) result(key)

! ==== Description
!! Integer that sorts like the date; 0 for a date that is not set.

! ==== Declarations
  integer(i4), intent(in) :: date(3) !! year, month, day
  integer(i4)             :: key     !! yyyymmdd

! ==== Instructions
  key = date(1)*10000 + date(2)*100 + date(3)

end function f_date2key


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_date2str(date) result(text)

! ==== Description
!! YYYY-MM-DD, or an empty string for a date that is not set.

! ==== Declarations
  integer(i4)      , intent(in)  :: date(3) !! year, month, day
  character(len=:) , allocatable :: text    !! text form
  character(len=10)              :: buf     !! formatted date

! ==== Instructions
  ! an unset date is shown as empty text
  if (f_date2key(date) .eq. 0) then
    text = ''
  else
    write(buf,'(I4.4,"-",I2.2,"-",I2.2)') date
    text = buf
  endif

end function f_date2str


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_today(date)

! ==== Description
!! Today's date, read from the clock on every call.

! ==== Declarations
  integer(i4), intent(out) :: date(3) !! year, month, day
  integer                  :: val(8)  !! clock values

! ==== Instructions
  ! the clock of the system
  call date_and_time(values=val)
  date = [int(val(1),i4), int(val(2),i4), int(val(3),i4)]

end subroutine s_today


! ==================================================================== !
! -------------------------------------------------------------------- !
pure function f_add_months(date, k) result(out)

! ==== Description
!! Add k months. The day is clamped to the length of the target month
!! (31 Jan + 1 month = 28/29 Feb).

! ==== Declarations
  integer(i4), intent(in) :: date(3) !! year, month, day
  integer(i4), intent(in) :: k       !! months to add
  integer(i4)             :: out(3)  !! new date
  integer(i4)             :: total   !! months since year 0

! ==== Instructions
  ! count months from year 0, then split again; clip the day to the length of the target month
  total = date(1)*12 + (date(2) - 1) + k
  out(1) = total / 12
  out(2) = modulo(total, 12_i4) + 1
  out(3) = min(date(3), f_days_in_month(out(1), out(2)))

end function f_add_months


! ==================================================================== !
! -------------------------------------------------------------------- !
pure function f_add_period(date, unit, k) result(out)

! ==== Description
!! Add k units: d = days, w = weeks, m = months, y = years.

! ==== Declarations
  integer(i4)     , intent(in) :: date(3) !! year, month, day
  character(len=1), intent(in) :: unit    !! d, w, m or y
  integer(i4)     , intent(in) :: k       !! number of units
  integer(i4)                  :: out(3)  !! new date

! ==== Instructions
  ! weeks and days are exact day counts, months and years need the month arithmetic
  select case (unit)
  case ('w')
    out = f_num2date(f_date2num(date) + 7*k)
  case ('m')
    out = f_add_months(date, k)
  case ('y')
    out = f_add_months(date, 12*k)
  case default
    out = f_num2date(f_date2num(date) + k)
  end select

end function f_add_period


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_str2date(text, date, status, ref)

! ==== Description
!! Reads a date. Accepted: YYYY-MM-DD, today, tomorrow, yesterday, a weekday name (mon, fri,
!! friday ... = the NEXT such day, never today), +Nd / +Nw / +Nm / +Ny (days, weeks,
!! months, years from today) and -Nd / -Nw / -Nm / -Ny (the same, back in time) and none (clears the date).
!! "Today" is the real date, read from the clock on every call. `ref` is optional and
!! only lets the tests pin "today" to a fixed date, so that their expected results do
!! not change from day to day.

! ==== Declarations
  character(len=*) , intent(in)           :: text               !! text to read
  integer(i4)      , intent(out)          :: date(3)            !! date (all zero for none)
  integer          , intent(out)          :: status             !! 0 = ok, 1 = not understood
  integer(i4)      , intent(in), optional :: ref(3)             !! date that "today" means (tests only)
  character(len=32)                       :: t                  !! lower-case text
  integer(i4)                             :: base(3)            !! date that "today" means
  integer(i4)                             :: n, delta           !! period length, days to the weekday
  character(len=1)                        :: unit               !! period unit
  integer                                 :: i, ios, nt, target !! loop index, read status, text length, weekday

! ==== Instructions

! ---- prepare

  ! the default result is an error and an unset date
  status = 1
  date = 0
  if (present(ref)) then
    base = ref
  else
    call s_today(base)
  endif
  t = f_lower(adjustl(text))
  nt = len_trim(t)
  if (nt .eq. 0) return

! ---- words and formats

  ! keywords, ISO date, offset or weekday name (tested in this order)
  if (t(1:nt) .eq. 'none') then
    status = 0
  elseif (t(1:nt) .eq. 'today') then
    date = base
    status = 0
  elseif (t(1:nt) .eq. 'tomorrow') then
    date = f_num2date(f_date2num(base) + 1)
    status = 0
  elseif (t(1:nt) .eq. 'yesterday') then
    date = f_num2date(f_date2num(base) - 1)
    status = 0
  elseif (nt .eq. 10 .and. t(5:5) .eq. '-' .and. t(8:8) .eq. '-') then
    ! YYYY-MM-DD
    if (.not. (f_all_digits(t(1:4)) .and. f_all_digits(t(6:7)) .and. f_all_digits(t(9:10)))) return
    read(t(1:4),*,iostat=ios) date(1)
    read(t(6:7),*,iostat=ios) date(2)
    read(t(9:10),*,iostat=ios) date(3)
    if (.not. f_valid_date(date)) then
      date = 0
      return
    endif
    status = 0
  elseif (nt .ge. 2 .and. (t(1:1) .eq. '+' .or. t(1:1) .eq. '-' .or. f_all_digits(t(1:1)))) then
    ! +Nd, +Nw, +Nm, +Ny ahead or -Nd ... back from today (the plus sign is optional; the digit test keeps "wed" a weekday)
    i = 1
    if (t(1:1) .eq. '+' .or. t(1:1) .eq. '-') i = 2
    call s_str2period(t(i:nt), n, unit, status)
    if (status .ne. 0) return
    if (t(1:1) .eq. '-') n = -n
    date = f_add_period(base, unit, n)
  elseif (nt .ge. 3) then
    ! weekday name: any prefix of at least three letters ("fri", "thurs", "friday")
    do i = 1, 7
      if (nt .le. len_trim(day_names(i))) then
        if (t(1:nt) .eq. day_names(i)(1:nt)) then
          target = i
          delta = modulo(target - f_weekday(f_date2num(base)), 7_i4)
          ! "fri" on a Friday means next Friday
          if (delta .eq. 0) delta = 7
          date = f_num2date(f_date2num(base) + delta)
          status = 0
          return
        endif
      endif
    enddo
  endif

end subroutine s_str2date


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_time2str(time) result(text)

! ==== Description
!! HHMM (four digits, e.g. 0830), or an empty string for a time that is not set (-1).

! ==== Declarations
  integer(i4)     , intent(in)  :: time !! time of day as HHMM, -1 = not set
  character(len=:), allocatable :: text !! text form
  character(len=4)              :: buf  !! formatted time

! ==== Instructions
  ! an unset time is shown as empty text
  if (time .lt. 0) then
    text = ''
  else
    write(buf,'(I4.4)') time
    text = buf
  endif

end function f_time2str


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_str2time(text, time, status)

! ==== Description
!! Reads a time of day written as exactly four digits (HHMM, 0000 to 2359).
!! An empty text or "none" gives -1 (not set). status is 0 if the text is valid.

! ==== Declarations
  character(len=*), intent(in)  :: text   !! text to read
  integer(i4)     , intent(out) :: time   !! time as HHMM, -1 = not set
  integer         , intent(out) :: status !! 0 = ok, 1 = invalid
  character(len=:), allocatable :: t      !! trimmed text
  integer                       :: hh, mm !! hours, minutes

! ==== Instructions
  ! empty text or none unsets the time
  status = 0
  time   = -1
  t      = f_lower(trim(adjustl(text)))
  if (len(t) .eq. 0 .or. t .eq. 'none') return
  ! exactly four digits are required
  if (len(t) .ne. 4 .or. .not. f_all_digits(t)) then
    status = 1
    return
  endif
  read(t,'(I2,I2)') hh, mm
  ! hours and minutes have to be in range
  if (hh .gt. 23 .or. mm .gt. 59) then
    status = 1
    return
  endif
  time = hh*100 + mm

end subroutine s_str2time


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_str2period(text, k, unit, status)

! ==== Description
!! Reads a period such as 2d, 1w, 3m or 1y: a number (0 to 36500) followed by
!! d, w, m or y (any case).

! ==== Declarations
  character(len=*) , intent(in)  :: text    !! text to read
  integer(i4)      , intent(out) :: k       !! number of units
  character(len=1) , intent(out) :: unit    !! d, w, m or y
  integer          , intent(out) :: status  !! 0 = ok, 1 = not of that form
  character(len=16)              :: t       !! lower-case text
  integer                        :: nt, ios !! text length, read status

! ==== Instructions
  ! a period is a number and one letter: d, w, m or y
  k = 0
  unit = 'd'
  status = 1
  t = f_lower(adjustl(text))
  nt = len_trim(t)
  if (nt .lt. 2 .or. nt .gt. 6) return
  if (.not. any(t(nt:nt) .eq. ['d', 'w', 'm', 'y'])) return
  if (.not. f_all_digits(t(1:nt-1))) return
  read(t(1:nt-1),*,iostat=ios) k
  if (ios .ne. 0 .or. k .gt. 36500) return
  unit = t(nt:nt)
  status = 0

end subroutine s_str2period


! ==================================================================== !
! -------------------------------------------------------------------- !
pure function f_all_digits(s) result(ok)

! ==== Description
!! True if the text is not empty and made only of the digits 0 to 9.

! ==== Declarations
  character(len=*), intent(in) :: s  !! text
  logical                      :: ok !! all digits?
  integer                      :: i  !! loop index

! ==== Instructions
  ! true only for non-empty text of digits
  ok = len(s) .gt. 0
  do i = 1, len(s)
    if (s(i:i) .lt. '0' .or. s(i:i) .gt. '9') ok = .false.
  enddo

end function f_all_digits


! ==================================================================== !
! -------------------------------------------------------------------- !
pure function f_lower(s) result(out)

! ==== Description
!! Text in lower case (letters A-Z only).

! ==== Declarations
  character(len=*)     , intent(in) :: s    !! text
  character(len=len(s))             :: out  !! lower-case text
  integer                           :: i, k !! loop index, character code

! ==== Instructions
  ! shift upper case letters by 32 (ASCII)
  out = s
  do i = 1, len(s)
    k = iachar(out(i:i))
    if (k .ge. iachar('A') .and. k .le. iachar('Z')) out(i:i) = achar(k + 32)
  enddo

end function f_lower

end module ftsk_dat
