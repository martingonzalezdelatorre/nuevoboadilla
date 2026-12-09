// Lee el texto de una imagen con Tesseract.js. La imagen se procesa en el
// navegador y no se envía a ningún servidor; la primera vez se descargan la
// librería y el idioma español desde jsDelivr.
(() => {
  const SOURCE = 'https://cdn.jsdelivr.net/npm/tesseract.js@5.1.1/dist/tesseract.min.js';
  let worker;

  const load = () => new Promise((resolve, reject) => {
    if (window.Tesseract) return resolve();
    const script = document.createElement('script');
    script.src = SOURCE;
    script.onload = resolve;
    script.onerror = () => {
      script.remove();
      reject(new Error('No se pudo cargar el lector de imágenes.'));
    };
    document.head.appendChild(script);
  });

  // Devuelve en JSON las líneas leídas con su posición.
  window.banquilloOcr = async (bytes) => {
    await load();
    worker ??= await window.Tesseract.createWorker('spa');
    const { data } = await worker.recognize(new Blob([bytes]));
    return JSON.stringify(data.lines.map((line) => ({
      text: line.text.trim(),
      left: line.bbox.x0,
      top: line.bbox.y0,
      bottom: line.bbox.y1,
    })));
  };
})();
