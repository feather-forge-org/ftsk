---
title: CLI
---

## Get and Install `FTSK`

This will install `FTSK`, which comes with a command line interface.

### Single Line Install

To skip building, install the ready-made package from the channel:

```sh
pixi global install -c https://prefix.dev/channels/@sebastian-mutz/feather-forge/ -c conda-forge ftsk
```

### Build, Run and Install (Pixi)

[Pixi](https://pixi.sh) provides the compiler, fpm and all other tools from conda-forge, so
nothing else needs to be installed. In the folder of the package:

```sh
pixi run update               # fetch or refresh the dependencies
pixi run build                # build ftsk
pixi run cli                  # run it (arguments are passed on, e.g. `pixi run cli list`)
pixi run install              # build and copy ftsk to ~/.local/bin
pixi run install /usr/local   # ... or to another prefix (/usr/local/bin)
```

`build`, `cli` and `install` run `update` first. The installed program finds its libraries
through the pixi environment of the package folder, so keep the folder after installing.

### Build, Run and Install (fpm)

Requires a Fortran compiler (gfortran), the [Fortran Package Manager](https://github.com/fortran-lang/fpm) and git (fpm fetches JSON-Fortran 9.3.1).

In the folder of the package, you can ...

1. ... build the package with:

    ```sh
    fpm build --profile release                      # compile only
    ```

2. ... run the package (without installation) with:

    ```sh
    fpm run --profile release -- list                # build if needed, then run from the build folder (arguments after `--`)
    ```

3. ... or install the package with:

    ```sh
    fpm install --profile release --prefix ~/.local  # build if needed, then copy ftsk to ~/.local/bin
    ```

### Supported Platforms

`FTSK` currently work on Linux distributions and macOS.



