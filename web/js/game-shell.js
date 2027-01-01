(() => {
  const hideLoader = () => document.querySelector('.loading')?.classList.add('done');
  window.addEventListener('load', () => {
    const root = document.getElementById('game-root');
    const observer = new MutationObserver(() => {
      if (root?.querySelector('canvas')) {
        const canvas = root.querySelector('canvas');
        canvas.setAttribute('aria-label', 'Shadow Fighter Faceless arena');
        canvas.focus?.();
        hideLoader();
        observer.disconnect();
      }
    });
    if (root) observer.observe(root, { childList: true, subtree: true });
    window.setTimeout(hideLoader, 12000);
  }, { once: true });
  document.addEventListener('contextmenu', event => event.preventDefault());
})();