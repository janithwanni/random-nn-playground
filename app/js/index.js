Shiny.addCustomMessageHandler("end_tutorial", (e) => {
  if(e == 1) {
    document.querySelector(".tutorial-overlay").style.opacity = 0;
    // document.querySelector(".tutorial-overlay").style.zIndex = -999999;
    document.querySelector(".tutorial-overlay").style.visibility = "hidden"
    // document.querySelector(".tutorial-overlay").style.display = "none"

  } 
})

Shiny.addCustomMessageHandler("removeClass", (e) => {
  document.querySelector(e.selector).classList.remove(e.class)
})

Shiny.addCustomMessageHandler("addClass", (e) => {
  document.querySelector(e.selector).classList.add(e.class) 
})

Shiny.addCustomMessageHandler("getSvelteData", (e) => {
  document.getElementById("load_bounds").click()
})
