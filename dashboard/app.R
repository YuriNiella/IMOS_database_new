library(shiny)
library(shinydashboard)

ui <- fluidPage(

# ==========================================
# GLOBAL STYLE
# ==========================================

tags$head(

tags$style(HTML("

body {

font-family:
'Helvetica Neue',
Helvetica,
Arial,
sans-serif;

font-weight:300;

color:#3b6e8f;

background-color:white;

}

.navbar {

background:white !important;

border:none !important;

}

.navbar-default .navbar-nav > li > a {

color:#3b6e8f !important;

font-weight:500;

font-size:18px;

}

.navbar-default .navbar-nav > .active > a {

background:white !important;

border-bottom:
3px solid #3b6e8f;

}

h1,h2,h3,h4 {

font-weight:300;

color:#3b6e8f;

}

.header-container {

display:flex;

flex-direction:row;

align-items:center;

justify-content:center;

gap:18px;

margin-top:11px;

margin-bottom:0px;

}

.footer {

margin-top:60px;

padding-top:25px;

padding-bottom:25px;

border-top:
1px solid #e6e6e6;

display:flex;

justify-content:center;

align-items:center;

gap:30px;

color:#3b6e8f;

font-size:10px;

font-weight:300;

max-width:400px;

margin-left:auto;

margin-right:auto;

}

.footer img {

height:70px;

width:auto;

}

.footer-text {

max-width:850px;

line-height:1.5;

}

.footer-text a {

color:#3b6e8f;

text-decoration:none;

font-weight:500;

}

.footer-text a:hover {

text-decoration:underline;

}

.logo {

height:70px;

width:auto;

}

.title {

font-size:32px;

font-weight:500;

color:#3b6e8f;

line-height:1;

}

.navbar {

background:white !important;

border:none !important;

margin-top:0px !important;

margin-bottom:0 !important;

min-height:10px !important;

}

.navbar-nav {

float:none;

display:flex;

justify-content:center;

width:100%;

}

.navbar-nav {

float:none;

display:flex;

justify-content:center;

width:100%;

}

.main-panel {

padding-top:20px;

max-width:1200px;

margin:auto;

}

"))

),

# ==========================================
# HEADER
# ==========================================

div(

class = "header-container",

tags$img(

src = "logo.png",

class = "logo"

),

div(

class = "title",

"Australian Animal Acoustic Telemetry Database"

)
),

# ==========================================
# MENU
# ==========================================

navbarPage(

title = NULL,

id = "tabs",

collapsible = FALSE,

windowTitle =
"Australian Animal Acoustic Telemetry Database",

tabPanel(

"About",

div(

class = "main-panel",

box(

width = 12,

solidHeader = FALSE,

title =
"About the IMOS Animal Tracking Database",

HTML("

<p>
The IMOS Animal Tracking Database is a national,
centralised passive acoustic telemetry repository
maintained by the IMOS Animal Tracking Facility
and the Australian Ocean Data Network (AODN).
</p>

<p>
The data it contains were compiled from a nation-wide
array of underwater hydrophones and document movements
of marine species within Australian coastal waters
between 2007–present.
</p>

<p>
The IMOS Animal Tracking Facility is one of
13 facilities of the Integrated Marine Observing
System (IMOS).
</p>

<p>
Researchers involved in acoustic telemetry are
encouraged to contribute data and metadata to
this national infrastructure.
</p>

<p>
All data submitted are licensed under
Creative Commons Attribution 4.0.
</p>

<p>
Animal tagging procedures are conducted by
participating organisations and are subject
to Animal Ethics approval.
</p>

"),

div(

class = "footer",

tags$img(
src = "ncris.png"
),

div(

class = "footer-text",

HTML("

Australia’s Integrated Marine Observing System (IMOS)
is enabled by the National Collaborative Research
Infrastructure Strategy (NCRIS).

It is operated by a consortium of institutions
as an unincorporated joint venture, with the
University of Tasmania as Lead Agent.

<a href='https://www.imos.org.au'
target='_blank'>

www.imos.org.au

</a>

")))


)
)
),

tabPanel(

"Projects",

div(
class="main-panel",

h2(
"Projects"
)

)
),

tabPanel(

"Receivers",

div(
class="main-panel",

h2(
"Receivers"
)

)
),

tabPanel(

"Transmitters",

div(
class="main-panel",

h2(
"Transmitters"
)

)
),

tabPanel(

"Detections",

div(
class="main-panel",

h2(
"Validated Detections"
)

)
),

tabPanel(

"Mystery Tags",

div(
class="main-panel",

h2(
"Mystery Tags"
)

)
),

tabPanel(

"Resources",

div(
class="main-panel",

h2(
"Resources"
)

)
),

tabPanel(

"Contact Us",

div(
class="main-panel",

h2(
"Contact Us"
)

)
)

)
)

server <- function(
input,
output,
session
) {

}

shinyApp(
ui,
server
)