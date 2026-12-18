# Implementación de la revisión de SpainFacts

## Cambios

- IPC general canónico compartido por portada y detalle, excluyendo meses sin índice completo; prueba de igualdad de periodos y tasas.
- Renovables: ventanas reales de 30 días, comparación interanual de ventanas equivalentes y fechas visibles.
- Minigráfica municipal con unidades de habitantes; cambios de idioma conservan consulta y fragmento; mapas con una parada de teclado por territorio.
- Nueve rutas nuevas en cinco idiomas: coste de vida, comparador territorial, transiciones laborales, hogares futuros, brecha digital, presión turística, acceso a vivienda, novedades y estado de datos. Incluyen fuentes y limitaciones, tablas o gráficos y descarga de datos con metadatos cuando corresponde. Navegación y buscador actualizados.
- Ingesta de cuatro tablas oficiales, 10.685 observaciones comprobadas localmente; integración dlt/dbt/Dagster.
- Estado de las fuentes principales con umbrales explícitos. Las fuentes sin umbral no se presentan como verificadas. La antigüedad se vuelve a calcular al abrir la página.
- Historial basado en hashes de parquets y cambios de cobertura/periodo, sin afirmar automáticamente que una modificación es una revisión oficial. El historial anterior se recupera del sitio publicado.
- MCP 0.2.0: actualización explícita de instantánea durante la sesión, consultas serializadas, procedencia estructurada, límites de memoria/tiempo/descarga y federación opcional con el MCP oficial INE.
- Tres consultas rápidas en el chat sin descargar un modelo.
- CI de PR, traducciones en modo estricto, pruebas unitarias, instalación reproducible y errores HTTP de prerender bloqueantes en builds completos.

## Validación completada

- dbt local: seis modelos construidos y doce pruebas correctas; frescura de `raw_vida.ine_vida` correcta.
- Ocho pruebas JavaScript y tres pruebas Python correctas.
- Cinco pruebas adicionales del comparador correctas (incluida unicidad); definiciones de Dagster válidas. La comprobación de frescura se ejecuta automáticamente antes de `dbt build`.
- Instantánea completa de 379 tablas comprobada: la primera ejecución registra 379 incorporaciones y repetirla no inventa cambios. Recuperación del historial publicado comprobada (404 de primera publicación).
- 112 páginas por idioma: estructura y estado de traducciones correctos. Las páginas antiguas pendientes se contrastaron con su versión de origen; se conservaron sus redacciones equivalentes y se actualizaron las clases de tarjetas/cabeceras. No se tradujeron de nuevo los datos oficiales.
- MCP propio: búsqueda, descripción, consulta, actualización y bloqueo de escrituras/lectura de archivos comprobados. Federación opcional probada con la búsqueda EPF del servidor oficial.
- MCP oficial: cinco pasos completos para IPC, EPF y EFPA. Cuatro observaciones EPF/EFPA coinciden con la ingesta tras normalizar escalas. Respuestas y filtros en `data/ine-mcp-prueba.json`, verificación en `data/ine-verificacion.json` (archivos locales ignorados).
- Paquete MCP: `npm pack --dry-run` correcto, siete archivos y sin dependencias/copias del resto del repositorio.
- Navegador local: comparador por comunidades y provincias; cesta editable; vista de 390 × 844 sin desbordamiento en la cesta; transiciones laborales con unidad y periodo visibles.

## Construcción y publicación

Se reparó un manifiesto local incompleto y se corrigió el acceso a la consulta de la URL durante la generación estática. La rama principal ya compila cada idioma por separado y fusiona los cinco resultados. El [despliegue del 18 de diciembre](https://github.com/SpainFacts/spainfacts.github.io/actions/runs/50263948613) publicó las páginas nuevas. Se comprobó el catálogo público de 713 tablas, con 10.685 filas de vida_observaciones y 5.057 del comparador. La revisión de traducciones pasó para las 149 páginas de cada idioma.

La federación implementada es para clientes MCP de escritorio. El chat público sigue siendo estático: un servicio INE en directo accesible desde la web necesita infraestructura propia. Las nuevas páginas usan exclusivamente la cobertura verificada: por ejemplo, el comparador cubre CCAA/provincias y la brecha digital mide uso de Internet de 16–74 años, sin atribuir competencias digitales que esa tabla no mide.

El catálogo local de 379 tablas corresponde a las pruebas iniciales. Para comprobar los periodos en producción, consultar el [estado publicado](https://spainfacts.org/estado-datos/).
