Shiny.addCustomMessageHandler("end_tutorial", (e) => {
  if(e == 1) {
    document.querySelector(".tutorial-overlay").style.opacity = 0;
    document.querySelector(".tutorial-overlay").style.zIndex = -999999;
    document.querySelector(".tutorial-overlay").style.visibility = "hidden"

  } 
})
