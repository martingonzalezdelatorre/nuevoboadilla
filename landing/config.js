// Dirección del panel. Cambia la de producción antes de publicar.
const PANEL_URL = ['localhost', '127.0.0.1'].includes(location.hostname)
  ? 'http://localhost:5090'
  : 'https://panel.tu-dominio.es';

for (const link of document.querySelectorAll('[data-panel]')) {
  link.href = `${PANEL_URL}/#/${link.dataset.panel}`;
}
