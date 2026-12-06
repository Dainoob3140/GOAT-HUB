// GOAT HUB landing page: no hidden redirects or automatic downloads.
document.addEventListener("DOMContentLoaded", () => {
  const logo = document.querySelector(".hero-logo");
  if (logo) {
    logo.addEventListener("error", () => {
      logo.alt = "GOAT HUB logo could not be loaded";
    }, { once: true });
  }
});
