// No animations. Firefox reads this file at every start.
user_pref("ui.prefersReducedMotion", 1);      // Firefox itself, and websites that respect it
user_pref("general.smoothScroll", true);      // mouse wheel and keys glide instead of jumping
user_pref("sidebar.animation.enabled", false);
user_pref("mousewheel.default.delta_multiplier_y", 100);
// smaller toolbars and tabs
user_pref("browser.compactmode.show", true);  // keeps "Compact" in Customize Toolbar
user_pref("browser.uidensity", 1);
