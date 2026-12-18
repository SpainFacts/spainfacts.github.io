# INE: descubrimiento y verificación

La web utiliza instantáneas reproducibles de dlt/dbt. El MCP oficial sirve para descubrir y comprobar tablas; no se ejecuta en el navegador.

## Fuentes incorporadas

| Tabla | Operación | Selección | Unidad normalizada |
|---|---|---|---|
| [73991](https://www.ine.es/jaxiT3/Tabla.htm?t=73991) | EPF (314) | Dato base, gasto medio por hogar, grupos ECOICOP v2, CCAA y España | euros corrientes/año |
| [66257](https://www.ine.es/jaxiT3/Tabla.htm?t=66257) | EFPA (205) | Ambos sexos, empleo/paro/inactividad, situación anterior → actual, sin «No consta» | personas |
| [54562](https://www.ine.es/jaxiT3/Tabla.htm?t=54562) | Proyección de hogares | Tamaños y territorios; no observaciones | hogares o personas/hogar según serie |
| [45877](https://www.ine.es/jaxiT3/Tabla.htm?t=45877) | TIC hogares | Uso de Internet en los tres meses anteriores, 16–74 años | porcentaje |

Se conservan código de serie, periodo, escala original, unidad, estado, URL oficial y fecha de extracción. Los cambios de dimensiones inesperados abortan la ingesta. No se imputan cifras territoriales ausentes.

## Prueba del MCP oficial

Instalar el repositorio oficial `https://github.com/es-ine/mcp` en `data/ine-mcp` con `uv sync --project data/ine-mcp`. El directorio `data` no se versiona. En Windows:

```powershell
data/ine-mcp/.venv/Scripts/python -X utf8 tools/ine/probar_mcp.py
.venv/Scripts/python -X utf8 -m ingestion.vida --json data/vida-verificada.json
.venv/Scripts/python -X utf8 tools/ine/verificar_snapshot.py
```

`probar_mcp.py` recorre los cinco pasos para IPC, EPF y EFPA. Obtiene las variables del paso 3, los identificadores del paso 4 y construye `FK_Variable:Id` sin deducirlos de los nombres. Guarda entradas, respuestas y procedencia en `data/ine-mcp-prueba.json`.

`verificar_snapshot.py` compara cuatro observaciones recientes de EPF/EFPA con la ingesta, incluida la conversión de miles a personas. Un cambio de publicación entre ambas extracciones puede producir una diferencia legítima: se revisa antes de actualizar la referencia.

La prueba del IPC devolvió por separado un avance y un dato definitivo: no se deben presentar como equivalentes. El modelo canónico de SpainFacts solo publica meses que tienen índice y tasa general; las pruebas dbt exigen igualdad entre portada y detalle.

## Activación en producción

1. Materializar `vida_assets` y los marts de dbt, incluidas sus pruebas.
2. Ejecutar `sources:strict` con las dos fuentes nuevas.
3. Construir y comprobar la web completa. El despliegue publica `chat/publicacion.json` y un catálogo con las rutas de sus propios parquets.
4. Recuperar el historial de la web publicada con `node tools/recuperar-publicacion.mjs` antes de construir la siguiente instantánea. La primera instantánea no puede identificar revisiones anteriores.

La federación de escritorio se configura con `SPAINFACTS_INE_COMMAND`; ver `tools/mcp/README.md`. Un servicio público de consulta en directo para el chat web requeriría alojamiento, límites de uso y operación propios: no forma parte del alojamiento estático de GitHub Pages.
