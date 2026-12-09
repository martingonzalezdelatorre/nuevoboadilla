# Banquillo · Web pública

HTML y CSS sin compilación: `index.html` (presentación), `privacidad.html` y
`aviso-legal.html`.

Probar en local (el panel en el puerto 5090):

```bash
python3 -m http.server 5091
```

## Antes de publicar

1. En `config.js`, pon la dirección real del panel.
2. Completa lo marcado en amarillo en las dos páginas legales y haz que las
   revise alguien con conocimientos de protección de datos.
3. Compila el panel con `--dart-define=LANDING_URL=https://tu-web` para que el
   registro enlace a tu política de privacidad.

Las capturas de `img/` usan datos inventados.
