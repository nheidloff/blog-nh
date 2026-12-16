document.addEventListener('click', (event) => {
  const button = event.target.closest('[data-third-party-load]');

  if (!button) {
    return;
  }

  const container = button.closest('.third-party-embed');
  const placeholder = container.querySelector('.third-party-placeholder');
  const frame = container.querySelector('[data-third-party-frame]');
  const source = frame.dataset.thirdPartySrc;

  if (!source) {
    return;
  }

  frame.src = source;
  frame.hidden = false;
  frame.removeAttribute('data-third-party-src');
  placeholder.hidden = true;
  container.classList.add('third-party-embed-loaded');
});
