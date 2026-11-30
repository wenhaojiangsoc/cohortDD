// Home page only: show the animated logo in place of the static one.
// The animated SVG stays still when the reader prefers reduced motion,
// and the static logo remains if JavaScript is off.
document.addEventListener("DOMContentLoaded", function () {
  var img = document.querySelector(".template-home img.logo");
  if (img) img.src = "reference/figures/logo-animated.svg";
});
