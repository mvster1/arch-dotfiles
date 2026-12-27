// No animations. Firefox reads this file at every start.
user_pref("ui.prefersReducedMotion", 1);      // Firefox itself, and websites that respect it
user_pref("sidebar.animation.enabled", false);
user_pref("general.smoothScroll", true);      // scrolling still glides; false makes it jump
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true); // loads chrome/userChrome.css
