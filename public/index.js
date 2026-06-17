// Initialiser Elm-applikasjonen når DOM er lastet
document.addEventListener('DOMContentLoaded', () => {
  // Sjekk om Elm er tilgjengelig
  if (window.Elm) {
    // Initialiser Elm-applikasjonen
    const app = window.Elm.Main.init({
      node: document.getElementById('root'),
      flags: null
    });
    console.log('Elm application initialized successfully');
  } else {
    console.error('Elm is not available. Make sure main.js is loaded correctly.');
  }
});
