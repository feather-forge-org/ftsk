---
title: "Development"
---

# Development

These pages are for developers looking to contribute to `FTSK` or build their own applications on top of it. They include a guide to `FTSK`'s public API (Application Programming Interface), the interface for programmes using ftsk as a library, and the automatically generated documentation for core modules. The command line interface (CLI) and terminal user interface (TUI) use these interfaces and demonstrate working examples of how to use them in your own application.

## General Information

Follow these links for information on [how to contribute](general/CONTRIBUTING.md), our [code of conduct](general/CODE_OF_CONDUCT.md), and [licence](general/LICENCE.md).

## Use FTSK for Your Project

You use `FTSK` like any other Fortran library. If you use the fortran package manager (`FPM`), you simply add the library as a dependency in your `fpm.toml`:

```toml
[dependencies]
ftsk = { git = "https://github.com/sebastian-mutz/ftsk.git" }
```

Then, you use the one public module:

```fortran
program demo
  use :: ftsk_api
  implicit none
  integer(ftsk_i4) :: id
  integer          :: status
  character(len=200) :: msg

  call ftsk_load_config()
  call ftsk_add_task('Write report pr:2 due:fri', id, status, msg)
end program demo
```

## API Reference

Everything is provided by one module, `ftsk_api`. Every name starts with `ftsk_`, and each procedure is a generic interface. The interfaces are grouped into six sections:

- `FIO`: Files, i/o, setup and storage (task directory, colours, read/write files). Read more [here](api/fio.md).
- `TSK`: Tasks (add, read, save, finish, delete). Read more [here](api/tsk.md).
- `LIN`: Task lines (the one-line input format and its keywords). Read more [here](api/lin.md).
- `QRY`: Queries (filters, sort orders, score). Read more [here](api/qry.md).
- `DAT`: Dates and times (day numbers, periods, time). Read more [here](api/dat.md).
- `ROW`: Rows (one-line display of a task). Read more [here](api/row.md).

## Autodocumentation

In addition to the API reference, the autodocs for `FTSK` may also be useful if you consider building on this library or contributing to it. 
The Interfaces with the prefix `ftsk_` are part of the public API and provided through the [ftsk_api module](autodoc/ftsk_api.rst).


```{toctree}
:maxdepth: 1
:hidden:
:caption: General Information

general/CONTRIBUTING
general/CODE_OF_CONDUCT
general/LICENCE
```


```{toctree}
:maxdepth: 1
:hidden:
:caption: API Reference

api/fio
api/tsk
api/lin
api/qry
api/dat
api/row
```

```{toctree}
:maxdepth: 1
:hidden:
:caption: Autodocumentation

autodoc/ftsk_api
autodoc/ftsk_typ
autodoc/ftsk_fio
autodoc/ftsk_tsk
autodoc/ftsk_lin
autodoc/ftsk_qry
autodoc/ftsk_dat
```

