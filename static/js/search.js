const modal = document.getElementById('searchModal');
modal.addEventListener('shown.bs.modal', () => modal.querySelector('input[name="q"]').focus());
modal.addEventListener('hide.bs.modal', () => {
  if (document.activeElement instanceof HTMLElement) {
    document.activeElement.blur();
  }

  requestAnimationFrame(() => modal.removeAttribute('aria-hidden'));
});
modal.querySelector('form').addEventListener('submit', () => bootstrap.Modal.getInstance(modal).hide());
