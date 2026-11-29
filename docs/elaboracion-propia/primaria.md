# Atención primaria: presión asistencial y relevo de los médicos

**Elaboración propia.** Ningún organismo publica, comunidad a comunidad y con serie, cuántas consultas atiende cada médico de primaria al día, ni compara a los médicos que se van a jubilar con los que llegan. SpainFacts los calcula con datos oficiales del Ministerio de Sanidad y del INE. Página: [/sociedad/atencion-primaria](https://spainfacts.org/sociedad/atencion-primaria).

Código: ingesta en `ingestion/primaria.py`, modelos en `transform/models/marts/primaria_ccaa.sql`, `primaria_colegiados.sql` y `primaria_mir.sql`, seed `transform/seeds/primaria_mir_plazas.csv`.

## 1. Presión asistencial (`primaria_ccaa.consultas_por_medico_dia`)

**Qué mide.** Consultas de medicina de atención primaria que atiende de media cada médico (familia y pediatría) en un día laborable, por comunidad y año desde 2007.

**Fórmula.**

```
consultas_por_medico_dia = consultas_medicina_por_hab / (medicos_ap_por_1000_asig / 1000) / dias_laborables
dias_laborables = días de lunes a viernes del año − 14 festivos
```

- `consultas_medicina_por_hab`: indicador INCLASNS 71 (SIAP), consultas de medicina de AP por persona asignada y año, en el centro y a domicilio, en horario ordinario (sin turnos de urgencia ni atención continuada).
- `medicos_ap_por_1000_asig`: indicador INCLASNS 65 (SIAP), médicos de familia y pediatras de los equipos de AP por 1.000 personas con tarjeta asignada, a 31 de diciembre (sin residentes ni plazas exclusivas de urgencias).
- Las dos tasas tienen el mismo denominador (población asignada), que se cancela: el resultado equivale a consultas totales / médicos / días laborables.
- 14 festivos: 8 nacionales + los autonómicos y locales habituales (12-14 al año). Es un supuesto fijo para todas las comunidades y años.

**Exclusiones y limitaciones.**

- Mezcla medicina de familia y pediatría (el indicador INCLASNS no las separa); los pediatras suelen tener menos consultas al día.
- No descuenta vacaciones, permisos, bajas, formación ni plazas vacantes: es la carga por plaza ocupada a 31 de diciembre repartida en todo el año laborable. Un médico en activo atiende en la práctica más consultas en los días que trabaja.
- Cataluña revisó sus datos de personal desde 2020 (ruptura de serie señalada por el SIAP): su presión sale mucho más baja que la del resto y no es comparable.
- Si INCLASNS repite en todas las comunidades exactamente el valor del año anterior (pasa con los médicos de AP en 2025), ese año se descarta: es un arrastre del último dato, no una medición.

## 2. Índice de relevo (`primaria_colegiados.relevo_por_100`)

**Qué mide.** Cuántos médicos colegiados menores de 35 años hay por cada 100 de 55 a 64 años (los que alcanzarán la edad de jubilación en los próximos diez años), por provincia, comunidad y España, en 2024 y 2025.

```
relevo_por_100 = 100 × menores_35 / de_55_64
```

Fuente: INE, Estadística de Profesionales Sanitarios Colegiados (tablas 75013 y 79766).

**Limitaciones.** Cuenta colegiados, no médicos en ejercicio (incluye jubilados colegiados, aunque estos quedan sobre todo en el tramo de 65 y más, fuera del cálculo). El territorio es el del colegio: los residentes MIR se colegian donde se forman, lo que favorece a las provincias con grandes hospitales docentes. No distingue especialidades: no mide el relevo en medicina de familia en particular. Las comunidades uniprovinciales se copian como provincia.

## 3. Cobertura del relevo por las plazas MIR (`primaria_mir.cobertura_relevo_pct`)

**Qué mide.** Si diez promociones de residentes como la del año bastarían para sustituir a los médicos que se jubilarán en diez años.

```
cobertura_relevo_pct = 100 × (plazas MIR de Medicina del año × 10) / médicos colegiados de 55 a 64 años (último año del INE)
```

- Plazas MIR: notas de prensa del Ministerio de Sanidad con la oferta de cada convocatoria (seed `primaria_mir_plazas`).
- Médicos de 55 a 64: España, último año de `primaria_colegiados`.

**Limitaciones.** Es una cota optimista: supone que todas las plazas se cubren y que todos los especialistas formados se quedan a ejercer en España; no descuenta abandonos, emigración ni el trabajo solo en la privada, y no suma a los médicos formados fuera que se colegian en España. No se hace por especialidad ni por provincia porque las plazas MIR por especialidad y comunidad solo están en la aplicación de la convocatoria del Ministerio (fse.sanidad.gob.es), cuyo servicio de datos exige autenticación.
