# Afiliación y salario mínimo: tres cálculos propios

**Elaboración propia.** Tres indicadores de la página [Afiliación, contratos y salario mínimo](https://spainfacts.org/economia/afiliacion-y-contratos) que ningún organismo publica tal cual:

- el salario mínimo en euros constantes desde 1980;
- el peso del salario mínimo frente al salario mediano de cada comunidad;
- el empleo afiliado creado o perdido en cada actividad.

Todo se recalcula con código abierto:

- la ingesta está en `ingestion/afiliacion.py`;
- los modelos son `transform/models/marts/afiliacion_smi.sql`, `afiliacion_smi_ccaa.sql` y `afiliacion_sector_cambio.sql`;
- las correspondencias están en `transform/seeds/afiliacion_*.csv`.

## 1. Salario mínimo en euros constantes desde 1980 (`afiliacion_smi`)

**Datos.** El cuadro SMI-1 del Boletín de Estadísticas Laborales (Ministerio de Trabajo) da cada cuantía del salario mínimo desde junio de 1980. Para cada una trae:

- la fecha de efectos;
- el importe diario, mensual y anual;
- la norma que la fija.

Se toma el salario mínimo general (mayores de 18 años). Hasta 1998 hubo cuantías inferiores para los menores de 18, que aquí no entran.

**Cuantía de cada año.** Se reconstruye el salario mínimo vigente cada día y se resume de dos formas:

- `smi_mes` es el importe vigente el último día del año, o hoy en el año en curso.
- `smi_mes_medio` es la media de los días del año. Importa en los años con dos cuantías: 2004 (julio), 2021 (septiembre) y 2023 (febrero, con efectos desde enero).
- `smi_anual` es 14 × `smi_mes_medio` (14 pagas), y solo se calcula desde 1990.

**Deflactor.**

- Desde 1996 se usa el deflactor común de SpainFacts (`ref('deflactor')`, IPC del INE), con base en el último año completo (2025).
- Para 1980-1995 se enlaza hacia atrás con el índice de precios al consumo de España del Banco Mundial (indicador FP.CPI.TOTL, base 2010 = 100, que replica el IPC del INE):
  - factor(año) = factor(1996) × IPC_BM(1996) / IPC_BM(año).
- La columna `origen_deflactor` dice qué tramo se usó: «INE» o «Banco Mundial enlazado».

**Fórmula.** smi_mes_real = smi_mes × factor(año). La subida real (`incremento_real_pct`) compara la media del año en euros constantes con la del año anterior.

**Resultado.** En euros de 2025, el salario mínimo:

- valía 864 € al mes en 1980;
- tocó fondo a mediados de los noventa;
- subía despacio hasta 2018 (unos 900 €);
- saltó en 2019, con la subida nominal del 22,3 %;
- en 2026 es el más alto de la serie: 1.188 € constantes (1.221 € nominales).

**Limitaciones.**

- Es salario bruto: no descuenta el IRPF ni las cotizaciones del trabajador.
- El enlace con el Banco Mundial supone que su índice evoluciona como el IPC del INE antes de 1996. Es el mismo IPC publicado por el INE, pero el Banco Mundial lo recoge en medias anuales.
- El BEL trae truncado el año de algunos reales decretos («R.D. 1326/198»). Se deja tal cual, sin inventar el número.

## 2. Salario mínimo frente al salario mediano de cada comunidad (`afiliacion_smi_ccaa`)

**Idea.** El salario mínimo es el mismo en toda España, pero los salarios no. Dividirlo entre el salario mediano de cada comunidad es un índice de Kaitz regional: mide cuánto «muerde» el mínimo en cada mercado laboral.

**Datos.**

- Ganancia bruta anual por trabajador, de ambos sexos: media, mediana y percentil 10. Sale de la Encuesta Anual de Estructura Salarial del INE ([tabla 28191](https://www.ine.es/jaxiT3/Tabla.htm?t=28191)), dato base, por comunidad, desde 2008.
- Salario mínimo anual del mismo año (14 × `smi_mes_medio`, apartado 1).

**Fórmula.**

- smi_sobre_mediana_pct = 100 × smi_anual / ganancia_mediana.
- smi_sobre_media_pct = 100 × smi_anual / ganancia_media.

**Resultado (2024).**

- Va del 76,9 % de Canarias y el 75,9 % de Extremadura al 54,0 % de Navarra y el 49,7 % del País Vasco.
- España está en el 64,8 %.
- En el conjunto de España el índice estaba en torno al 46-47 % entre 2008 y 2016, en el 51,3 % en 2018 y en el 61,9 % en 2019.

**Limitaciones.**

- La EES incluye a los trabajadores a tiempo parcial y a los que no trabajaron el año entero. Su mediana es menor que la de los trabajadores a tiempo completo, así que este índice sale más alto que el de la OCDE (que usa solo jornada completa) y no se puede comparar con él.
- No corrige las diferencias de precios entre comunidades.
- El INE no publica Ceuta y Melilla.
- La EES sale con unos dos años de retraso.

## 3. Empleo creado por actividad (`afiliacion_sector_cambio`)

**Datos.**

- Afiliados medios mensuales por división de la CNAE-2009 (dos dígitos), Régimen General y Autónomos. Salen de los libros mensuales de afiliación de la Seguridad Social, tabla 2, desde enero de 2021.
- La sección (letra) y el gran sector de cada división salen del seed `afiliacion_cnae_secciones`.

**Fórmula.**

- Media de los 12 meses del primer año completo (2021) y del último año completo con CNAE-2009 (2025), para cada división.
- cambio = media_2025 − media_2021.
- cambio_pct = 100 × cambio / media_2021.
- contribucion_pct = 100 × cambio / cambio total, donde el cambio total es la suma de todas las divisiones: 2,40 millones de afiliados.
- Las secciones suman sus divisiones.

**Resultado.**

- Las divisiones que más sumaron fueron:
  - Educación: +293.000, 12,2 % del empleo neto creado;
  - Servicios de comidas y bebidas: +263.000;
  - Programación y consultoría informática: +135.000.
- Las que más perdieron fueron:
  - Reparación de ordenadores y efectos personales: −10.700;
  - Fabricación de vehículos de motor: −9.800;
  - Empleo de hogar: −4.500.

**Exclusiones y limitaciones.**

- **Clasificación.** Desde enero de 2026 la Seguridad Social clasifica con la CNAE-2025, que cambia divisiones. 2026 no entra, para no comparar clasificaciones distintas.
- **Año de partida.** En 2021 la hostelería, el ocio y las agencias de viajes aún no se habían recuperado de la pandemia, así que parte de su aumento es recuperación, no empleo nuevo. La serie detallada de la Seguridad Social empieza en 2021 y no hay un año anterior con el mismo detalle en los libros descargados.
- **Qué se mide.** Se cuentan afiliaciones, no personas: quien tiene dos empleos en actividades distintas cuenta en las dos.

## Fuentes y licencias

- Ministerio de Trabajo, Boletín de Estadísticas Laborales, cuadro SMI-1: reutilización citando la fuente.
- Seguridad Social, libros de afiliados medios mensuales: reutilización libre citando la fuente.
- INE, Encuesta Anual de Estructura Salarial, tabla 28191: reutilización citando la fuente.
- Banco Mundial, FP.CPI.TOTL: CC BY 4.0.
