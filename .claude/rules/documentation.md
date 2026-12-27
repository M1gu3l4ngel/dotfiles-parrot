---
paths:
  - "**/*.md"
---

# Documentación

Aplica a los `README`, `CONTRIBUTING`, `CHANGELOG` y `docs/`. No a
`CLAUDE.md` ni a `.claude/rules/` (instrucciones para el agente, solo en
español) ni a `30-editor/nvim/.config/nvim/README.md` (protegido).

## Idioma: solo inglés

- Lo dice la regla global: sin copia `X.es.md` ni selector de idioma.
  `tools/check.sh` (`check-docs.mjs` de dotfiles-windows) falla ante una copia,
  un selector, un enlace o un ancla rotos, o una fila de tabla de más de 120
  caracteres: esa fila pasa a lista.
- Placeholders en inglés neutro (`<user>`, `<your-noreply>`), explicados en el
  texto. Lo que muestra el escritorio en español (notificaciones, menús) se
  cita tal cual.

## Estilo

- Sin iconos ni emojis. Texto sobrio.
- Lenguaje directo y simple. Sin relleno ni marketing.
- Términos técnicos, comandos y rutas tal cual.
- Escaneable: secciones cortas, títulos claros, lo importante arriba.
- El lector debe poder reproducir el setup sin leerlo todo.

## Instrucciones

- Pasos numerados, en el orden exacto de ejecución, cada uno autocontenido.
- Cada bloque de comandos se copia y funciona tal cual: sin `$` delante, sin
  salida mezclada, sin placeholders sin explicar.
- Indicar en cada paso si requiere `sudo` y desde qué directorio se ejecuta.
- Nunca documentar de memoria: ejecutar cada comando antes de escribirlo.

## Consistencia

- Mismos nombres en todo el repo: los de los atajos reales (`Super+Alt+R`), las
  rutas reales y los nombres de script reales.
- Una información vive en un solo sitio; el resto enlaza. Si algo cambia en el
  código, actualizar su documentación en el mismo commit.
- Markdown: listas anidadas con 4 espacios; bloques de código con el lenguaje
  indicado (`bash`, `conf`, `ini`).
