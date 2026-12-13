###########################################################################
## Project: MACSI Seminar webpage
## Script purpose: helper function and packages
## Author: David JP O'Sullivan
###########################################################################


# load packages -----------------------------------------------------------

library(readxl)
library(dplyr)
library(purrr)
library(janitor)
library(lubridate)
library(readr)
library(glue)
library(quarto)
library(stringr)
library(calendar)
library(flextable)

# general functions -------------------------------------------------------

# Define a custom function to add ordinal suffix to days
add_ordinal_suffix <- function(day) {
  if (day %% 10 == 1 && day %% 100 != 11) {
    return(paste0(day, "st"))
  } else if (day %% 10 == 2 && day %% 100 != 12) {
    return(paste0(day, "nd"))
  } else if (day %% 10 == 3 && day %% 100 != 13) {
    return(paste0(day, "rd"))
  } else {
    return(paste0(day, "th"))
  }
}

# Function to format dates in a custom format
formatted_date <- function(date) {
  paste0(
    weekdays(date), " the ", 
    add_ordinal_suffix(day(date)), 
    " of ", 
    month(date, label = TRUE, abbr = FALSE), 
    " ", 
    year(date)
  )
}

# Safe NA -> ""
nz <- function(x) ifelse(is.na(x), "", x)

# create the csv for the current semester (data/current_timetable.csv), used by
# index.qmd, timetable.qmd and the calendar. The current semester is chosen at
# the top of R/build.R.
create_current_timetable_csv <- function(excel_sheet, semester_label,
                                         excel_path = "data/MACSI seminar series.xlsx",
                                         output_file = "data/current_timetable.csv"){
  create_timetable_csv(output_file, excel_sheet, excel_path)
  read_csv(output_file, show_col_types = FALSE,
           col_types = cols(.default = col_character())) |>
    mutate(semester_label = semester_label) |>
    write_csv(output_file)
}

# create each pages csv from the excel spread sheet
create_timetable_csv <- function(output_file = "data/AY25-26_sem_1_timetable.csv", 
                                 excel_sheet = "AY2025-2026 Sem 1",
                                 excel_path = "data/Seminars.xlsx"){
  
  details <- read_excel(path = excel_path, sheet = excel_sheet, skip = 1) |>
    clean_names() |>
    filter(!is.na(presenter)) |>
    mutate(
      date = as_date(date),
      date_fancy = map_chr(date, formatted_date)
    )
  
  write_csv(details, file = output_file)
  
  print(glue::glue("Finished creating file {output_file} using sheet {excel_sheet}."))
}

# from a data frame create the timetable
create_timetable <- function(seminars_pre){
  seminars <- seminars_pre |>
    select(date,day_of_week, time, week_no, presenter, affiliation,
           departmental_contact, title) |> 
    rename(
      Date = date,
      "Day" = day_of_week,
      Time = time, 
      "Week no." = week_no,
      Presenter = presenter, 
      "Affil." = affiliation, 
      "Dept. Contact" = departmental_contact, 
      "Title" = title
    )
  
  # Create a nicely formatted table with flextable
  seminar_table <- flextable(seminars) |>
    theme_vanilla() |>    # Apply a clean theme
    autofit() |>        # Auto-size columns
    fontsize(size = 11) |> 
    font(fontname = "Lato", part = "all") |>  
    set_caption("Upcoming MACSI Seminars")
  return(seminar_table)
}

# from a data frame create the abstract text
create_abstracts_text <- function(seminars_pre){
  
  seminars_pre_filterd <- 
    seminars_pre |> 
    mutate(abstract = stringr::str_trim(abstract)) |> 
    filter(!(abstract %in% c("TBC","TBA","Friday","")))
  
  for (i in seq_len(nrow(seminars_pre_filterd))) {
    
    icon_text <- create_icons_and_links(seminars_pre_filterd, i)
    
    text <- glue::glue("

## Seminar week {seminars_pre_filterd$week_no[i]} by {seminars_pre_filterd$presenter[i]}

**Date:** {seminars_pre_filterd$date[i]} at {seminars_pre_filterd$time[i]}  
**Speaker:** {seminars_pre_filterd$presenter[i]} ({seminars_pre_filterd$affiliation[i]})  
**Host:** {seminars_pre_filterd$departmental_contact[i]}  

**Title:** {seminars_pre_filterd$title[i]}

**Abstract:** {seminars_pre_filterd$abstract[i]}

{icon_text}


---


")
    cat(text)
  }
}


# create the icon for abstracts -------------------------------------------

# if multiple url are present split on ";"
split_semicolon_urls <- function(x) {
  stringr::str_split(x, ";", n = Inf)[[1]] |>
    stringr::str_trim()
}

# from a single cell of url build the icons
build_paper_icon <- function(url){
  url <- split_semicolon_urls(url)
  
  if(length(url) == 1){
    text <- glue('<span class="bi bi-journal-text"></span> [Speaker\'s Paper]({url})')
  } else {
    text <- ""
    for(j in seq_along(url)){
      text <- glue::glue('{text}
                   <span class="bi bi-journal-text"></span> [Speaker\'s Paper {j}]({url[j]})
                   ')
    }
  }
  return(text)
}

# from a single cell of url build the icons
build_personal_website_icon <- function(url){
  url <- split_semicolon_urls(url)
  
  if(length(url) == 1){
    text <- glue('<span class="bi bi-person-circle"></span> [Speaker\'s Webpage]({url})')
  } else {
    text <- ""
    for(j in seq_along(url)){
      text <- glue::glue('{text}
                   <span class="bi bi-person-circle"></span> [Speaker\'s Webpage {j}]({url[j]})
                   ')
    }
  }
  return(text)
}


# for all icon we want to build create the text.
create_icons_and_links <- function(seminars_pre, i){
  
  paper_url <- seminars_pre$link_to_paper[i]
  gs_url <- seminars_pre$google_scholar_profile[i]
  piw_url <- seminars_pre$speakers_webpages[i]
  
  if(!is.na(paper_url)){
    paper_icon <- build_paper_icon(paper_url)
  } else {
    paper_icon <- ""
  }
  
  if(!is.na(piw_url)){
    piw_icon <- build_personal_website_icon(piw_url)
  } else {
    piw_icon <- ""
  }
  
  if(!is.na(gs_url)){
    gs_icon <- glue::glue('<span class="bi bi-google"></span> [Speaker\'s Google Scholar]({gs_url})')
  } else {
    gs_icon <- ""
  }
  
  text <- glue::glue("
                     {gs_icon} 
                     
                     {paper_icon}
                     
                     {piw_icon}
                     ")
  return(text)
}


# create ics file for website ---------------------------------------------

# Build the calendar (.ics) from a semester's timetable csv.
# Each event has the date and time (Irish time), the location, and a
# description with the speaker, host, title, abstract (if there is one) and
# links. Open slots (presenter "Open") and rows whose time cannot be read are
# left out. The location comes from a "location" column in the spreadsheet if
# there is one, otherwise from seminar_location at the top of R/build.R.

parse_seminar_times <- function(date, time){
  parse_date_time(
    paste(date, time),
    orders = c("Y-m-d I:M p", "Y-m-d I p", "Y-m-d H:M"),  # 11am, 11:30am, 14:00
    tz = "Europe/Dublin",
    quiet = TRUE
  )}

# escape text as RFC 5545 requires (backslash, semicolon, comma, newline)
ics_escape <- function(x){
  x <- gsub("\\", "\\\\", x, fixed = TRUE)
  x <- gsub(";", "\\;", x, fixed = TRUE)
  x <- gsub(",", "\\,", x, fixed = TRUE)
  gsub("\r?\n|\r", "\\\\n", x)
}

# fold lines longer than 75 bytes, as RFC 5545 requires
# (never splits a multi-byte character)
ics_fold <- function(line){
  chars <- strsplit(line, "")[[1]]
  out <- character(0); cur <- ""; limit <- 75
  for (ch in chars) {
    if (nchar(cur, type = "bytes") + nchar(ch, type = "bytes") > limit) {
      out <- c(out, cur); cur <- " "
    }
    cur <- paste0(cur, ch)
  }
  c(out, cur)
}

# TRUE when a spreadsheet cell holds real text (not empty, NA, TBC or TBA)
has_text <- function(x){
  !is.null(x) && length(x) == 1 && !is.na(x) &&
    !(toupper(str_trim(x)) %in% c("", "NA", "TBC", "TBA", "TBD"))
}

# Time zone definition for Europe/Dublin (GMT in winter, IST = UTC+1 in summer)
ics_vtimezone_dublin <- c(
  "BEGIN:VTIMEZONE",
  "TZID:Europe/Dublin",
  "X-LIC-LOCATION:Europe/Dublin",
  "BEGIN:DAYLIGHT",
  "TZOFFSETFROM:+0000",
  "TZOFFSETTO:+0100",
  "TZNAME:IST",
  "DTSTART:19700329T010000",
  "RRULE:FREQ=YEARLY;BYMONTH=3;BYDAY=-1SU",
  "END:DAYLIGHT",
  "BEGIN:STANDARD",
  "TZOFFSETFROM:+0100",
  "TZOFFSETTO:+0000",
  "TZNAME:GMT",
  "DTSTART:19701025T020000",
  "RRULE:FREQ=YEARLY;BYMONTH=10;BYDAY=-1SU",
  "END:STANDARD",
  "END:VTIMEZONE"
)

create_ics_seminar_series <- function(csv_path = "data/current_timetable.csv",
                                      ics_out = "calendar/macsi-seminar-series.ics",
                                      default_location = "Room A2002, University of Limerick"){
  df <- read_csv(csv_path, show_col_types = FALSE,
                 col_types = cols(.default = col_character()))
  if (!"location" %in% names(df)) df$location <- NA_character_

  events <- df |>
    filter(!is.na(presenter),
           !str_detect(str_trim(presenter), regex("^open$", ignore_case = TRUE))) |>
    mutate(start_time = parse_seminar_times(date, time)) |>
    filter(!is.na(start_time)) |>
    mutate(end_time = start_time + hours(1))

  stamp <- format(Sys.time(), "%Y%m%dT%H%M%SZ", tz = "UTC")
  site  <- "https://macsi-seminars.github.io/"

  vevents <- unlist(lapply(seq_len(nrow(events)), function(i){
    e <- as.list(events[i, ])
    location <- if (has_text(e$location)) str_squish(e$location) else default_location
    title    <- if (has_text(e$title)) str_squish(e$title) else "TBC"
    speaker  <- if (has_text(e$affiliation)) glue("{e$presenter} ({e$affiliation})") else e$presenter
    when     <- glue("{formatted_date(as_date(e$start_time))}, ",
                     "{format(e$start_time, '%H:%M')}-{format(e$end_time, '%H:%M')} (Irish time)")

    summary <- str_squish(glue("MACSI Seminar: Week no {e$week_no} given by {e$presenter}"))

    desc <- c(
      glue("Title: {title}"),
      glue("Speaker: {speaker}"),
      if (has_text(e$departmental_contact)) glue("Host: {e$departmental_contact}"),
      glue("When: {when}"),
      glue("Where: {location}"),
      if (has_text(e$abstract)) c("", glue("Abstract: {str_trim(e$abstract)}")),
      if (has_text(e$link_to_paper)) c("", glue("Paper: {e$link_to_paper}")),
      if (has_text(e$speakers_webpages)) glue("Speaker's webpage: {e$speakers_webpages}"),
      if (has_text(e$google_scholar_profile)) glue("Google Scholar: {e$google_scholar_profile}"),
      "",
      glue("Full schedule and abstracts: {site}")
    )
    description <- paste(desc, collapse = "\n")

    c("BEGIN:VEVENT",
      paste0("UID:macsi-seminar-", format(e$start_time, "%Y%m%dT%H%M"), "@macsi-seminars.github.io"),
      paste0("DTSTAMP:", stamp),
      paste0("DTSTART;TZID=Europe/Dublin:", format(e$start_time, "%Y%m%dT%H%M%S")),
      paste0("DTEND;TZID=Europe/Dublin:", format(e$end_time, "%Y%m%dT%H%M%S")),
      paste0("SUMMARY:", ics_escape(summary)),
      paste0("LOCATION:", ics_escape(location)),
      paste0("DESCRIPTION:", ics_escape(description)),
      paste0("URL:", site),
      "STATUS:CONFIRMED",
      "TRANSP:OPAQUE",
      "END:VEVENT")
  }))

  lines <- c("BEGIN:VCALENDAR",
             "VERSION:2.0",
             "PRODID:-//MACSI//MACSI Seminar Series//EN",
             "CALSCALE:GREGORIAN",
             "METHOD:PUBLISH",
             "X-WR-CALNAME:MACSI Seminar Series",
             "X-WR-TIMEZONE:Europe/Dublin",
             "REFRESH-INTERVAL;VALUE=DURATION:PT12H",
             "X-PUBLISHED-TTL:PT12H",
             ics_vtimezone_dublin,
             vevents,
             "END:VCALENDAR")
  lines <- unlist(lapply(lines, ics_fold))

  con <- file(ics_out, open = "wb")
  writeBin(charToRaw(enc2utf8(paste0(paste(lines, collapse = "\r\n"), "\r\n"))), con)
  close(con)
  cat("Wrote", nrow(events), "events for", csv_path, "to", ics_out, "\n")
}
