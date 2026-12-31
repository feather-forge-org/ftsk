FTSK - Fast Task
================

.. image:: media/logo/FTSK_icon.svg
   :alt: FTSK Logo
   :width: 128px
   :align: left

``FTSK - Fast Task`` is Free and Open-Source Software (FOSS) that lets you manage your tasks efficiently. It is fast, lightweight, clutter-free, versatile, and powered by ``Fortran``. You can use it from the command line, a terminal interface, or graphical user interface. Tasks are captured in a single line of text (the ``task line``). Everything is stored in simple ``.json`` files. Its public application programming interface (API) lets you use ``ftsk`` in your own software!


Key Features
------------

 - **Fast, lightweight, and clutter-free**. It doesn't get in your way of getting things done.
 - **One-line task entry**. (E.g., ``Feed Lucy report due:fri tag:birb`` or its short forms ``Feed Lucy @fri +birb``).
 - **Fast views**: Filter and sort by task attributes (e.g., due date, priority, progress, tags, repeating events).
 - **Open**: Open-source, plain JSON file storage, and a public API to build your own software around ``ftsk``!
 - **Modern**: Plain modern Fortran with; it uses `json-fortran <https://github.com/jacobwilliams/json-fortran>`__ and is offered as an `FPM <https://fpm.fortran-lang.org/>`__ package.
 - **Pick your interface**: Command line, terminal interface, graphical user interface, or all at once!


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


Aims and Scope
--------------

The aim is to create a clutter-free task manager that is quick to use and easy to build on. All tasks can be entered and summarised in a single, short, and understandable line of text (the ``task line``). The public API allows you to use its functionality in your own project. The versions with terminal and graphical user interfaces (``ftsk-tui`` and ``ftsk-gui``) are examples of applications that use ``ftsk``'s API.


Background
----------

``FTSK`` started as a minimal command line task manager, written in ``FORTRAN`` (by Sebastian G. Mutz while working on his doctoral thesis) and later migrated to modern ``Fortran``. This is a re-implementation that adds more features, interfaces, and ways to use it.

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

