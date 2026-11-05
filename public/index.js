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

    // Fade inn bakgrunnsbilder når de er lastet. Dyrebildene har allerede
    // en fade-animasjon, så for dem pauses animasjonen til bildet er klart.
    document.querySelectorAll('.card-image, .animal-photo').forEach((el) => {
      const bg = getComputedStyle(el).backgroundImage;
      const match = bg && bg.match(/url\(["']?(.*?)["']?\)/);
      if (!match) return;
      el.classList.add('media-pending');
      const img = new Image();
      img.onload = img.onerror = () => el.classList.add('media-loaded');
      img.src = match[1];
    });

    // Fortell Elm når vinduet og bildene som er synlige på siden er lastet,
    // slik at bakgrunnspreloading ikke konkurrerer med sidens egne ressurser.
    // window.load venter ikke alltid på CSS background-images, så vi sjekker
    // dem eksplisitt.
    const visibleImagesLoaded = () => {
      const urls = new Set();

      document.querySelectorAll('img').forEach((img) => {
        urls.add(img.currentSrc || img.src);
      });

      document.querySelectorAll('body *').forEach((el) => {
        const bg = getComputedStyle(el).backgroundImage;
        const match = bg && bg.match(/url\(["']?(.*?)["']?\)/);
        if (match) {
          urls.add(match[1]);
        }
      });

      return Promise.all(
        [...urls].map(
          (src) =>
            new Promise((resolve) => {
              const img = new Image();
              img.onload = img.onerror = resolve;
              img.src = src;
            })
        )
      );
    };

    const windowLoaded = () =>
      document.readyState === 'complete'
        ? Promise.resolve()
        : new Promise((resolve) => window.addEventListener('load', resolve, { once: true }));

    Promise.all([windowLoaded(), visibleImagesLoaded()]).then(() => {
      app.ports.windowLoaded.send(true);
    });
  } else {
    console.error('Elm is not available. Make sure main.js is loaded correctly.');
  }
});
