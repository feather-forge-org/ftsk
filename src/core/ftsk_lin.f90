module ftsk_lin

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | Task lines and fields. A task line is one line of text such as     |
! |   Write report pr:1 due:fri tag:work re:1w note:check figures      |
! | that sets name, priority, due date, progress, tags, repeat, note.  |
! | Also reads single fields (`ftsk modify`) and handles tags.         |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! Task line parsing and field setting.

  ! load modules
  use :: ftsk_ini, only: i4
  use :: ftsk_con, only: c_max_tag
  use :: ftsk_typ, only: ftsk_typ_task
  use :: ftsk_dat, only: f_date2key, f_date2str, f_time2str, s_str2time, f_lower, f_all_digits, s_today, &
                          s_str2date, s_str2period

  ! basic options
  implicit none
  private

  ! declare public procedures
  public :: s_apply_line, f_task_line, s_set_field
  public :: s_next_word, s_split_key, s_parse_int
  public :: f_tag_text, f_has_tag

contains

! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_apply_line(line, task, status, msg)

! ==== Description
!! Reads a task line. Plain words make up the name. These keywords, spelled like the
!! column headings, set the rest:
!!   pr:1 .. pr:3     priority, 1 = highest (pr:0 = none)          short form  :1
!!   sc:0 .. 3        expected effort, 1 = small ... 3 = large (0 = none = small)
!!   due:DATE         today, tomorrow, a weekday (fri), +3d, +2w, +1m, 2026-12-31 or none
!!                                                                 short form  @fri
!!   tim:HHMM         time of day on the due date, four digits    short form  _1400
!!                    (0000 to 2359; needs a due date)
!!   prog:0 .. 99     progress in percent                          short form  %40
!!   tag:work         a tag; repeat the keyword or write tag:work,home
!!                                                                 short form  +work
!!   re:EVERY         1d, 2d, 1w, 2w, 1m, 1y ... or none
!!   note:TEXT        a note; it takes the rest of the line, so it goes last
!! A word that is not one of these (such as "Meeting:", "+2" or ":)") is part of the name.
!! The short forms use no characters that a shell treats specially, but they must not be
!! used in a title: "Buy +work shoes" would make a tag.
!! Name, pr, sc, due, tim, prog, tag, re and note are replaced by what the line says
!! (a keyword that is missing clears that field); created and finished dates are kept.

! ==== Declarations
  character(len=*)                 , intent(in)    :: line                            !! the line
  type(ftsk_typ_task)              , intent(inout) :: task                            !! task to fill in
  integer                          , intent(out)   :: status                          !! 0 = ok
  character(len=*)                 , intent(out)   :: msg                             !! reason if not ok
  character(len=len(line))                         :: word, val                       !! current word and its text
  character(len=max(len(line), 16))                :: key                             !! its keyword (long spelling)
  character(len=:)                 , allocatable   :: name                            !! name collected so far
  character(len=64)                                :: words(c_max_tag)                !! tags of one tag: keyword
  integer(i4)                                      :: date(3), number                 !! parsed date, parsed number
  integer                                          :: pos, start, ntag, nwords, i, st !! positions, counters, status

! ==== Instructions

! ---- start with empty fields

  ! all fields are unset until the line sets them
  status = 0
  msg = ''
  name = ''
  task%priority = 0
  task%scope = 0
  task%progress = 0
  task%date_d = 0
  task%time = -1
  task%repeat = ''
  task%tags = ''
  task%note = ''
  ntag = 0
  pos = 1

! ---- go through the words

  do
    ! read the line word by word
    call s_next_word(line, pos, word, start)
    if (len_trim(word) .eq. 0) exit

    ! the note takes the rest of the line
    ! note: takes the rest of the line
    if (len_trim(word) .ge. 5) then
      if (f_lower(word(1:5)) .eq. 'note:') then
        if (start + 5 .le. len_trim(line)) then
          if (len_trim(line(start+5:)) .gt. len(task%note)) then
            status = 1
            msg = 'note is too long (at most 1024 characters)'
            return
          endif
          task%note = adjustl(line(start+5:))
        endif
        exit
      endif
    endif

    ! keywords set a field, any other word is part of the name
    ! keywords
    call s_split_key(word, key, val)
    select case (trim(key))
    case ('pr', 'priority')
      ! priority 0 to 3
      call s_parse_int(val, 0, 3, number, st)
      if (st .ne. 0) then
        status = 1
        msg = 'pr must be 0 to 3 (got "'//trim(word)//'")'
        return
      endif
      task%priority = number
    case ('sc', 'scope')
      call s_parse_int(val, 0, 3, number, st)
      if (st .ne. 0) then
        status = 1
        msg = 'sc must be 0 to 3 (got "'//trim(word)//'")'
        return
      endif
      task%scope = number
    case ('due')
      ! due date: word, offset, weekday or ISO date
      call s_str2date(trim(val), date, st)
      if (st .ne. 0) then
        status = 1
        msg = 'unknown date "'//trim(word)//'" (try due:today, due:tomorrow, due:fri, due:+3d, due:2026-12-31)'
        return
      endif
      task%date_d = date
    case ('tim', 'time')
      ! time of day: four digits
      call s_str2time(trim(val), number, st)
      if (st .ne. 0) then
        status = 1
        msg = 'tim must be four digits, 0000 to 2359 (got "'//trim(word)//'")'
        return
      endif
      task%time = number
    case ('prog', 'progress')
      ! progress below 100 (100 means finished)
      call s_parse_int(val, 0, 99, number, st)
      if (st .ne. 0) then
        status = 1
        msg = 'prog must be 0 to 99 (got "'//trim(word)//'"); use finish to complete a task'
        return
      endif
      task%progress = number
    case ('tag')
      ! tags are a comma separated list, duplicates are dropped
      words = ''
      call s_split_list(trim(val), nwords, words, st)
      if (st .ne. 0) then
        status = 1
        msg = 'too many tags, or a tag is too long: '//trim(word)
        return
      endif
      do i = 1, nwords
        ! the same tag twice counts once
        if (f_has_tag(task, words(i))) cycle
        if (ntag .ge. c_max_tag) then
          status = 1
          msg = 'too many tags (at most 16)'
          return
        endif
        ntag = ntag + 1
        task%tags(ntag) = words(i)
      enddo
    case ('re', 'repeat')
      ! repeat interval such as 1w, or none
      call s_parse_repeat(trim(val), task%repeat, st)
      if (st .ne. 0) then
        status = 1
        msg = 'repeat must be like 1d, 2d, 1w, 1m, 1y or none (got "'//trim(word)//'")'
        return
      endif
    case default
      ! not a keyword: part of the name
      if (len(name) .gt. 0) name = name//' '
      name = name//trim(word)
    end select
  enddo

! ---- a time needs a date

  ! a time needs a due date
  if (task%time .ge. 0 .and. f_date2key(task%date_d) .eq. 0) then
    status = 1
    msg = 'tim needs a due date (try due:today tim:1400)'
    return
  endif

! ---- check the name

  ! what is left is the name; it has to exist and fit
  if (len_trim(name) .eq. 0) then
    status = 1
    msg = 'task name cannot be empty'
  elseif (len_trim(name) .gt. len(task%name)) then
    status = 1
    msg = 'task name is longer than 64 characters'
  else
    task%name = trim(name)
  endif

end subroutine s_apply_line


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_next_word(line, pos, word, start)

! ==== Description
!! The next space-separated word of `line`, searching from `pos` (which moves past the word).
!! The word is blank when the line is used up. `start` is where the word begins.

! ==== Declarations
  character(len=*), intent(in)    :: line    !! the line
  integer         , intent(inout) :: pos     !! where to search from
  character(len=*), intent(out)   :: word    !! the word
  integer         , intent(out)   :: start   !! index of the word's first character
  integer                         :: last, k !! end of the line, end of the word

! ==== Instructions

! ---- skip spaces

  ! no word until one is found
  word = ''
  start = pos
  last = len_trim(line)
  do
    if (pos .gt. last) return
    if (line(pos:pos) .ne. ' ') exit
    pos = pos + 1
  enddo

! ---- take the word

  start = pos
  ! the word ends at the next space or at the end of the line
  k = index(line(pos:last), ' ')
  if (k .eq. 0) then
    word = line(pos:last)
    pos = last + 1
  else
    word = line(pos:pos+k-2)
    pos = pos + k
  endif

end subroutine s_next_word


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_split_key(word, key, val)

! ==== Description
!! Splits a word into a keyword and its text. Two spellings are understood:
!!   long   key:val at the first colon (pr:1 due:fri prog:40 tag:work note:text)
!!   short  +work (tag)  @fri (due)  _1400 (tim)  :1 (pr)  %40 (prog)
!! A short form only counts if the rest is valid: a tag starts with a letter, a date is
!! a date (or overdue / week in queries), a time is exactly four digits (_1400), a priority is one digit from 0 to 3 and a
!! progress is 0 to 99. Otherwise ("+2", "@home", ":)", "%d") the word is not a keyword.
!! The key is blank unless there is a keyword; the key is returned in its long spelling.

! ==== Declarations
  character(len=*)        , intent(in)  :: word            !! the word
  character(len=*)        , intent(out) :: key             !! keyword (long spelling), lower case
  character(len=*)        , intent(out) :: val             !! text of the keyword
  character(len=len(word))              :: rest            !! the word without its first character
  integer(i4)                           :: date(3), number !! parsed date, parsed number
  integer                               :: k, st           !! position of the colon, status

! ==== Instructions
  ! a word needs at least two characters to be a keyword
  key = ''
  val = ''
  if (len_trim(word) .lt. 2) return

! ---- short forms: + @ _ : %

  rest = word(2:)
  select case (word(1:1))
  case ('+')
    ! a tag has to start with a letter, so that "+2" stays in the name
    if (scan(rest(1:1), 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ') .eq. 1) then
      key = 'tag'
      val = rest
    endif
    return
  case ('@')
    call s_str2date(trim(rest), date, st)
    if (st .eq. 0 .or. f_lower(trim(rest)) .eq. 'overdue' .or. f_lower(trim(rest)) .eq. 'week') then
      key = 'due'
      val = rest
    endif
    return
  case ('_')
    ! a time is four digits that make a valid time
    ! a time is exactly four digits that make a valid time
    call s_str2time(trim(rest), number, st)
    if (st .eq. 0 .and. number .ge. 0) then
      key = 'tim'
      val = rest
    endif
    return
  case (':')
    call s_parse_int(rest, 0, 3, number, st)
    if (st .eq. 0 .and. len_trim(rest) .eq. 1) then
      key = 'pr'
      val = rest
    endif
    return
  case ('%')
    call s_parse_int(rest, 0, 99, number, st)
    if (st .eq. 0) then
      key = 'prog'
      val = rest
    endif
    return
  end select

! ---- long form: key:val

  ! long form: the keyword is in front of the first colon
  k = index(word, ':')
  if (k .lt. 2 .or. k .ge. len_trim(word)) return
  key = f_lower(word(1:k-1))
  val = word(k+1:)

end subroutine s_split_key


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_task_line(task) result(line)

! ==== Description
!! The task written as a line, so that it can be edited and fed back to `s_apply_line`.

! ==== Declarations
  type(ftsk_typ_task), intent(in)  :: task   !! the task
  character(len=:)   , allocatable :: line   !! task line
  character(len=12)                :: number !! a number as text
  character(len=:)   , allocatable :: note   !! note without line breaks
  integer                          :: i      !! loop index

! ==== Instructions

! ---- name and short fields

  ! the name comes first, then the fields that are set
  line = trim(task%name)
  if (task%priority .gt. 0) then
    write(number,'(I0)') task%priority
    line = line//' pr:'//trim(number)
  endif
  if (task%scope .gt. 0) then
    write(number,'(I0)') task%scope
    line = line//' sc:'//trim(number)
  endif
  if (f_date2key(task%date_d) .ne. 0) line = line//' due:'//f_date2str(task%date_d)
  if (task%time .ge. 0) line = line//' tim:'//f_time2str(task%time)
  if (task%progress .gt. 0 .and. task%progress .lt. 100) then
    write(number,'(I0)') task%progress
    line = line//' prog:'//trim(number)
  endif
  if (len_trim(task%tags(1)) .gt. 0) line = line//' tag:'//f_tag_text(task, 1000)
  if (len_trim(task%repeat) .gt. 0) line = line//' re:'//trim(task%repeat)

! ---- note (last, because it takes the rest of the line)

  ! the note is last because it takes the rest of the line; line breaks become spaces
  if (len_trim(task%note) .gt. 0) then
    note = trim(task%note)
    do i = 1, len(note)
      if (note(i:i) .eq. achar(10)) note(i:i) = ' '
    enddo
    line = line//' note:'//note
  endif

end function f_task_line


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_set_field(task, field, val, status)

! ==== Description
!! Sets one field (`ftsk modify REF field:val`). Fields: task, pr, sc, due, tim, prog, re,
!! tag (the column headings), note, complete, created and finished. The full words name,
!! priority, scope, progress, time and repeat work as well.
!! Dates accept everything `s_str2date` does. A time (four digits, HHMM, or none) needs a due
!! date, so write due before tim; due:none clears the time as well.

! ==== Declarations
  type(ftsk_typ_task), intent(inout) :: task                      !! task to change
  character(len=*)   , intent(in)    :: field                     !! field name, any case
  character(len=*)   , intent(in)    :: val                       !! new value as text
  integer            , intent(out)   :: status                    !! 0 = ok (task unchanged if not)
  integer(i4)                        :: date(3), number, today(3) !! parsed date, parsed number, today
  integer                            :: n                         !! number of tags
  logical                            :: flag                      !! parsed yes/no

! ==== Instructions
  status = 0
  ! the field name decides which part of the task is set
  select case (f_lower(field))

  ! ---- text fields
  case ('task', 'name')
    if (len_trim(val) .eq. 0 .or. len_trim(val) .gt. len(task%name)) then
      status = 1
    else
      task%name = trim(val)
    endif
  case ('note')
    if (len_trim(val) .gt. len(task%note)) then
      status = 1
    else
      task%note = trim(val)
    endif

  ! ---- numbers
  case ('pr', 'priority')
    call s_parse_int(val, 0, 3, number, status)
    if (status .eq. 0) task%priority = number
  case ('sc', 'scope')
    call s_parse_int(val, 0, 3, number, status)
    if (status .eq. 0) task%scope = number
  ! progress 100 finishes the task and sets the finish date
  case ('prog', 'progress')
    call s_parse_int(val, 0, 100, number, status)
    if (status .eq. 0) then
      task%progress = number
      task%complete = number .eq. 100
      if (task%complete) call s_today(task%date_f)
    endif

  ! ---- finished or not
  case ('complete')
    ! setting complete also sets progress and the finish date
    call s_parse_boolean(val, flag, status)
    if (status .eq. 0) then
      task%complete = flag
      if (flag) then
        task%progress = 100
        call s_today(today)
        task%date_f = today
      else
        if (task%progress .eq. 100) task%progress = 0
        task%date_f = 0
      endif
    endif

  ! ---- dates
  ! dates: the due date of none removes the time as well
  case ('created', 'due', 'finished')
    call s_str2date(val, date, status)
    if (status .eq. 0) then
      select case (f_lower(field))
      case ('created');  task%date_i = date
      case ('finished'); task%date_f = date
      case default
        task%date_d = date
        ! no date, no time
        if (f_date2key(date) .eq. 0) task%time = -1
      end select
    endif

  ! ---- time of day (only with a due date)
  case ('tim', 'time')
    call s_str2time(val, number, status)
    ! a time needs a due date
    if (status .eq. 0 .and. number .ge. 0 .and. f_date2key(task%date_d) .eq. 0) status = 1
    if (status .eq. 0) task%time = number

  ! ---- tags and repeat
  case ('tag')
    task%tags = ''
    call s_split_list(val, n, task%tags, status)
  case ('re', 'repeat')
    call s_parse_repeat(val, task%repeat, status)

  case default
    status = 1
  end select

end subroutine s_set_field


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_parse_repeat(text, rep, status)

! ==== Description
!! Reads how often a task repeats: a number and d, w, m or y (1d, 2d, 1w, 3m, 1y ...),
!! or none. It is stored in a normal form (lower case, no leading zeros).

! ==== Declarations
  character(len=*) , intent(in)  :: text   !! text to read
  character(len=*) , intent(out) :: rep    !! normal form, blank for none
  integer          , intent(out) :: status !! 0 = ok, 1 = not understood
  integer(i4)                    :: k      !! number of units
  character(len=1)               :: unit   !! d, w, m or y
  character(len=12)              :: number !! k as text

! ==== Instructions
  ! none or empty text means no repeat
  rep = ''
  status = 0
  if (len_trim(text) .eq. 0 .or. f_lower(trim(adjustl(text))) .eq. 'none') return
  call s_str2period(text, k, unit, status)
  ! the number of periods is limited
  if (status .eq. 0 .and. (k .lt. 1 .or. k .gt. 999)) status = 1
  if (status .ne. 0) return
  write(number,'(I0)') k
  rep = trim(number)//unit

end subroutine s_parse_repeat


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_parse_int(val, lo, hi, number, status)

! ==== Description
!! Reads an integer between lo and hi. Unlike a bare list-directed read, "3 abc" and
!! "2.5" are rejected.

! ==== Declarations
  character(len=*), intent(in)  :: val    !! text to read
  integer         , intent(in)  :: lo, hi !! smallest and largest accepted value
  integer(i4)     , intent(out) :: number !! the number
  integer         , intent(out) :: status !! 0 = ok
  integer                       :: ios    !! read status

! ==== Instructions
  ! the number has to be digits within the range
  number = 0
  status = 1
  if (len_trim(val) .eq. 0 .or. len_trim(val) .gt. 9) return
  if (.not. f_all_digits(trim(adjustl(val)))) return
  read(val,*,iostat=ios) number
  if (ios .ne. 0) return
  if (number .ge. lo .and. number .le. hi) status = 0

end subroutine s_parse_int


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_parse_boolean(val, flag, status)

! ==== Description
!! Reads yes/no: true, t, yes, y, 1 or false, f, no, n, 0 (any case).

! ==== Declarations
  character(len=*), intent(in)  :: val    !! text to read
  logical         , intent(out) :: flag   !! the answer
  integer         , intent(out) :: status !! 0 = ok

! ==== Instructions
  status = 0
  ! accepted spellings of true and false
  select case (f_lower(trim(adjustl(val))))
  case ('true', 't', 'yes', 'y', '1'); flag = .true.
  case ('false', 'f', 'no', 'n', '0'); flag = .false.
  case default; flag = .false.; status = 1
  end select

end subroutine s_parse_boolean


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_split_list(text, n, words, status)

! ==== Description
!! Splits "a, b,c" into words (blank entries are skipped).

! ==== Declarations
  character(len=*), intent(in)    :: text           !! comma separated text
  integer         , intent(out)   :: n              !! number of words
  character(len=*), intent(inout) :: words(:)       !! the words
  integer         , intent(out)   :: status         !! 1 = too many words, or one is too long
  integer                         :: i, start, last !! loop index, start of word, end of text

! ==== Instructions
  status = 0
  n = 0
  last = len_trim(text)
  start = 1
  ! split at commas and trim the words
  do i = 1, last + 1
    ! a word ends at a comma or at the end of the text
    if (i .le. last) then
      if (text(i:i) .ne. ',') cycle
    endif
    if (len_trim(text(start:i-1)) .gt. 0) then
      n = n + 1
      if (n .gt. size(words) .or. len_trim(adjustl(text(start:i-1))) .gt. len(words(1))) then
        status = 1
        return
      endif
      words(n) = adjustl(text(start:i-1))
    endif
    start = i + 1
  enddo

end subroutine s_split_list


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_tag_text(task, width) result(text)

! ==== Description
!! The tags joined by commas ("work,writing"). If longer than `width` the text is cut
!! and ends with "~".

! ==== Declarations
  type(ftsk_typ_task), intent(in)  :: task  !! the task
  integer            , intent(in)  :: width !! longest text wanted
  character(len=:)   , allocatable :: text  !! tags as text
  integer                          :: i     !! loop index

! ==== Instructions
  text = ''
  ! join the tags with commas
  do i = 1, c_max_tag
    if (len_trim(task%tags(i)) .eq. 0) cycle
    if (len(text) .gt. 0) text = text//','
    text = text//trim(task%tags(i))
  enddo
  ! too long: cut and mark with a tilde
  if (len(text) .gt. width) text = text(1:width-1)//'~'

end function f_tag_text


! ==================================================================== !
! -------------------------------------------------------------------- !
function f_has_tag(task, tag) result(has)

! ==== Description
!! True if the task carries the tag (ignoring case).

! ==== Declarations
  type(ftsk_typ_task), intent(in) :: task !! the task
  character(len=*)   , intent(in) :: tag  !! the tag
  logical                         :: has  !! carried?
  integer                         :: i    !! loop index

! ==== Instructions
  has = .false.
  ! the comparison ignores the case
  if (len_trim(tag) .eq. 0) return
  do i = 1, size(task%tags)
    if (f_lower(trim(task%tags(i))) .eq. f_lower(trim(tag))) then
      has = .true.
      return
    endif
  enddo

end function f_has_tag

end module ftsk_lin
