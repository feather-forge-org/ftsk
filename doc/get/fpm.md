---
title: Build
---

# Build and Install (FPM)

This is a guide to building `FTSK` with the fortran package manager (`FPM`). You need a Fortran compiler (`GFortran` 13 or later was used) and the [Fortran Package Manager](https://fpm.fortran-lang.org/). You can get them through [conda](https://docs.conda.io) from `conda-forge`:

```bash
conda install -c conda-forge gfortran fpm
```

:::{note}
Basic `ftsk`, the Terminal User Interface (TUI), and Graphical User Interface (GUI) versions are offered as separate packages. You can jump to the appropriate installation section and ignore the others: 
- [FTSK](./build.md#install-ftsk): FTSK command line interface (`ftsk` command), 
- [FTSK-TUI](./build.md#install-ftsk-tui): FTSK with a terminal user interface, 
- [FTSK-GUI](./build.md#install-ftsk-gui): FTSK with a graphical user interface.
:::


## Install FTSK

Clone the git repository:

```bash
git clone https://github.com/sebastian-mutz/ftsk.git
```

Navigate to the `ftsk` folder and use fpm to build it.

```bash
cd ftsk
fpm build
```

FPM automatically downloads the only dependency, [json-fortran](https://github.com/jacobwilliams/json-fortran). To use `ftsk` as a command, put the built executable on your `PATH` or install it using the `fpm install` command.


## Install FTSK-TUI

`ftsk-tui` is a separate package, but you install it the exact same way as "vanilla FTSK". The TUI uses FTSK and lists it as a dependency that will be automatically downloaded and compiled when building the TUI with FPM.


Clone the git respository:
```bash
git clone https://github.com/sebastian-mutz/ftsk-tui.git
```

Navigate to the `ftsk-tui` folder and use fpm to build it.

```bash
cd ftsk-tui
fpm run
```

The TUI needs a POSIX terminal (Linux, macOS, WSL) with true colour. See the [TUI Page](../handbook/tui.md) for a guide on how to use it. FPM automatically downloads the only dependency, [json-fortran](https://github.com/jacobwilliams/json-fortran). To install it, put the built executable on your `PATH` or use the `fpm install` command.


## Install FTSK-GUI

`ftsk-gui` is a separate package, but you install it the exact same way as "vanilla FTSK". The GUI uses FTSK and lists it as a dependency that will be automatically downloaded and compiled when building the GUI with FPM.


Clone the git respository:
```bash
git clone https://github.com/sebastian-mutz/ftsk-gui.git
```

Navigate to the `ftsk-gui` folder and use fpm to build it.

```bash
cd ftsk-gui
fpm run
```

FPM automatically downloads the dependencies [json-fortran](https://github.com/jacobwilliams/json-fortran) and [qt-fortran](https://github.com/jacobwilliams/qt-fortran). To install it, put the built executable on your `PATH` or use the `fpm install` command.






