---
title: GUI
---

# Graphical User Interface (GUI)

:::{note}
Information about `task line` construction, filter and sorting options, date formats, data storage, etc. are relevant to all interfaces and therefore provided in the general [FTSK Reference](./ref.md).
:::


## Task Cards

In several of the tabs, described below, tasks are listed as cards or rows with a **tick box** on the left. Ticking it finishes the task and moves it to the archive. Finishing a repeating task will create the next in the cycle. In the archive the boxes are ticked and cannot be changed. Archived tasks can only be deleted. The tasks are read again and updated whenever a tab is opened, so tasks changed outside the software (e.g., by editing the files or creating a new task with the command line `ftsk`) will show up.


## Window Tabs

### Dashboard 

The dashboard shows a title with the counts of open, overdue and due-today tasks, then two columns and a field below:

- Left: OVERDUE, DUE TODAY and UPCOMING (THIS WEEK), the five tasks due in the next seven days with the highest score and how many more there are. 
- Right: OTHER, the tasks with no due date or due later than this week, the five with the highest score and how many more there are.
- Below: A prompt line to add a task quickly, using `FTSK` task line construction rules (see "CHEAT SHEET" in the Info tab).

Each task is a card showing dots first. The number of dots (1-3) represent the scope of the task while the colour of the dots represent the priority (red = 1/high, yellow=2/medium, grey=3/low). Then, the cards show the task name and the due date in brackets.

![The FTSK-GUI Dashboard](../media/screens/gui_dashboard.png)


### Tasks 

There are three sections: TASK LIST, TASK DETAILS and ADD OR MODIFY TASK:

- TASK LIST: The list has column headings PR/SC (priority and scope), TASK (task name), DUE (due date), TIM (due time), PROG (progress), RE (repeat), TAG (tag). (In the archive, they have the headings FINISHED (the date the task was completed) and TAG). At the top, you can switch views between **Active** / **Archive** tasks, **Sort** the list (by `due`, `pr`, `tag`, or `score`) and filter lists (empty or `none` clears the filter). For details on accepted filters, please see the `FTSK` documentation. 
- TASK DETAILS: When a task card is selected, the details of the selected task show up here. These are the details as stored in the file on your computer.
- ADD OR MODIFY TASK: The line is **New task:** (button **Add**, or Enter) when nothing is selected, and **Modify task:** (button **Save**, or Enter) with the line of the selected task when a task is selected; **Delete** deletes the selected task after a question, and **New** (set apart at the end) goes back to a new task. In the archive the edit bar is replaced by **Delete** and **Clear archive**. The coloured **Add field** buttons (priority, scope, due, time, progress, tag, repeat, note; each shows the accepted values) add the short form (`pr:` `sc:` `due:` `tim:` `prog:` `tag:` `re:` `note:`) to the task line above.

![The FTSK-GUI Dashboard](../media/screens/gui_tasks.png)


### Calendar 

This tab has a 2 column layout with the CALENDAR and TASK DETAILS on the left, and DAY VIEW on the right:

- CALENDAR: This shows the month as a grid, days with open tasks are bold yellow, today's date is framed, and the selected date is highlighted. `<`, `>` lets you move through the month and **Today** jumpts to today's date.
- TASK DETAILS: This is the same field as in the tasks tab. It shows the details of the currently selected task.
- DAY VIEW: The column shows the open tasks of the selected day as cards in a day view of 2 hour slots (00:00 at the top, 24:00 at the bottom). Tasks without a time of day are in the "all day" slot at the top. Tasks are sorted by time, based on the time (HHMM) attribute. The task cards are identical to those shows on teh dashboard. They are selectable and can be finished by ticking the box left of the card.. 

![The FTSK-GUI Dashboard](../media/screens/gui_calendar.png)


### Config 

The configuration tab lets you set the **User Directory** (a full path; existing task files are not moved). **Theme** lets you select a colour theme. This changes the colours of the task text (priority, overdue, due dates, field names, dim text) and the headings. The first entry, "System Colours", simply uses your system's theme for the entire interface. The themes are stored in `palettes.json`, the same as in `ftsk` and `ftsk-tui`. The choice of themes is saved in `config.json`, so all three use it. 

![The FTSK-GUI Dashboard](../media/screens/gui_config.png)

The windows below demonstrate two example themes: `ftsk-pastels-light` (left) and `ftsk-petrol` (right).

![The FTSK-GUI Dashboard](../media/screens/gui_themes.png)


### Info 

ABOUT FTSK: This displays some general information about the software.
CHEAT SHEET: This is a "cheat sheet" of the keywords for a task line (keyword, short form, meaning, possible values). 

![The FTSK-GUI Dashboard](../media/screens/gui_info.png)

