# Quién gobierna cada administración y quién representa a cada territorio

**Elaboración propia.** Ningún organismo publica en una sola tabla quién está hoy al frente de cada ministerio, consejería, diputación, cabildo o defensoría. SpainFacts lo reúne a mano en un seed con la fuente de cada fila. Los diputados y senadores, en cambio, salen solos de los datos abiertos de las Cortes.

Dos tablas publicadas, con nombres y columnas fijados por un contrato con el proyecto [competencias](https://sanjuanjor.github.io/competencias), que las lee cada lunes de `https://spainfacts.org/data/manifest.json`:

| Tabla | Qué es | Cómo se actualiza |
|---|---|---|
| `gobiernos_cargos` | Titular de hoy de cada presidencia, ministerio, consejería y defensoría (Estado, comunidades, diputaciones, cabildos y consells) | **A mano, cada semana**: seed `transform/seeds/cargos_gobiernos.csv` |
| `parlamentarios` | Diputados y senadores de la legislatura vigente (o de la última, con las Cortes disueltas) | Sola: `ingestion/cargos.py` (datos abiertos del Congreso y del Senado) |

**No cambies los nombres de las columnas ni el texto de `organo`**: competencias empareja cada fila por (`nivel`, `cod`, `tipo`, `organo`). Si un órgano cambia de nombre (una remodelación que fusiona o renombra consejerías), cambia `organo` y avisa en el commit: competencias lo detecta como órgano nuevo y lo revisa a mano.

## `gobiernos_cargos`: revisión semanal del seed

El seed se arrancó el 16-11-2026 con `tools/cargos/json_a_seed.py` desde el `cargos.json` de competencias (309 filas). Desde entonces se edita a mano. Volver a lanzar el script sobrescribe las ediciones.

### Qué mirar cada semana (lunes, antes del despliegue)

1. **BOE, sección II.A «Nombramientos, situaciones e incidencias»** (`https://www.boe.es/boe/dias/AAAA/MM/DD/index.php?s=2A`) de los últimos 7 días, o la búsqueda `https://www.boe.es/buscar/boe.php` con sección 2A y la palabra «Ministr». Ahí salen:
   - nombramientos y ceses de ministros (Real Decreto … por el que se nombra Ministro/a de…);
   - reestructuraciones de departamentos (Real Decreto de reestructuración de los departamentos ministeriales, en la sección I);
   - nombramientos de presidentes autonómicos (Real Decreto … por el que se nombra Presidente/a de…: lo firma el Rey y sale en el BOE);
   - el Defensor del Pueblo (Resolución de las Cortes).
2. **Boletines autonómicos**: decretos de la Presidencia de nombramiento y cese de consejeros y de reestructuración de consejerías. Basta con buscar «nombra» / «cesa» / «consejer» en el sumario de la semana: BOJA, BOA, BOPA, BOIB, BOC, BOC (Cantabria), BOCYL, DOCM, DOGC, DOGV, DOE, DOG, BOCM, BOR, BORM, BON, BOPV, BOCCE, BOME.
3. **Webs de composición del gobierno** (cuando el boletín tarda): La Moncloa (`https://www.lamoncloa.gob.es/gobierno/composiciondelgobierno/Paginas/index.aspx`) y la página «Consejo de Gobierno» de cada comunidad.
4. **Diputaciones, cabildos y consells**: solo cambian tras elecciones municipales (mayo de 2027), mociones de censura o renuncias. Una búsqueda mensual en el boletín provincial (BOP) por «Presidencia» basta; el registro de entidades locales del Ministerio de Política Territorial también recoge los cambios.
5. **Defensores autonómicos**: cambian por elección del parlamento autonómico (boletín autonómico o del parlamento). Revisión trimestral.

### Cómo se edita una fila

- `titular`: nombre y apellidos como en el decreto. Vacante: se deja vacío (no se borra la fila).
- `partido`: siglas; `independiente` si no tiene.
- `desde`: fecha del decreto de nombramiento o de la toma de posesión (`AAAA-MM-DD`). Si solo se conoce el mes o el año, `AAAA-MM` o `AAAA`: el mart deja `desde` nula y conserva el texto en `desde_texto`.
- `fuente`: URL del decreto (preferible: BOE o boletín autonómico) o de la web oficial de composición. Varias, separadas por « ; ». Nunca prensa.
- `fecha_revision`: el día en que se comprobó la fila (aunque no cambie nada).
- Órgano nuevo: fila nueva con el nombre oficial exacto. Órgano suprimido: se borra la fila.
- Gobierno en funciones (tras las generales del 29-11-2026): las filas no cambian hasta el nombramiento de los nuevos ministros; no se añade marca de «en funciones».

Después: `dbt build --select cargos_gobiernos gobiernos_cargos` (los tests comprueban la clave única, los valores de `nivel` y `tipo`, la fuente no nula, 19 presidencias autonómicas y ninguna presidencia ni ministerio sin titular; una consejería vacante sí se admite).

### Comprobaciones cruzadas

- La presidencia de cada comunidad debe coincidir con el último mandato del seed `presidentes_autonomicos` (verificado con el BOE) y la del Gobierno con el último de `gobiernos_presidentes`. Si hay cambio de presidente, actualiza también esos seeds (su histórico se usa en las gráficas).
- `desde` de una presidencia es la última toma de posesión (la de la legislatura en curso), no el comienzo del mandato continuo que guarda `presidentes_autonomicos`.

### Limitaciones

- El arranque copia `cargos.json` tal cual. Algunas `fuente` de presidencias, diputaciones y cabildos son noticias de prensa: en la revisión semanal se van sustituyendo por el decreto o la web oficial.
- Los defensores no traen titular ni partido (solo el nombre de la institución y su web).
- No se recogen viceconsejerías, secretarías de Estado ni direcciones generales.

## `parlamentarios`: carga automática

`ingestion/cargos.py` (recursos `cargos_parlamentarios_congreso` y `cargos_parlamentarios_senado`), portado de `scripts/actualizar_parlamentarios.py` de competencias.

- **Congreso**: datos abiertos `DiputadosActivos` y `DiputadosDeBaja`. Con las Cortes disueltas, los activos son solo la Diputación Permanente; la composición al disolverse se completa con las bajas de la fecha de disolución (350, `vigente = true`). Los sustituidos durante la legislatura van con `vigente = false`.
- **Senado**: «Senadores desde 1977» (tipoFich=10) y grupos (tipoFich=4). El fichero no trae bajas: incluye a los sustitutos y `vigente` queda nulo. Su `robots.txt` fija `Crawl-delay: 60` y `Visit-time: 0200-0600`: la ingesta solo descarga en esa franja (hora de Madrid), con 61 s entre peticiones, y fuera de ella usa la caché de `data/cargos_cache/senado/` (se renueva cada 7 días).
- **Cambio de legislatura**: cuando se constituyan las Cortes (23-12-2026), `legislatura_vigente()` pasa sola a la XVI según la tabla `LEGISLATURAS` de `ingestion/cargos.py`. Para la siguiente, añade su fecha de elecciones y de constitución.
- Programación recomendada: semanal, de madrugada (entre las 02:00 y las 06:00), antes del despliegue.
