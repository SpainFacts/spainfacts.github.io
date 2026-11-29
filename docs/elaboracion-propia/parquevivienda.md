# Hogares nuevos frente a viviendas nuevas («déficit de vivienda»)

**Elaboración propia.** Ningún organismo publica, provincia a provincia, cuántos hogares se forman cada año frente a cuántas viviendas se terminan. SpainFacts cruza dos fuentes oficiales: los hogares del INE y las viviendas terminadas del Ministerio de Vivienda y Agenda Urbana. Página: `/vivienda/parque-y-tenencia`, sección «¿Se construyen tantas viviendas como hogares se forman?».

Código: `ingestion/parquevivienda.py` (descargas), `transform/models/marts/parquevivienda_hogares_viviendas.sql` (anual) y `parquevivienda_deficit.sql` (acumulado por periodo y grupos de provincias).

## Fórmulas

Para cada territorio (España, comunidad, provincia) y año *t*:

- **Hogares netos creados** `H(t)`:
  - 2015-2020, INE, Encuesta Continua de Hogares (ECH, media anual con muestra acumulada de dos años, en miles con un decimal): `ECH(t) − ECH(t−1)`. Las comunidades son la suma de sus provincias.
  - 2021 en adelante, INE, Estadística Continua de Población (ECP, hogares a 1 de enero): `ECP(1-I-(t+1)) − ECP(1-I-t)`. El último año usa el dato provisional del 1 de enero siguiente.
- **Viviendas terminadas** `V(t)` = viviendas libres terminadas (Ministerio, certificados de fin de obra de los colegios de aparejadores; mart `vivienda_obra_nueva`) + viviendas protegidas con calificación definitiva (Ministerio, boletín 31205000, planes estatales y autonómicos, solo años con los doce meses).
- **Déficit** `D(t) = H(t) − V(t)`. Positivo: se forman más hogares que viviendas nuevas.
- **Por 1.000 habitantes**: anual, con la población a 1 de enero de *t*; acumulado, `1000 × ΣD / población a 1 de enero del último año del periodo`.
- **Viviendas nuevas por hogar nuevo** = `ΣV / ΣH` (vacío si los hogares bajan).
- **Viviendas vacías por hogar nuevo** (solo periodo 2021-último año) = viviendas vacías del Censo 2021 (consumo eléctrico, a 1 de enero de 2021) / `ΣH` desde 2021. Mide cuántas viviendas sin uso había al empezar el periodo por cada hogar que se ha formado después.

Periodos publicados: `2015-2020` (ECH), `2021-<último>` (ECP) y `2015-<último>` (suma de los dos, con el cambio de fuente dentro).

## Grupos de provincias

- **Tensionada**: las 10 provincias con el alquiler mediano por m² más alto en el último año del SERPAVI (Ministerio de Vivienda con datos del IRPF, vivienda colectiva; mart `vivienda_alquiler`). Ceuta y Melilla se excluyen del ranking (van en «Resto»). Con los datos de 2024: Madrid, Barcelona, Gipuzkoa, Bizkaia, Illes Balears, Málaga, Álava, Sevilla, Santa Cruz de Tenerife y Las Palmas.
- **Interior**: provincias sin litoral marítimo (seed `parquevivienda_provincias_litoral`) salvo Madrid y salvo las tensionadas.
- **Resto**: las demás (litoral no tensionado, Ceuta y Melilla).

No se usa la declaración legal de «zona tensionada» (Ley 12/2023) porque depende de que cada comunidad la pida y no mide lo mismo en todo el territorio.

## Exclusiones y limitaciones

- **Salto de fuente en 2020-2021.** La ECH (encuesta) y la ECP (registros) no cuadran: a 1 de enero de 2021 la ECP da unos 150.000 hogares menos que la ECH de 2020. Por eso no se resta una de otra y cada año usa una sola fuente. Las variaciones anuales de la ECP son mucho mayores que las de la ECH (unos 200.000-280.000 hogares al año frente a 50.000-110.000); parte de la diferencia se debe al crecimiento de la población por inmigración desde 2021 y parte, probablemente, al método. Los dos periodos se enseñan por separado.
- **Desfase temporal.** La ECH es una media anual (centrada a mitad de año) y la ECP una foto a 1 de enero; las viviendas terminadas son del año natural. Para un acumulado de cinco o seis años el desfase es pequeño.
- **Error de muestreo de la ECH** en provincias pequeñas: las diferencias anuales pueden oscilar; el acumulado es más estable.
- **No descuenta** las viviendas que se derriban, las que se crean por división o cambio de uso (locales a viviendas), las rehabilitaciones ni las viviendas que pasan a uso turístico. Tampoco las viviendas autopromovidas que no pasan por el certificado de fin de obra o las protegidas que no se califican.
- **Las viviendas vacías del Censo no están todas disponibles**: muchas están en mal estado, en herencias o en municipios sin demanda. La ratio «vacías por hogar nuevo» describe dónde está el parque sin uso, no cuántas se podrían ocupar.
- **Hogares ≠ demanda.** Un hogar que no se forma (jóvenes que no se emancipan, personas que comparten piso) no aparece en la cifra: el indicador mide la demanda que se ha materializado, no la que falta.

## Otras cifras de la página que son cálculos sencillos

- Viviendas por 1.000 habitantes y por hogar (Ministerio, «Estimación del parque de viviendas»): parque a 31 de diciembre de *t* dividido por la población a 1 de enero de *t+1* (o la última disponible) y por las viviendas principales.
- % de viviendas vacías por tramo de población del municipio: suma de vacías / suma de viviendas de los municipios que publica el INE en cada tramo (los municipios pequeños agrupados por el INE en «resto de la provincia» no entran).
