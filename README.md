# Minidrama Studio Pro

Suite offline (un solo `index.html`, cero CDN) para producir minidramas verticales 9:16
(Shorts de Facebook, YouTube y TikTok) a partir de guiones en Markdown generados por otra IA,
con producción de imágenes y videos en **Google Flow** vía [flow-mcp](https://github.com/GTAI-1/flow-mcp) (no oficial).

## Flujo de producción

1. **Importar MD** — `Importar → Desde archivo MD` (o "Seleccionar MD"). El parser organiza la historia
   por partes y escenas: diálogos, prompts de imagen, prompts de video, personajes y locaciones.
   Probado con «El cuaderno de la abuela»: 3 partes × 12 escenas, 7 personajes, 7 locaciones.
2. **Elenco** — botón **Nano Banana 3** en cada ficha: crea el personaje en Flow (gratis) con
   `/api/character`; Flow dibuja el retrato desde la descripción (o fija la apariencia desde una imagen
   que tú pegues). Las escenas lo referencian como `asset:<nombre>`.
3. **Rodaje Flow** — `Flow → Generar videos (Parte activa)`: por cada escena arma el prompt con las fichas
   exactas de los personajes, manda `reference_images: ['asset:<nombre>']` (o el still subido como
   `first_frame`), espera con `/api/wait` y guarda la ruta del .mp4.
4. **Créditos y rotación** — video 8 s = 10 créditos. Cuenta principal 1000; cuentas diarias 50/día con
   reset automático. Al agotarse una cuenta, la rotación salta a la siguiente con créditos.
5. **Entrega CapCut** — SRT + `draft_content.json` + ZIP (lienzo 1080×1920).

## Puesta en marcha (una vez por cuenta Google)

flow-mcp abre su propia ventana de Chrome y usa **un perfil por instalación**. Para varias cuentas,
varias instancias con `FLOW_MCP_HOME` y `FLOW_MCP_PORT` distintos:

```bash
git clone https://github.com/GTAI-1/flow-mcp && cd flow-mcp
npm install && npm run build

# Cuenta 1 (puerto 8787)
npm run login            # inicia sesión con la cuenta principal
node dist/index.js       # deja la instancia corriendo

# Cuenta 2 (puerto 8788) — en otra terminal
FLOW_MCP_HOME=~/.flow-mcp-acc2 FLOW_MCP_PORT=8788 node dist/index.js
# y en esa instancia: npm run login  (inicia sesión con la cuenta diaria)
```

### Proxy CORS (obligatorio)

flow-mcp **no envía cabeceras CORS**, así que el HTML no puede llamarlo directamente.
Este repo incluye un proxy mínimo (sin dependencias, solo Node):

```bash
node flow-proxy.mjs      # escucha en 127.0.0.1:8790
```

Enruta `/proxy/<puerto>/<ruta>` → `http://127.0.0.1:<puerto>/<ruta>` y añade CORS.
Abre `index.html` y, en `Flow → Gestionar cuentas`, pon el puerto de cada cuenta y pulsa
**Detectar** (el token se auto-detecta del panel de cada instancia; también puedes pegarlo a mano).

## Advertencias

- flow-mcp es **no oficial**: el uso automatizado puede ir en contra de los términos de Google.
  Úsalo con tus propias cuentas y bajo tu riesgo.
- Los tokens de cada instancia se regeneran al reiniciar flow-mcp; el botón **Detectar** los vuelve a leer.
- Errores conocidos de flow-mcp: `EPERM` con carpetas del sistema (usa `~/flow-mcp-out`, que es el default),
  y "clip generado pero no llegó el archivo" → usa `flow_download` en vez de regenerar y pagar dos veces.