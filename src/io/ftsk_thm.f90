module ftsk_thm

! |--------------------------------------------------------------------|
! | ftsk - fortran task manager                                        |
! |                                                                    |
! | about                                                              |
! | -----                                                              |
! | Themes: the colours of the programs, all in one file.             |
! |   <base>/palettes.json                                             |
! |   {"my-theme": {"red": "e67d78", "bg": "383838"}, "other": {...}}  |
! | Each value is six hex digits (RRGGBB); a colour that is missing or |
! | not valid keeps its default. The two built-in themes (ftsk-pastels |
! | and ftsk-fortran) are written to the file the first time themes    |
! | are listed; edit it to change them or to add a theme. The theme    |
! | in use is named by the key "palette" in config.json (ftsk_fio).    |
! |                                                                    |
! | license : MIT                                                      |
! | author  : Sebastian G. Mutz (sebastian@mutz.science)               |
! |--------------------------------------------------------------------|

!! Theme files.

  ! load modules
  use :: ftsk_con, only: s_theme_reset, s_theme_set, s_theme_apply
  use :: ftsk_sys, only: s_make_dir
  use :: json_module, only: json_core, json_file, json_value

  ! basic options
  implicit none
  private

  ! declare public procedures
  public :: s_load_theme, s_list_themes, f_valid_theme

  ! the colours of a theme and the built-in themes (the keys are the names that the programs ask for)
  integer          , parameter :: n_keys                 = 12 !! colours in a theme
  character(len=9) , parameter :: keys(n_keys)           = [character(len=9) :: 'bg', 'bg_banner', 'bg_title', 'bg_head', &
              'bg_sel', 'fg', 'rule', 'orange', 'dim', 'red', 'yellow', 'cyan']
  character(len=12), parameter :: builtin_name(2)        = [character(len=12) :: 'ftsk-pastels', 'ftsk-fortran']
  character(len=6) , parameter :: builtin_hex(n_keys, 2) = reshape( [character(len=6) :: &
    ! ftsk-pastels: soft pastels on a neutral slate grey
    '383838', '5c7a7a', '48525e', '444444', '40454c', 'dcdccc', '6e6e6e', 'dfaf8f', '8f8f8f', 'e67d78', 'f5dc96', '8cd0d3', &
    ! ftsk-fortran: cool pastels on slate, with purple accents
    '2f3438', '734f96', '54396e', '3a4f5e', '4a5468', 'd8dee9', '5a6470', 'eab08e', '7f8a96', 'e08a95', 'ebcb8b', '9fb6e0'], &
    [n_keys, 2])

contains

! ==================================================================== !
! -------------------------------------------------------------------- !
function f_valid_theme(name) result(ok)

! ==== Description
!! True if `name` can be a theme name: 1 to 32 letters, digits, - and _ (it is a key of the file).

! ==== Declarations
  character(len=*), intent(in) :: name !! theme name
  logical                      :: ok   !! acceptable?
  integer                      :: i    !! loop index

! ==== Instructions
  ! names are one to 32 letters, digits, - or _
  ok = len_trim(name) .ge. 1 .and. len_trim(name) .le. 32
  if (.not. ok) return
  do i = 1, len_trim(name)
    if (index('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_', name(i:i)) .eq. 0) ok = .false.
  enddo

end function f_valid_theme


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_load_theme(base, name, status)

! ==== Description
!! Loads the theme `name` from <base>/palettes.json and makes it the current theme. A built-in
!! theme works without the file (or when the file does not have it). If there is no such
!! theme the default colours are used and status is 1. Colours that are not valid are skipped.

! ==== Declarations
  character(len=*), intent(in)  :: base     !! base directory
  character(len=*), intent(in)  :: name     !! theme name
  integer         , intent(out) :: status   !! 0 = ok, 1 = not found or invalid
  type(json_file)               :: file     !! the palettes file
  character(len=:), allocatable :: hex      !! one value
  integer                       :: i, b, st !! loop index, built-in theme, status
  logical                       :: exists   !! the file exists?
  logical                       :: found    !! key found?

! ==== Instructions
  status = 1
  call s_theme_reset()
  ! an unknown theme leaves the default colours
  if (.not. f_valid_theme(name)) return

! ---- the file

  inquire(file=trim(base)//'/palettes.json', exist=exists)
  if (exists) then
    ! the palettes file is read with json-fortran
    call file%initialize()
    call file%load(trim(base)//'/palettes.json')
    if (.not. file%failed()) then
      ! set every colour key that the theme has
      do i = 1, n_keys
        call file%get(trim(name)//'.'//trim(keys(i)), hex, found)
        if (found) then
          call s_theme_set(trim(keys(i)), hex, st)
          status = 0
        endif
      enddo
    endif
    call file%destroy()
  endif

! ---- otherwise a built-in theme

  if (status .ne. 0) then
    ! built-in themes are used if the file does not have the theme
    do b = 1, 2
      if (trim(builtin_name(b)) .eq. trim(name)) then
        do i = 1, n_keys
          call s_theme_set(trim(keys(i)), builtin_hex(i, b), st)
        enddo
        status = 0
      endif
    enddo
  endif
  ! turn the colours into escape codes
  call s_theme_apply()

end subroutine s_load_theme


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_list_themes(base, names)

! ==== Description
!! The names of the themes (the top-level keys of <base>/palettes.json), in alphabetical
!! order. If the file does not exist yet it is created with the two built-in themes.

! ==== Declarations
  character(len=*) , intent(in)               :: base       !! base directory
  character(len=64), allocatable, intent(out) :: names(:)   !! theme names
  type(json_file)                             :: file       !! the palettes file
  type(json_core)                             :: core       !! json-fortran core
  type(json_value) , pointer                  :: root, item !! root and one theme
  character(len=64)                           :: found(64)  !! names found
  character(len=:) , allocatable              :: key        !! name of one theme
  integer                                     :: i, j, n, m !! loop indices, numbers found, children
  logical                                     :: exists     !! the file exists?

! ==== Instructions

! ---- create the file with the built-in themes if there is none

  inquire(file=trim(base)//'/palettes.json', exist=exists)
  ! the first call creates the file
  if (.not. exists) call s_write_builtin(base)

! ---- the names of the top-level objects

  n = 0
  call file%initialize()
  call file%load(trim(base)//'/palettes.json')
  if (.not. file%failed()) then
    ! every top-level object is a theme
    call file%get_core(core)
    call file%get(root)
    call core%info(root, n_children=m)
    do i = 1, min(m, 64)
      call core%get_child(root, i, item)
      call core%info(item, name=key)
      if (f_valid_theme(key)) then
        n = n + 1
        found(n) = key
      endif
    enddo
  endif
  call file%destroy()

! ---- alphabetical order

  ! bubble sort of the names
  do i = 1, n - 1
    do j = 1, n - i
      if (lgt(found(j), found(j+1))) then
        key = trim(found(j))
        found(j) = found(j+1)
        found(j+1) = key
      endif
    enddo
  enddo
  allocate(names(n))
  if (n .gt. 0) names = found(1:n)

end subroutine s_list_themes


! ==================================================================== !
! -------------------------------------------------------------------- !
subroutine s_write_builtin(base)

! ==== Description
!! Creates <base>/palettes.json with the built-in themes.

! ==== Declarations
  character(len=*), intent(in) :: base   !! base directory
  type(json_file)              :: file   !! the palettes file
  integer                      :: i, b   !! loop index, theme
  integer                      :: status !! status of the directory

! ==== Instructions
  ! the folder has to exist
  call s_make_dir(trim(base), status)
  if (status .ne. 0) return
  call file%initialize()
  ! one entry per theme and colour key
  do b = 1, 2
    do i = 1, n_keys
      call file%add(trim(builtin_name(b))//'.'//trim(keys(i)), builtin_hex(i, b))
    enddo
  enddo
  call file%print(trim(base)//'/palettes.json')
  call file%destroy()

end subroutine s_write_builtin

end module ftsk_thm
