box::use(
  shiny[NS, fluidPage, h2, p, moduleServer]
)

ui <- function(id) {
  ns <- NS(id)
 fluidPage(
    h2("Main Content"),
    p("This is the main content of the application.")
  )
}

server <- function(id){
  moduleServer(id, function(input, output, session) {
  ns <- session$ns
  print("reached primary server")
})
}
