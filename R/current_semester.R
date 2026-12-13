###########################################################################
## Project: MACSI Seminar webpage
## Script purpose: say which semester is the "current" one
###########################################################################

# When a new semester starts, change these two lines (and nothing else here).
# They control:
#   - the timetable on the home page (index.qmd)
#   - the printable timetable page (timetable.qmd, served at /timetable)
#   - the calendar file calendar/macsi-seminar-series.ics (built by R/build.R)
#
# The csv file is created by R/build.R from a sheet of
# "data/MACSI seminar series.xlsx", so make sure build.R also has a
# create_timetable_csv() call for the new semester's sheet.

current_semester_label <- "AY 2026-2027 Semester 1"
current_semester_csv   <- "data/AY26-27_sem_1_timetable.csv"

# Location shown in the calendar for every seminar. To give one seminar a
# different room, add a "location" column to the spreadsheet and fill that row.
seminar_location <- "Room A2002, University of Limerick"
