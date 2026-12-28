FTSK - Fast Tasks
=================

``FTSK`` is Free and Open-Source Software (FOSS) that lets you manage your tasks efficiently. It is fast, lightweight, clutter-free, versatile, and powered by ``Fortran``. You can use it from the command line, from a terminal interface, or a graphical user interface.

Get Started
-----------

.. grid:: 1 2 3 4
   :gutter: 4

   .. grid-item-card:: Get FTSK!
      :img-top: media/fig/FTSK_get.svg
      :img-alt: Get FTSK!
      :link: get/index
      :link-type: doc

      There are several ways to get and install the ``FTSK`` task manager. You will find instructions for building and installing here.

   .. grid-item-card:: Handbook
      :img-top: media/fig/FTSK_handbook.svg
      :img-alt: Handbook
      :link: handbook/index
      :link-type: doc

      This is the manual for the software. It includes a quick start, a list of commands, and a guide to the terminal user interface.

   .. grid-item-card:: Development
      :img-top: media/fig/FTSK_dev.svg
      :img-alt: For Developers
      :link: dev/index
      :link-type: doc

      Here you find API description and autodocumentation for key ftsk modules - as needed by those building ftsk into other programmes.


Description
-----------

`FTSK` is a minimalist task manager written in plain Fortran. Tasks are added in one line (name, priority, due date, time, tags and more), listed in the terminal, and stored as JSON. The documentation covers two packages: `ftsk` (the library and the command line) and `ftsk-tui` (a full-screen interface with tabs, a calendar and an archive, built on the library and using the same files).

Key features
............

 - Fast, minimal, clutter-free, offline.
 - One-line task entry. E.g., ``ftsk new Write report pr:2 due:fri tim:1400 tag:work`` or its short forms ``ftsk new Write report :2 @fri _1400 +work``.
 - Fast views: lists, a dashboard with overdue, due today and upcoming tasks, filters, and sort by due date, priority, tag or score.
 - Repeating tasks (``re:1w``), a one-way archive, and optional time of day.
 - Plain JSON storage (one ``tasks.json`` and one ``archive.json``).
 - Plain Fortran with one dependency (`json-fortran <https://github.com/jacobwilliams/json-fortran>`__); offered as an `FPM <https://fpm.fortran-lang.org/>`__ package.
 - A public interface (``ftsk_api``) so that other programs, like the TUI, can be built on top of it.
 - A terminal user interface (``ftsk-tui``) and graphical user interface (``ftsk-gui``) built on top of ``ftsk`` offer a different experience.

Aims and Scope
..............

The aim is to create a clutter-free task manager that is quick to use and easy to build on. All tasks can be entered and summarised in a single, short, and understandable line of text (the `task line`). The public API allows you to use its functionality in your own project. The versions with terminal and graphical user interfaces (`ftsk-tui` and `ftsk-gui`) are examples of applications that use `ftsk`'s API.


Background
..........

`FTSK` started as a minimal command line task manager, written in `FORTRAN` (by Sebastian G. Mutz during his PhD) and later migrated to modern `Fortran`. This is a re-implementation that adds more features and public interfaces, so application can be built on top of it.

.. toctree::
   :hidden:
   :caption: Download
   :maxdepth: 1

   get/index

.. toctree::
   :hidden:
   :caption: Handbook
   :maxdepth: 1

   handbook/index

.. toctree::
   :hidden:
   :caption: API
   :maxdepth: 1

   dev/index

