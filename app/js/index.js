Shiny.addCustomMessageHandler("end_tutorial", (e) => {
  if (e == 1) {
    document.cookie = "tutorial_done=true";
    console.log("setting cookie");
    document.querySelector(".tutorial-overlay").style.opacity = 0;
    // document.querySelector(".tutorial-overlay").style.zIndex = -999999;
    document.querySelector(".tutorial-overlay").style.visibility = "hidden";
    // document.querySelector(".tutorial-overlay").style.display = "none"
  }
});

Shiny.addCustomMessageHandler("removeClass", (e) => {
  document.querySelector(e.selector).classList.remove(e.class);
});

Shiny.addCustomMessageHandler("addClass", (e) => {
  document.querySelector(e.selector).classList.add(e.class);
});

Shiny.addCustomMessageHandler("getSvelteData", (e) => {
  document.getElementById("load_bounds").click();
});

function getCookie(name) {
  let matches = document.cookie.match(
    new RegExp(
      "(?:^|; )" +
        name.replace(/([\.$?*|{}\(\)\[\]\\\/\+^])/g, "\\$1") +
        "=([^;]*)",
    ),
  );
  return matches ? decodeURIComponent(matches[1]) : undefined;
}

$(document).on("shiny:connected", function (e) {
  const tut_cookie = getCookie("tutorial_done");
  if (getCookie("tutorial_done") == "true") {
    Shiny.setInputValue("app-tutorial_seen", true, { priority: "event" });
  } else {
    Shiny.setInputValue("app-tutorial_seen", false, { priority: "event" });
  }
});
