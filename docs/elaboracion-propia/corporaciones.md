# Corporaciones municipales y contacto de los ayuntamientos

**Elaboración propia.** Ningún organismo publica en un solo fichero quién forma hoy cada corporación municipal, ni una ficha de contacto completa de cada ayuntamiento con su sede electrónica y su portal de transparencia. SpainFacts las compone a partir de registros oficiales. Código: `ingestion/corporaciones.py` y `transform/models/marts/concejales_actuales.sql`, `concejales_resumen.sql` y `municipios_contacto.sql`.

## Concejales (`concejales_actuales`, `concejales_resumen`)

1. **Fuente preferida:** el registro de cargos electos locales del Ministerio de Política Territorial (portal de concejales). Si sirve la corporación completa, se usa tal cual: nombre, cargo, candidatura y fecha de toma de posesión (`origen = registro_cargos_electos`).
2. **Respaldo** (mientras el portal esté en mantenimiento o solo publique la alcaldía): los candidatos **electos** de las elecciones municipales del 28 de mayo de 2023 del Ministerio del Interior (ficheros 04, listas cerradas, y 12, listas abiertas de los municipios de menos de 250 habitantes). Se marcan `origen = interior_electos_2023`, con cargo «Concejal» y sin fecha de posesión.
3. **Alcaldía:** la vigente, de `alcaldes_actuales` (registro de alcaldes). Se casa con su electo de 2023 si comparten al menos dos palabras del nombre (de 3 letras o más, sin tildes, sin «del/las/los»); a ese electo se le pone el cargo, el nombre, la candidatura, la familia y la fecha de posesión del registro. Si el alcalde vigente no está entre los electos (entró después sustituyendo a otro concejal, concejo abierto o comisión gestora), se añade su fila con `origen = registro_alcaldes`.
4. **Familia política:** la de la alcaldía, igual que en `alcaldes_actuales`; la de cada electo, la de su candidatura en `elecciones_candidaturas` (seeds `elecciones_partidos_reglas` y `partidos_familias`); la de las filas del registro, el seed `partidos_familias` con la misma normalización que `stg_alcaldes`.

**Limitaciones del respaldo.** Es la corporación que salió de las urnas: no recoge renuncias ni sustituciones posteriores (el sustituto, siguiente de la lista, no aparece; el que renunció, sí), ni los tenientes de alcalde. En los municipios en que el alcalde vigente no figura entre los electos, la corporación tiene una persona de más.

`concejales_resumen` cuenta, por municipio y familia, concejales, mujeres y hombres (sexo de Interior), con una fila `Total`; `mujeres_pct` = mujeres / (mujeres + hombres) × 100.

## Contacto (`municipios_contacto`)

Una fila por municipio del padrón más reciente.

| Columna | Fuente | Regla |
|---|---|---|
| `dir3`, `nif`, `correo` | DIR3 (unidades de las entidades locales, CTT) | unidad L01 + INE + dígito de control en estado vigente; correo de contacto de la unidad si tiene forma de correo. El correo de la BDGEL no se usa: suele ser un buzón nominativo o de un servicio. |
| `direccion`, `codigo_postal`, `telefono` | BDGEL (Hacienda) | vía, número, código postal y localidad («Ejido (El)» → «El Ejido»); teléfono solo si tiene 9 cifras |
| `web`, `origen_web` | BDGEL o, si no la trae, Wikidata (P856) | se pide su robots.txt y, solo si lo permite, la portada: si responde 200, se guarda la URL final (tras redirecciones); si no, la registrada, en https si el servidor responde por https |
| `sede_electronica`, `portal_transparencia` | comprobación propia | primer enlace de la portada a una sede (dominio de sede o plataforma conocida, o texto «sede electrónica / seu electrònica / egoitza elektronikoa») y a transparencia (texto o URL con «transparencia / transparència / gardentasuna»). En las plataformas compartidas (Gestiona, Sedipualba, eAdministració) se guarda la raíz de la sede. |
| `fecha_comprobacion` | comprobación propia | día en que se pidió la portada |

**Cortesía y acceso.** Una petición al robots.txt y otra a la portada por web, en serie y con un segundo de pausa dentro de cada dominio, con el agente «spainfacts.org; datos abiertos». No se sigue ningún otro enlace, no se adivinan subdominios de las plataformas de sedes y no se rodean los retos anti-robots (se anotan `error = reto_o_comodin` y la sede queda vacía).

**Limitaciones.** Un vacío en sede o transparencia no significa que no existan: puede que la portada se construya con JavaScript, que la web bloquee robots o que el enlace use otras palabras. Wikidata es colaborativa: su web solo se usa cuando la BDGEL no trae ninguna.
