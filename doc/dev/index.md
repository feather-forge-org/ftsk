---
title: "Development"
---

# Development

These pages are for developers looking to contribute to `FTSK` or build their own applications on top of it. They include a guide to `FTSK`'s public API (Application Programming Interface), the interface for programmes using ftsk as a library, and the automatically generated documentation for core modules. The command line interface (CLI) and terminal user interface (TUI) use these interfaces and demonstrate working examples of how to use them in your own application.


## General Information

Follow these links for information on [how to contribute](general/CONTRIBUTING.md), our [code of conduct](general/CODE_OF_CONDUCT.md), and [licence](general/LICENCE.md).


## Using the FTSK API

`FTSK` also offers a public API, so you can build your own apps around its functionality. To do so, add `ftsk` as an fpm dependency in your fpm.toml file:

```toml
[dependencies]
ftsk = { git = "https://github.com/sebastian-mutz/ftsk.git" }
```

In your code, `use :: ftsk_api`. That module (`src/ui/ftsk_api.f90`) is the interface, and the only one you need: every name starts with `ftsk_` (to avoid name conflicts) and is a generic interface. Every interface is documented in that file (what it does, the call, each argument with intent and type). Nothing in it prints; errors come back in `status` (and `msg`).

The command line interface (`ftsk_cli`) uses only `ftsk_api`, so it is a working example. 

### Hints

- Call `ftsk_load_config` or `ftsk_set_task_directory` first. With `persist = .false.` the user's `config.json` is not touched.
- Every call reads and writes the JSON files; there is no in-memory handle and no locking, so two programs changing the tasks at the same moment can lose an update (the files themselves are replaced whole, never half-written).
- Lists that come back (`tasks`, `found`) are allocated by the procedure. Day numbers are Julian day numbers, weekdays run 1 (Monday) to 7 (Sunday), a date that is all zero is "not set".
- `ftsk_fio` writes a line to standard error when a file cannot be read or written.
- The row procedures and the terminal codes are part of the interface so that programs built on the library can print the same rows as the command line; a program that does not print to a terminal can ignore them.
- `test/test_api.f90` shows the main groups in use.

For detailed API documentation, see the associated docs.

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

