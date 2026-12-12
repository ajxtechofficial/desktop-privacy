'use strict';

const eye = document.querySelector('#preview-eye');
eye.addEventListener('keydown', (event) => {
  if (event.key === 'Enter') {
    event.preventDefault();
    if (!event.repeat) eye.click();
  }
});

for (const button of document.querySelectorAll('.copy')) {
  const command = button.parentElement.querySelector('code');
  const status = button.parentElement.querySelector('.copy-status');
  const label = button.querySelector('.copy-label');
  const symbol = button.querySelector('use');
  let resetTimer;
  button.hidden = false;

  button.addEventListener('click', async () => {
    clearTimeout(resetTimer);
    try {
      await navigator.clipboard.writeText(command.textContent);
      label.textContent = 'Copied';
      symbol.setAttribute('href', '#i-check');
      status.classList.add('sr-only');
      status.textContent = 'Command copied to clipboard.';
    } catch {
      const selection = window.getSelection();
      const range = document.createRange();
      range.selectNodeContents(command);
      selection.removeAllRanges();
      selection.addRange(range);
      status.classList.remove('sr-only');
      status.textContent = 'Command selected. Use your device’s Copy action.';
      label.textContent = 'Copy';
      symbol.setAttribute('href', '#i-copy');
      return;
    }
    resetTimer = setTimeout(() => {
      label.textContent = 'Copy';
      symbol.setAttribute('href', '#i-copy');
      status.textContent = '';
    }, 2300);
  });
}

const menu = document.querySelector('.mobile-nav');
document.addEventListener('click', (event) => {
  if (menu.open && (!menu.contains(event.target) || event.target.closest('a'))) {
    menu.open = false;
  }
});
document.addEventListener('keydown', (event) => {
  if (event.key === 'Escape' && menu.open) {
    menu.open = false;
    menu.querySelector('summary').focus();
  }
});
