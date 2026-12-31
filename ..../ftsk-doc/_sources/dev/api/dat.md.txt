---
title: "DAT: Dates and Times"
---

# DAT: Dates and Times

This is the API documentation for all procedures that handle dates, day numbers, periods and times of day.

## Today

### `ftsk_today`

#### Description
Today's date from the clock (read on every call).

#### Syntax
`call ftsk_today(date)`

#### Parameters
None.

#### Returns
`date`: A rank-1 array with 3 elements of type `integer(ftsk_i4)`. Year, month, day.


## Date to Day Number

### `ftsk_date2num`

#### Description
Returns the Julian day number of a date. 

#### Syntax
`n = ftsk_date2num(date)`

#### Parameters
`date`: A rank-1 array with 3 elements of type `integer(ftsk_i4)`. Year, month, day.

#### Returns
A scalar of type `integer(ftsk_i4)`. The day number.


## Day Number to Date

### `ftsk_num2date`

#### Description
Returns the date of a Julian day number. This is the inverse of `ftsk_date2num`.

#### Syntax
`date = ftsk_num2date(n)`

#### Parameters
`n`: A scalar of type `integer(ftsk_i4)`. The day number.

#### Returns
A rank-1 array with 3 elements of type `integer(ftsk_i4)`: year, month, day.


## Text to Date

### `ftsk_str2date`

#### Description
Reads a date from text: YYYY-MM-DD, today, tomorrow, yesterday, a weekday (mon ... sun, friday; always the NEXT such day, never today), +Nd +Nw +Nm +Ny (from today), -Nd -Nw -Nm -Ny (back from today), or none (an all-zero date).

#### Syntax
`call ftsk_str2date(text, date, status[, ref])`

#### Parameters
`text`: A scalar of type `character(len=*)`. The text.

`ref`: A rank-1 array with 3 elements of type `integer(ftsk_i4)`. 

#### Returns
`date`: A rank-1 array with 3 elements of type `integer(ftsk_i4)`: year, month, day.

`status`: A scalar of type `integer`. 0 = ok, 1 = not understood.


## Date to Text

### `ftsk_date2str`

#### Description
A date as YYYY-MM-DD; an empty string for a date that is not set.

#### Syntax
`text = ftsk_date2str(date)`

#### Parameters
`date`: A rank-1 array with 3 elements of type `integer(ftsk_i4)`: year, month, day.

#### Returns
An allocatable scalar of type `character(len=:)`. 


## Text to Time

### `ftsk_str2time`

#### Description
Reads a time of day written as exactly four digits, HHMM (0000 to 2359). An empty text or none gives -1 (not set). Returns the time as an integer.

#### Syntax
`call ftsk_str2time(text, time, status)`

#### Parameters
`text`: A scalar of type `character(len=*)`. The text, e.g. 1400.

#### Returns
`time`: A scalar of type `integer(ftsk_i4)`. The time as HHMM (1400), -1 = not set.

`status`: A scalar of type `integer`. 0 = ok, 1 = not a time.


## Time to Text

### `ftsk_time2str`

#### Description
Returns the time as text (passed as a four digit integer in format HHMM); an empty string for a time that is not set (-1). 

#### Syntax
`text = ftsk_time2str(time)`

#### Parameters
`time`: A scalar of type `integer(ftsk_i4)`. The time as HHMM, -1 = not set.

#### Returns
An allocatable scalar of type `character(len=:)`. The text.


## Date Key

### `ftsk_date2key`

#### Description
Returns a key; an integer that sorts like the date (0 for a date that is not set). You can use it to ask "is a date set?" (`ftsk_date2key(date) .ne. 0`) or to compare dates.

#### Syntax
`key = ftsk_date2key(date)`

#### Parameters
`date`: A rank-1 array with 3 elements of type `integer(ftsk_i4)`: year, month, day.

#### Returns
A scalar of type `integer(ftsk_i4)`. 


## Weekday Abbreviation

### `ftsk_num2abb`

#### Description
Returns the three-letter weekday name (Mon, Tue ...) of a day number.

#### Syntax
`abbr = ftsk_num2abb(n)`

#### Parameters
`n`: A scalar of type `integer(ftsk_i4)`. The (Julian) day number.

#### Returns
A scalar of type `character(len=3)`. The weekday name.


## Weekday

### `ftsk_weekday`

#### Description
Returns the weekday of a day number: 1 = Monday ... 7 = Sunday.

#### Syntax
`w = ftsk_weekday(n)`

#### Parameters
`n`: A scalar of type `integer(ftsk_i4)`. The (Julian) day number.

#### Returns
A scalar of type `integer(ftsk_i4)`. 1 to 7.


## Days in Month

### `ftsk_days_in_month`

#### Description
Returns the number of days in a month. Leap years are considered.

#### Syntax
`n = ftsk_days_in_month(y, m)`

#### Parameters
`y`: A scalar of type `integer(ftsk_i4)`. The year.

`m`: A scalar of type `integer(ftsk_i4)`. The month, 1 to 12.

#### Returns
A scalar of type `integer(ftsk_i4)` with value in the range of 28 to 31.


## Valid Date

### `ftsk_valid_date`

#### Description
True if the date exists (year 1 to 9999).

#### Syntax
`ok = ftsk_valid_date(date)`

#### Parameters
`date`: A rank-1 array with 3 elements of type `integer(ftsk_i4)`. Year, month, day.

#### Returns
A scalar of type `logical`.


## Add Period

### `ftsk_add_period`

#### Description
A date plus k days (d), weeks (w), months (m) or years (y). Months and years clamp the day to the target month (31 Jan + 1 month = 28 or 29 Feb).

#### Syntax
`later = ftsk_add_period(date, unit, k)`

#### Parameters
`date`: A rank-1 array with 3 elements of type `integer(ftsk_i4)`: year, month, day.

`unit`: A scalar of type `character(len=1)`. D, w, m or y.

`k`: A scalar of type `integer(ftsk_i4)`. How many (negative goes back).

#### Returns
A rank-1 array with 3 elements of type `integer(ftsk_i4)`. The new date.


## Add Months

### `ftsk_add_months`

#### Description
A date plus k months; the day is adjusted to the length of the target month.

#### Syntax
`later = ftsk_add_months(date, k)`

#### Parameters
`date`: A rank-1 array with 3 elements of type `integer(ftsk_i4)`: year, month, day.

`k`: A scalar of type `integer(ftsk_i4)`. Months to add (negative goes back).

#### Returns
A rank-1 array with 3 elements of type `integer(ftsk_i4)`. The new date.


## Lower Case

### `ftsk_lower`

#### Description
Text in lower case (letters A-Z only). This is used comparing what the user typed with a reference string.

#### Syntax
`out = ftsk_lower(s)`

#### Parameters
`s`: A scalar of type `character(len=*)`. The text.

#### Returns
A scalar of type `character(len=len(s)`. )  the text in lower case.

