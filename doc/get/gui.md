---
title: GUI
---

## Get and Install `FTSK-GUI`

### Single Line Install

To skip building, install the ready-made package from the channel:

```sh
pixi global install -c https://prefix.dev/channels/@sebastian-mutz/feather-forge/ -c conda-forge ftsk-gui
```

### Build, Run and Install (Pixi)

[Pixi](https://pixi.sh) provides the compiler, fpm and all other tools from conda-forge, so
nothing else needs to be installed. In the folder of the package:

```sh
pixi run update               # fetch or refresh the dependencies
pixi run build                # build ftsk-gui
pixi run gui                  # run it
pixi run install              # build and copy ftsk-gui to ~/.local/bin
pixi run install /usr/local   # ... or to another prefix (/usr/local/bin)
```

`build`, `gui` and `install` run `update` first. The installed program finds its libraries
through the pixi environment of the package folder, so keep the folder after installing.


### Build, Run and Install (FPM)

Requires a Fortran compiler (gfortran), a C++ compiler (for the shim of qt-fortran), Qt 6.7 or newer (older versions are too old for qt-fortran), Python, the [Fortran Package Manager](https://github.com/fortran-lang/fpm) and git (fpm fetches `ftsk` and qt-fortran).

In the folder of the package, set up with the commands:

```sh
fpm update                                                              # fetch the dependencies (once, or to refresh them)
eval "$(python build/dependencies/qt-fortran/tools/fpm_qt.py --env)"    # Qt paths, for this shell only
```

You can then ...

1. ... build the package with:

    ```sh
    fpm build --profile release                      # compile only
    ```

2. ... run the package (without installation) with:

    ```sh
    fpm run --profile release                        # build if needed, then run from the build folder
    ```

3. ... or install the package with:

    ```sh
    fpm install --profile release --prefix ~/.local  # build if needed, then copy ftsk-gui to ~/.local/bin
    ```


### Use FTSK-GUI

Once installed, you simply run the command `ftsk-gui` or select the app from your app launcher.


### Supported Platforms

`FTSK-GUI` currently work on Linux distributions and macOS.



