import os, sys
import pydata_sphinx_theme

# -- General configuration ------------------------------------------------

project = "FTSK"
author = "Sebastian G. Mutz"
year = '2026'
copyright = '{0}, {1}'.format(year, author)

# sphinx extensions
extensions = [
    "myst_parser",
    "sphinx_fortran_domain",
    "sphinx_design",
    "sphinx.ext.intersphinx",
]

# Markdown support
source_suffix = {
    ".rst": "restructuredtext",
    ".md": "markdown",
}

# Entry point, relative to the Sphinx source directory (doc/)
root_doc = "index"

# MyST configuration
myst_enable_extensions = [
    "colon_fence",
    "deflist",
]
myst_heading_anchors = 3

# Fortran source discovery (all subfolders are searched): the library ftsk and the
# full-screen interface ftsk-tui, which sits next to it
fortran_sources = [
    "../src",
    "../../ftsk-tui/src",
]

fortran_doc_chars = [">", "!"]

# -- Options for HTML output ----------------------------------------------

html_theme = "pydata_sphinx_theme"
html_logo = "media/logo/FTSK_light.svg"
html_favicon = "media/logo/FTSK_icon.svg"

html_theme_options = {
    "pygments_light_style": "nord",
    "pygments_dark_style": "nord",
    "show_prev_next": False,
    "sidebar_includehidden": True,
    "collapse_navigation": True,
    "show_nav_level": 0,
    "navigation_depth": 3,
    "logo": {
       "image_light": "media/logo/FTSK_light.svg",
       "image_dark": "media/logo/FTSK_dark.svg",
    },
    "icon_links": [
        {
            "name": "GitHub",
            "url": "https://github.com/sebastian-mutz/ftsk",
            "icon": "fa-brands fa-github",
        },
    ],
}

# These folders are copied to the documentation's HTML output
html_static_path = ['_static']

# These paths are relative to html_static_path
html_css_files = ['css/style.css']

# Exclude generated files
exclude_patterns = [
    "_build",
    "sphinx/_build",
]

suppress_warnings = [
    "myst.xref_missing",
    "myst.header",
]

# title
html_title = '%s' % (project)
