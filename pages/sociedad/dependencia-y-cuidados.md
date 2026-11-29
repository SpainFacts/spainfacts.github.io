---
title: Dependencia y cuidado de los mayores
description: "El sistema de dependencia en España mes a mes: personas atendidas y en lista de espera por cada 1.000 mayores, tiempo de espera oficial y real por comunidad, prestaciones, cuidadoras, residencias, quién lo paga y comparación con Europa."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
</script>

```sql espana
SELECT
    fecha,
    CAST(anio AS INTEGER) AS anio,
    CAST(mes AS INTEGER) AS mes,
    solicitudes, con_derecho, con_prestacion, lista_espera, pendientes_valoracion, limbo,
    prestaciones, prest_pe_cuidados_familiares, cuidados_familiares_pct, lista_espera_pct,
    con_prestacion_por_1000_mayores, con_derecho_por_1000_mayores, lista_espera_por_1000_mayores,
    limbo_por_1000_mayores, solicitudes_por_1000_mayores, poblacion_65,
    CASE CAST(mes AS INTEGER) WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(anio AS INTEGER) AS mes_texto
FROM mother.dependencia_mensual
WHERE cod = '00'
ORDER BY fecha
```

```sql hitos
SELECT
    u.mes_texto AS mes_ult,
    u.con_prestacion, u.con_prestacion_por_1000_mayores, u.lista_espera, u.lista_espera_por_1000_mayores,
    u.limbo, u.limbo_por_1000_mayores, u.pendientes_valoracion, u.lista_espera_pct, u.cuidados_familiares_pct,
    i.mes_texto AS mes_ini, i.con_prestacion AS con_prestacion_ini, i.con_prestacion_por_1000_mayores AS con_prestacion_1000_ini,
    i.lista_espera AS lista_espera_ini, i.lista_espera_por_1000_mayores AS lista_espera_1000_ini,
    i.cuidados_familiares_pct AS cuidados_familiares_pct_ini,
    100 * (u.con_prestacion / i.con_prestacion - 1) AS con_prestacion_var,
    100 * (u.poblacion_65 / i.poblacion_65 - 1) AS poblacion_65_var,
    a.lista_espera_por_1000_mayores AS lista_espera_1000_hace_un_anio,
    (SELECT max(lista_espera) FROM ${espana}) AS lista_espera_max,
    (SELECT mes_texto FROM ${espana} ORDER BY lista_espera DESC LIMIT 1) AS lista_espera_max_mes
FROM ${espana} u
JOIN ${espana} i ON i.fecha = (SELECT min(fecha) FROM ${espana})
LEFT JOIN ${espana} a ON a.fecha = u.fecha - INTERVAL 1 YEAR
WHERE u.fecha = (SELECT max(fecha) FROM ${espana})
```

```sql atendidos_series
SELECT fecha, 'Personas con derecho a prestación' AS serie, con_derecho_por_1000_mayores AS valor FROM ${espana}
UNION ALL
SELECT fecha, 'Personas con prestación', con_prestacion_por_1000_mayores FROM ${espana}
ORDER BY fecha, serie
```

```sql espera_series
SELECT fecha, 'Con derecho y sin prestación (lista de espera oficial)' AS serie, lista_espera_por_1000_mayores AS valor FROM ${espana}
UNION ALL
SELECT fecha, 'Solicitudes sin valorar', 1000.0 * pendientes_valoracion / poblacion_65 FROM ${espana}
ORDER BY fecha, serie
```

```sql gestion
SELECT
    fecha, CAST(anio AS INTEGER) AS anio, cod, nombre,
    dias_solicitud_grado, dias_grado_pia, dias_solicitud_pia,
    espera_implicita_valoracion_dias, espera_implicita_pia_dias, espera_implicita_total_dias,
    pendientes_6m, pia_sin_efectividad, sin_efectividad_motivo_ajeno, sin_efectividad_6m_o_mas,
    limbo, limbo_ampliado, limbo_ampliado_por_1000_mayores, lista_espera, pendientes_valoracion
FROM mother.dependencia_gestion
WHERE fecha = (SELECT max(fecha) FROM mother.dependencia_gestion)
ORDER BY cod
```

```sql gestion_es
SELECT * FROM ${gestion} WHERE cod = '00'
```

```sql gestion_serie
SELECT fecha, dias_solicitud_pia, espera_implicita_total_dias
FROM mother.dependencia_gestion
WHERE cod = '00' AND dias_solicitud_pia IS NOT NULL
ORDER BY fecha
```

```sql tiempos_ccaa
SELECT g.nombre AS comunidad, t.ruta, g.dias_solicitud_pia, g.espera_implicita_total_dias,
    g.espera_implicita_total_dias - g.dias_solicitud_pia AS diferencia
FROM ${gestion} g
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = g.cod
WHERE g.cod <> '00' AND g.dias_solicitud_pia IS NOT NULL
ORDER BY g.espera_implicita_total_dias DESC
```

```sql tiempos_graf
SELECT comunidad, 'Oficial: media de las resoluciones del último año' AS medida, dias_solicitud_pia AS dias FROM ${tiempos_ccaa}
UNION ALL
SELECT comunidad, 'Implícito: cola actual / ritmo de resolución (elaboración propia)', espera_implicita_total_dias FROM ${tiempos_ccaa}
ORDER BY comunidad
```

```sql tiempos_extremos
SELECT
    (SELECT comunidad FROM ${tiempos_ccaa} ORDER BY dias_solicitud_pia DESC LIMIT 1) AS of_max_nombre,
    (SELECT dias_solicitud_pia FROM ${tiempos_ccaa} ORDER BY dias_solicitud_pia DESC LIMIT 1) AS of_max,
    (SELECT comunidad FROM ${tiempos_ccaa} ORDER BY dias_solicitud_pia LIMIT 1) AS of_min_nombre,
    (SELECT dias_solicitud_pia FROM ${tiempos_ccaa} ORDER BY dias_solicitud_pia LIMIT 1) AS of_min,
    (SELECT comunidad FROM ${tiempos_ccaa} ORDER BY espera_implicita_total_dias DESC LIMIT 1) AS imp_max_nombre,
    (SELECT espera_implicita_total_dias FROM ${tiempos_ccaa} ORDER BY espera_implicita_total_dias DESC LIMIT 1) AS imp_max,
    (SELECT count(*) FROM ${tiempos_ccaa} WHERE espera_implicita_total_dias > dias_solicitud_pia) AS n_mayor
```

```sql limbo_ccaa
SELECT
    m.cod, m.nombre AS comunidad, t.ruta,
    m.limbo, m.limbo_por_1000_mayores, m.lista_espera_por_1000_mayores,
    1000.0 * m.pendientes_valoracion / m.poblacion_65 AS pendientes_valoracion_por_1000_mayores,
    m.con_prestacion_por_1000_mayores, m.lista_espera_pct, m.cuidados_familiares_pct,
    g.limbo_ampliado_por_1000_mayores, g.pendientes_6m
FROM mother.dependencia_mensual m
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = m.cod
LEFT JOIN mother.dependencia_gestion g ON g.fecha = m.fecha AND g.cod = m.cod
WHERE m.nivel = 'ccaa' AND m.fecha = (SELECT max(fecha) FROM mother.dependencia_mensual)
ORDER BY m.limbo_por_1000_mayores DESC
```

```sql limbo_extremos
SELECT
    (SELECT comunidad FROM ${limbo_ccaa} ORDER BY limbo_por_1000_mayores DESC LIMIT 1) AS max_nombre,
    (SELECT limbo_por_1000_mayores FROM ${limbo_ccaa} ORDER BY limbo_por_1000_mayores DESC LIMIT 1) AS max_valor,
    (SELECT comunidad FROM ${limbo_ccaa} ORDER BY limbo_por_1000_mayores LIMIT 1) AS min_nombre,
    (SELECT limbo_por_1000_mayores FROM ${limbo_ccaa} ORDER BY limbo_por_1000_mayores LIMIT 1) AS min_valor
```

```sql limbo_serie_ccaa
SELECT m.fecha, m.nombre AS comunidad, m.limbo_por_1000_mayores
FROM mother.dependencia_mensual m
WHERE m.cod IN (
    SELECT cod FROM ${limbo_ccaa} ORDER BY limbo_por_1000_mayores DESC LIMIT 4
) OR m.cod = '00'
ORDER BY m.fecha, comunidad
```

```sql prestaciones_tipo
SELECT CAST(anio AS INTEGER) AS anio, tipo, n
FROM (
    SELECT anio, fecha, prest_pe_cuidados_familiares, prest_teleasistencia, prest_ayuda_domicilio, prest_residencial,
        prest_pe_vinculada, prest_centros_dia, prest_prevencion + prest_pe_asistencia_personal AS otras
    FROM mother.dependencia_mensual
    WHERE cod = '00' AND (mes = 12 OR fecha = (SELECT max(fecha) FROM mother.dependencia_mensual))
) UNPIVOT (n FOR tipo IN (
    prest_pe_cuidados_familiares AS 'Paga por cuidados familiares',
    prest_teleasistencia AS 'Teleasistencia',
    prest_ayuda_domicilio AS 'Ayuda a domicilio',
    prest_residencial AS 'Residencia',
    prest_pe_vinculada AS 'Paga vinculada a un servicio',
    prest_centros_dia AS 'Centro de día',
    otras AS 'Prevención y asistente personal'
))
ORDER BY anio, tipo
```

```sql cuidadores
SELECT fecha, CAST(anio AS INTEGER) AS anio, convenios, mujeres_pct, convenios_por_100_pe_cuidados, prest_pe_cuidados_familiares,
    CASE CAST(mes AS INTEGER) WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(anio AS INTEGER) AS mes_texto
FROM mother.dependencia_cuidadores
WHERE cod = '00'
ORDER BY fecha
```

```sql cuidadores_hitos
SELECT
    (SELECT min(convenios) FROM ${cuidadores} WHERE fecha BETWEEN '2018-01-01' AND '2019-03-01') AS min_2019,
    (SELECT convenios FROM ${cuidadores} ORDER BY fecha DESC LIMIT 1) AS ult,
    (SELECT mes_texto FROM ${cuidadores} ORDER BY fecha DESC LIMIT 1) AS mes_ult,
    (SELECT mujeres_pct FROM ${cuidadores} ORDER BY fecha DESC LIMIT 1) AS mujeres_pct,
    (SELECT convenios_por_100_pe_cuidados FROM ${cuidadores} WHERE convenios_por_100_pe_cuidados IS NOT NULL ORDER BY fecha DESC LIMIT 1) AS por_100
```

```sql fallecidos
SELECT f.anio, f.meses, f.es_parcial, f.cod, f.nombre AS comunidad, t.ruta,
    f.fallecidos_en_espera, f.fallecidos_sin_valorar, f.fallecidos_pendientes_prestacion,
    f.fallecidos_solicitantes, f.en_espera_pct, f.en_espera_por_100k_mayores
FROM mother.dependencia_fallecidos f
LEFT JOIN mother.territorios t ON t.nivel = f.nivel AND t.cod = f.cod
ORDER BY f.anio, f.cod
```

```sql fallecidos_es
SELECT *, CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incompleto, ' || meses || ' meses)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt
FROM ${fallecidos} WHERE cod = '00' ORDER BY anio
```

```sql fallecidos_ultimo_completo
SELECT * FROM ${fallecidos_es} WHERE NOT es_parcial ORDER BY anio DESC LIMIT 1
```

```sql fallecidos_ccaa
SELECT comunidad, ruta, fallecidos_en_espera, en_espera_por_100k_mayores, en_espera_pct
FROM ${fallecidos}
WHERE cod <> '00' AND anio = (SELECT anio FROM ${fallecidos_ultimo_completo})
ORDER BY en_espera_por_100k_mayores DESC
```

```sql residencias
SELECT r.nivel, r.cod, r.nombre, t.ruta, CAST(r.anio AS INTEGER) AS anio,
    r.plazas, r.plazas_por_100_mayores, r.residentes_65_por_100_mayores, r.plazas_concertadas_pct,
    r.centros_privados_con_lucro_pct, r.ocupacion_pct, r.personal_por_100_plazas, r.residentes_65_grado_iii_pct,
    r.centros_mayores, r.centros_publicos, r.centros_publicos_gestion_privada, r.centros_privados_sin_lucro, r.centros_privados_con_lucro
FROM mother.dependencia_residencias r
LEFT JOIN mother.territorios t ON t.nivel = r.nivel AND t.cod = r.cod
ORDER BY r.nivel, r.cod
```

```sql residencias_es
SELECT * FROM ${residencias} WHERE nivel = 'pais'
```

```sql residencias_ccaa
SELECT * FROM ${residencias} WHERE nivel = 'ccaa' ORDER BY plazas_por_100_mayores DESC
```

```sql residencias_prov
SELECT cod AS cod_prov, nombre AS provincia, ruta, plazas, plazas_por_100_mayores, residentes_65_por_100_mayores, plazas_concertadas_pct
FROM ${residencias} WHERE nivel = 'provincia'
```

```sql residencias_extremos
SELECT
    (SELECT provincia FROM ${residencias_prov} ORDER BY plazas_por_100_mayores DESC LIMIT 1) AS max_nombre,
    (SELECT plazas_por_100_mayores FROM ${residencias_prov} ORDER BY plazas_por_100_mayores DESC LIMIT 1) AS max_valor,
    (SELECT provincia FROM ${residencias_prov} ORDER BY plazas_por_100_mayores LIMIT 1) AS min_nombre,
    (SELECT plazas_por_100_mayores FROM ${residencias_prov} ORDER BY plazas_por_100_mayores LIMIT 1) AS min_valor
```

```sql titularidad
SELECT 'Pública' AS titularidad, centros_publicos AS centros FROM ${residencias_es}
UNION ALL SELECT 'Pública de gestión privada', centros_publicos_gestion_privada FROM ${residencias_es}
UNION ALL SELECT 'Privada sin ánimo de lucro', centros_privados_sin_lucro FROM ${residencias_es}
UNION ALL SELECT 'Privada con ánimo de lucro', centros_privados_con_lucro FROM ${residencias_es}
```

```sql financ
SELECT CAST(anio AS INTEGER) AS anio, cod, nombre, es_parcial, age_pct, age_total_eur_real, gasto_certificado_eur_real,
    aportacion_ccaa_eur_real, gasto_por_atendida_eur_real, age_por_atendida_eur_real, gasto_por_mayor_eur_real, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.dependencia_financiacion
WHERE gasto_certificado_eur_real IS NOT NULL
ORDER BY anio, cod
```

```sql financ_es
SELECT * FROM ${financ} WHERE cod = '00' ORDER BY anio
```

```sql financ_reparto
SELECT anio, 'Administración General del Estado' AS pagador, age_total_eur_real / 1e6 AS meur, age_pct AS pct FROM ${financ_es}
UNION ALL
SELECT anio, 'Comunidades autónomas y usuarios', aportacion_ccaa_eur_real / 1e6, 100 - age_pct FROM ${financ_es}
ORDER BY anio, pagador
```

```sql financ_hitos
SELECT
    u.anio, u.anio_base, u.age_pct, u.gasto_por_atendida_eur_real, u.gasto_certificado_eur_real,
    i.anio AS anio_ini, i.age_pct AS age_pct_ini, i.gasto_por_atendida_eur_real AS gasto_por_atendida_ini,
    (SELECT min(age_pct) FROM ${financ_es}) AS age_pct_min,
    (SELECT anio FROM ${financ_es} ORDER BY age_pct LIMIT 1) AS age_pct_min_anio
FROM ${financ_es} u
JOIN ${financ_es} i ON i.anio = (SELECT min(anio) FROM ${financ_es})
WHERE u.anio = (SELECT max(anio) FROM ${financ_es})
```

```sql financ_ccaa
SELECT f.nombre AS comunidad, t.ruta, f.age_pct, f.gasto_por_atendida_eur_real, f.gasto_por_mayor_eur_real
FROM ${financ} f
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = f.cod
WHERE f.cod <> '00' AND f.anio = (SELECT max(anio) FROM ${financ_es})
ORDER BY f.gasto_por_mayor_eur_real DESC
```

```sql europa
SELECT cod_pais, pais, CAST(anio AS INTEGER) AS anio, es_ue, es_media_ue,
    gasto_cld_sanitario_pib_pct, camas_cld_por_1000_mayores, mayores_viven_solos_pct, cuidadores_informales_pct
FROM mother.dependencia_europa
```

```sql europa_gasto_serie
SELECT anio, pais, gasto_cld_sanitario_pib_pct
FROM ${europa}
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'NL', 'SE') AND gasto_cld_sanitario_pib_pct IS NOT NULL AND anio >= 2012
ORDER BY anio, pais
```

```sql europa_camas
WITH ult AS (
    SELECT cod_pais, max(anio) AS anio FROM ${europa} WHERE camas_cld_por_1000_mayores IS NOT NULL AND anio >= 2018 GROUP BY 1
)
SELECT e.pais, e.anio, e.camas_cld_por_1000_mayores,
    CASE WHEN e.cod_pais = 'ES' THEN 'España' WHEN e.cod_pais IN ('DE', 'FR', 'IT', 'PT') THEN 'Países de referencia' ELSE 'Otros países europeos' END AS grupo
FROM ${europa} e JOIN ult USING (cod_pais, anio)
WHERE e.cod_pais <> 'EU27_2020'
ORDER BY e.camas_cld_por_1000_mayores DESC
```

```sql europa_solos
SELECT anio, pais, mayores_viven_solos_pct
FROM ${europa}
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND mayores_viven_solos_pct IS NOT NULL
ORDER BY anio, pais
```

```sql europa_hitos
SELECT
    (SELECT camas_cld_por_1000_mayores FROM ${europa_camas} WHERE pais = 'España') AS camas_es,
    (SELECT anio FROM ${europa_camas} WHERE pais = 'España') AS camas_anio,
    (SELECT count(*) + 1 FROM ${europa_camas} WHERE camas_cld_por_1000_mayores > (SELECT camas_cld_por_1000_mayores FROM ${europa_camas} WHERE pais = 'España')) AS camas_puesto,
    (SELECT count(*) FROM ${europa_camas}) AS camas_paises,
    (SELECT mayores_viven_solos_pct FROM ${europa} WHERE cod_pais = 'ES' AND mayores_viven_solos_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS solos_es,
    (SELECT mayores_viven_solos_pct FROM ${europa} WHERE cod_pais = 'EU27_2020' AND mayores_viven_solos_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS solos_ue,
    (SELECT anio FROM ${europa} WHERE cod_pais = 'ES' AND mayores_viven_solos_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS solos_anio,
    (SELECT gasto_cld_sanitario_pib_pct FROM ${europa} WHERE cod_pais = 'ES' AND gasto_cld_sanitario_pib_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS gasto_es,
    (SELECT anio FROM ${europa} WHERE cod_pais = 'ES' AND gasto_cld_sanitario_pib_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS gasto_anio,
    (SELECT cuidadores_informales_pct FROM ${europa} WHERE cod_pais = 'ES' AND anio = 2019) AS cuidadores_es,
    (SELECT cuidadores_informales_pct FROM ${europa} WHERE cod_pais = 'EU27_2020' AND anio = 2019) AS cuidadores_ue
```

```sql proyeccion
SELECT CAST(anio AS INTEGER) AS anio, pais, poblacion_80_pct, poblacion_65_pct, dependencia_mayores
FROM mother.dependencia_proyeccion
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND anio <= 2070
ORDER BY anio, pais
```

```sql proyeccion_es
SELECT
    (SELECT poblacion_80_pct FROM ${proyeccion} WHERE pais = 'España' ORDER BY anio LIMIT 1) AS p80_ini,
    (SELECT anio FROM ${proyeccion} WHERE pais = 'España' ORDER BY anio LIMIT 1) AS anio_ini,
    (SELECT poblacion_80_pct FROM ${proyeccion} WHERE pais = 'España' AND anio = 2050) AS p80_2050,
    (SELECT poblacion_80_pct FROM ${proyeccion} WHERE pais = 'España' AND anio = 2070) AS p80_2070,
    (SELECT dependencia_mayores FROM ${proyeccion} WHERE pais = 'España' AND anio = 2050) AS dep_2050,
    (SELECT max(dependencia_mayores) FROM ${proyeccion} WHERE pais = 'España') AS dep_max,
    (SELECT anio FROM ${proyeccion} WHERE pais = 'España' ORDER BY dependencia_mayores DESC LIMIT 1) AS dep_max_anio,
    (SELECT dependencia_mayores FROM ${proyeccion} WHERE pais = 'España' ORDER BY anio LIMIT 1) AS dep_ini
```

# 🧓 Dependencia y cuidado de los mayores

Cuántas personas atiende el sistema de dependencia, cuántas esperan y cuánto, qué reciben, quién las cuida y quién lo paga. La ley de dependencia (Ley 39/2006) reconoce el derecho a una prestación a quien no puede valerse por sí mismo. La gestionan las comunidades autónomas y la financian ellas y el Estado. Las cifras van **por cada 1.000 personas de 65 años o más**, porque el peso de los mayores cambia mucho de una comunidad a otra, y los euros, **descontada la inflación**.

<Grid cols=4>
    <KpiCard
        title="Personas con prestación"
        value={hitos[0]?.con_prestacion_por_1000_mayores}
        formattedValue="{formatNumber(hitos[0]?.con_prestacion_por_1000_mayores, 0)} por 1.000 mayores"
        period="{hitos[0]?.mes_ult} · {formatNumber(hitos[0]?.con_prestacion, 0)} personas de todas las edades"
        direction="positive-up"
        source="IMSERSO"
        sparklineData={espana.map(d => ({...d, y: d.con_prestacion_por_1000_mayores}))}
    />
    <KpiCard
        title="Lista de espera"
        value={hitos[0]?.lista_espera_por_1000_mayores}
        formattedValue="{formatNumber(hitos[0]?.lista_espera_por_1000_mayores, 1)} por 1.000 mayores"
        period="{hitos[0]?.mes_ult} · {formatNumber(hitos[0]?.lista_espera, 0)} personas con derecho y sin prestación"
        direction="positive-down"
        source="IMSERSO"
        sparklineData={espana.map(d => ({...d, y: d.lista_espera_por_1000_mayores}))}
    />
    <KpiCard
        title="Tiempo medio oficial"
        value={gestion_es[0]?.dias_solicitud_pia}
        formattedValue="{formatNumber(gestion_es[0]?.dias_solicitud_pia, 0)} días"
        period="de la solicitud a la prestación · implícito con la cola actual: {formatNumber(gestion_es[0]?.espera_implicita_total_dias, 0)} días (elaboración propia)"
        direction="positive-down"
        source="IMSERSO"
        sparklineData={gestion_serie.map(d => ({...d, y: d.dias_solicitud_pia}))}
    />
    <KpiCard
        title="Plazas en residencias"
        value={residencias_es[0]?.plazas_por_100_mayores}
        formattedValue="{formatNumber(residencias_es[0]?.plazas_por_100_mayores, 1)} por 100 mayores"
        period="Censo {residencias_es[0]?.anio} · {formatNumber(residencias_es[0]?.plazas, 0)} plazas"
        source="IMSERSO"
    />
</Grid>

## ¿A cuántas personas atiende el sistema?

En {hitos[0]?.mes_ult} recibían alguna prestación {formatNumber(hitos[0]?.con_prestacion, 0)} personas, {formatNumber(hitos[0]?.con_prestacion_por_1000_mayores, 0)} por cada 1.000 personas de 65 años o más. En {hitos[0]?.mes_ini} eran {formatNumber(hitos[0]?.con_prestacion_ini, 0)} ({formatNumber(hitos[0]?.con_prestacion_1000_ini, 0)} por 1.000 mayores): un {formatNumber(hitos[0]?.con_prestacion_var, 0)} % más de personas atendidas, mientras la población de 65 y más creció un {formatNumber(hitos[0]?.poblacion_65_var, 0)} %. La cifra incluye a las personas atendidas menores de 65 años: la tasa compara el tamaño del sistema con la población mayor, no es la parte de los mayores que recibe ayuda.

<LineChart
    data={atendidos_series}
    x=fecha
    y=valor
    series=serie
    yFmt='#,##0'
    yAxisTitle="por 1.000 personas de 65 y más"
    colorPalette={['#94a3b8', '#0f766e']}
    title="Personas con derecho y personas con prestación por cada 1.000 mayores"
/>

Entre 2012 y 2015 el sistema se frenó: el Real Decreto-ley 20/2012 recortó la aportación del Estado y las cuantías, y retrasó la entrada de las personas con grado I, que no tuvieron derecho a prestación hasta julio de 2015. Por eso la línea de personas con derecho salta ese año.

## ¿Cuántas personas esperan?

La «lista de espera» oficial cuenta a las personas que tienen el derecho reconocido y todavía no reciben ninguna prestación. En {hitos[0]?.mes_ult} eran {formatNumber(hitos[0]?.lista_espera, 0)}, el {formatNumber(hitos[0]?.lista_espera_pct, 1)} % de las personas con derecho. El máximo de la serie fue de {formatNumber(hitos[0]?.lista_espera_max, 0)} personas en {hitos[0]?.lista_espera_max_mes}. Antes de esa lista hay otra cola: las solicitudes que todavía no se han valorado, {formatNumber(hitos[0]?.pendientes_valoracion, 0)} en {hitos[0]?.mes_ult}.

<LineChart
    data={espera_series}
    x=fecha
    y=valor
    series=serie
    yFmt='#,##0.0'
    yAxisTitle="por 1.000 personas de 65 y más"
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Personas que esperan, por cada 1.000 mayores"
/>

### Mueren esperando

El IMSERSO publica desde 2024 cuántas personas fallecen con la solicitud sin valorar o con el derecho reconocido y sin prestación. En {fallecidos_ultimo_completo[0]?.anio} fueron {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_en_espera, 0)}: {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_sin_valorar, 0)} sin valorar y {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_pendientes_prestacion, 0)} pendientes de prestación, el {formatNumber(fallecidos_ultimo_completo[0]?.en_espera_pct, 1)} % de todas las personas solicitantes que fallecieron ese año. Muchas de ellas habrían muerto igual: la dependencia llega sobre todo al final de la vida. La cifra no mide muertes causadas por la espera, sino ayudas que no llegaron a tiempo.

<BarChart
    data={fallecidos_es}
    x=anio_txt
    y=fallecidos_en_espera
    yFmt='#,##0'
    sort=false
    colorPalette={['#b91c1c']}
    title="Personas fallecidas sin valorar o con derecho y sin prestación"
/>

<BarChart
    data={fallecidos_ccaa}
    x=comunidad
    y=en_espera_por_100k_mayores
    swapXY=true
    yFmt='#,##0'
    colorPalette={['#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Fallecidas en espera en {fallecidos_ultimo_completo[0]?.anio} por cada 100.000 mayores"
/>

## ¿Cuánto se tarda? El tiempo oficial y el implícito

El IMSERSO da un tiempo medio de {formatNumber(gestion_es[0]?.dias_solicitud_pia, 0)} días desde la solicitud hasta la resolución de la prestación. Esa media solo cuenta a quien ya tiene resolución: quien sigue esperando no entra. SpainFacts calcula también un **tiempo implícito**: cuántos días tardaría en vaciarse la cola actual (solicitudes sin valorar y lista de espera) al ritmo al que se ha resuelto el último año. Con ese cálculo salen {formatNumber(gestion_es[0]?.espera_implicita_total_dias, 0)} días en España. En {tiempos_extremos[0]?.n_mayor} de las {tiempos_ccaa.length} comunidades el implícito supera al oficial.

<BarChart
    data={tiempos_graf}
    x=comunidad
    y=dias
    series=medida
    type=grouped
    swapXY=true
    yFmt='#,##0'
    colorPalette={['#94a3b8', '#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Días de espera de la solicitud a la prestación por comunidad"
/>

<p class="text-xs text-gray-500">Oficial: IMSERSO, media de las primeras resoluciones de prestación de los 12 meses anteriores. Implícito: elaboración propia, 365 × (solicitudes sin valorar / resoluciones de grado del último año + lista de espera / resoluciones de prestación del último año), con los mismos datos del IMSERSO. Andalucía, Aragón, Asturias, Canarias, Castilla y León, Madrid y País Vasco resuelven casi siempre el grado y la prestación a la vez. Método y límites en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/dependencia.md">docs/elaboracion-propia/dependencia.md</a>.</p>

El oficial más largo es el de {tiempos_extremos[0]?.of_max_nombre} ({formatNumber(tiempos_extremos[0]?.of_max, 0)} días) y el más corto el de {tiempos_extremos[0]?.of_min_nombre} ({formatNumber(tiempos_extremos[0]?.of_min, 0)}). Por el cálculo implícito, la espera más larga es la de {tiempos_extremos[0]?.imp_max_nombre}, con {formatNumber(tiempos_extremos[0]?.imp_max, 0)} días. La ley fija un plazo máximo de seis meses (180 días) para todo el procedimiento; en España había {formatNumber(gestion_es[0]?.pendientes_6m, 0)} personas que lo habían superado sin que la demora se debiera a ellas.

## El «limbo» de la dependencia, comunidad a comunidad

El «limbo» suma las dos colas: solicitudes sin valorar y personas con derecho y sin prestación. Es una **elaboración propia** con los datos del IMSERSO. Por cada 1.000 personas de 65 años o más, va de {formatNumber(limbo_extremos[0]?.max_valor, 1)} en {limbo_extremos[0]?.max_nombre} a {formatNumber(limbo_extremos[0]?.min_valor, 1)} en {limbo_extremos[0]?.min_nombre}.

<MapaEspana
    data={limbo_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="limbo_por_1000_mayores"
    valueFmt='#,##0.0'
    link="ruta"
    colorPalette={['#fef2f2', '#f87171', '#991b1b']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: IMSERSO, INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'limbo_por_1000_mayores', title: 'Limbo por 1.000 mayores', fmt: '#,##0.0'},
        {id: 'pendientes_valoracion_por_1000_mayores', title: 'Sin valorar por 1.000 mayores', fmt: '#,##0.0'},
        {id: 'lista_espera_por_1000_mayores', title: 'Lista de espera por 1.000 mayores', fmt: '#,##0.0'},
        {id: 'limbo', title: 'Personas en el limbo', fmt: '#,##0'}
    ]}
/>

<DataTable data={limbo_ccaa} rows=all link=ruta>
    <Column id=comunidad title="Comunidad" />
    <Column id=limbo_por_1000_mayores title="Limbo por 1.000 mayores" fmt='#,##0.0' contentType=colorscale colorScale=negative />
    <Column id=pendientes_valoracion_por_1000_mayores title="Sin valorar por 1.000 mayores" fmt='#,##0.0' />
    <Column id=lista_espera_por_1000_mayores title="Lista de espera por 1.000 mayores" fmt='#,##0.0' />
    <Column id=limbo_ampliado_por_1000_mayores title="Limbo ampliado (con la prestación aprobada que no llega) por 1.000 mayores" fmt='#,##0.0' />
    <Column id=pendientes_6m title="Más de 6 meses esperando" fmt='#,##0' />
    <Column id=con_prestacion_por_1000_mayores title="Atendidas por 1.000 mayores" fmt='#,##0' />
    <Column id=limbo title="Personas en el limbo" fmt='#,##0' />
</DataTable>

<LineChart
    data={limbo_serie_ccaa}
    x=fecha
    y=limbo_por_1000_mayores
    series=comunidad
    yFmt='#,##0'
    yAxisTitle="por 1.000 personas de 65 y más"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Limbo por 1.000 mayores: España y las cuatro comunidades con más"
/>

## ¿Servicios o una paga? Qué prestaciones se dan

La ley dice que la paga a la familia para que cuide en casa (prestación económica para cuidados en el entorno familiar) es excepcional y que lo normal son los servicios. En {hitos[0]?.mes_ult} esa paga era el {formatNumber(hitos[0]?.cuidados_familiares_pct, 1)} % de todas las prestaciones, frente al {formatNumber(hitos[0]?.cuidados_familiares_pct_ini, 1)} % de {hitos[0]?.mes_ini}. En número de prestaciones, lo que más ha crecido es la teleasistencia.

<BarChart
    data={prestaciones_tipo}
    x=anio
    y=n
    series=tipo
    type=stacked100
    xFmt='0'
    sort=false
    colorPalette={['#f59e0b', '#1d4ed8', '#0f766e', '#7c3aed', '#64748b', '#0ea5e9', '#cbd5e1']}
    title="Prestaciones de dependencia por tipo (% del total, diciembre de cada año y último mes)"
/>

### Las cuidadoras

Quien cobra la paga por cuidados familiares puede tener una persona cuidadora dada de alta en la Seguridad Social con un convenio especial. Desde abril de 2019 la cuota la paga el Estado (antes, entre 2012 y marzo de 2019, la pagaba la propia cuidadora, y en 2018 llegó a haber solo {formatNumber(cuidadores_hitos[0]?.min_2019, 0)} convenios). En {cuidadores_hitos[0]?.mes_ult} había {formatNumber(cuidadores_hitos[0]?.ult, 0)} convenios, uno por cada {formatNumber(100 / cuidadores_hitos[0]?.por_100, 1)} pagas por cuidados familiares; el {formatNumber(cuidadores_hitos[0]?.mujeres_pct, 0)} % son mujeres.

<LineChart
    data={cuidadores}
    x=fecha
    y=convenios
    yFmt='#,##0'
    yAxisTitle="convenios en alta"
    colorPalette={['#7c3aed']}
    title="Cuidadoras no profesionales con convenio especial en la Seguridad Social"
/>

## Residencias: plazas por cada 100 mayores

El censo del IMSERSO cuenta {formatNumber(residencias_es[0]?.plazas, 0)} plazas en centros residenciales, {formatNumber(residencias_es[0]?.plazas_por_100_mayores, 1)} por cada 100 personas de 65 años o más. El {formatNumber(residencias_es[0]?.plazas_concertadas_pct, 0)} % de las plazas permanentes son concertadas (las paga la administración en un centro privado o de gestión privada) y el {formatNumber(residencias_es[0]?.centros_privados_con_lucro_pct, 0)} % de los centros son privados con ánimo de lucro. Por provincia, las plazas van de {formatNumber(residencias_extremos[0]?.max_valor, 1)} por 100 mayores en {residencias_extremos[0]?.max_nombre} a {formatNumber(residencias_extremos[0]?.min_valor, 1)} en {residencias_extremos[0]?.min_nombre}.

<MapaEspana
    data={residencias_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="plazas_por_100_mayores"
    valueFmt='#,##0.0'
    link="ruta"
    colorPalette={['#f0fdfa', '#5eead4', '#0f766e']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: IMSERSO, INE"
    title="Plazas residenciales por cada 100 personas de 65 y más"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'plazas_por_100_mayores', title: 'Plazas por 100 mayores', fmt: '#,##0.0'},
        {id: 'residentes_65_por_100_mayores', title: 'Mayores residentes por 100 mayores', fmt: '#,##0.0'},
        {id: 'plazas_concertadas_pct', title: 'Plazas concertadas (%)', fmt: '#,##0'},
        {id: 'plazas', title: 'Plazas', fmt: '#,##0'}
    ]}
/>

<DataTable data={residencias_ccaa} rows=all link=ruta>
    <Column id=nombre title="Comunidad" />
    <Column id=plazas_por_100_mayores title="Plazas por 100 mayores" fmt='#,##0.0' contentType=colorscale colorScale=positive />
    <Column id=residentes_65_por_100_mayores title="Mayores residentes por 100 mayores" fmt='#,##0.0' />
    <Column id=plazas_concertadas_pct title="Plazas concertadas (%)" fmt='#,##0' />
    <Column id=centros_privados_con_lucro_pct title="Centros privados con lucro (%)" fmt='#,##0' />
    <Column id=ocupacion_pct title="Ocupación (%)" fmt='#,##0' />
    <Column id=personal_por_100_plazas title="Trabajadores por 100 plazas" fmt='#,##0' />
    <Column id=plazas title="Plazas" fmt='#,##0' />
</DataTable>

<BarChart
    data={titularidad}
    x=titularidad
    y=centros
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#0f766e']}
    title="Centros residenciales por titularidad y gestión (España, censo {residencias_es[0]?.anio})"
/>

<p class="text-xs text-gray-500">Censo de centros residenciales del IMSERSO. Las plazas, los centros y la titularidad incluyen las residencias para personas con discapacidad (el agregado provincial no las separa); los residentes sí se cuentan por edad. Censo con un solo año: no hay serie comparable (el censo anterior, de 2022, usaba otra metodología).</p>

## ¿Quién paga la dependencia?

La ley obliga a cada comunidad a aportar al menos lo mismo que el Estado (artículo 32 de la Ley 39/2006). En {financ_hitos[0]?.anio} la Administración General del Estado puso el {formatNumber(financ_hitos[0]?.age_pct, 0)} % del gasto en dependencia que certificaron las comunidades. El resto lo pagaron las comunidades y, con el copago, las personas usuarias. El mínimo de la serie fue el {formatNumber(financ_hitos[0]?.age_pct_min, 0)} % de {financ_hitos[0]?.age_pct_min_anio}. Por persona atendida, el gasto fue de {formatNumber(financ_hitos[0]?.gasto_por_atendida_eur_real, 0)} € en {financ_hitos[0]?.anio}, frente a {formatNumber(financ_hitos[0]?.gasto_por_atendida_ini, 0)} € en {financ_hitos[0]?.anio_ini}, en euros de {financ_hitos[0]?.anio_base}.

<BarChart
    data={financ_reparto}
    x=anio
    y=meur
    series=pagador
    type=stacked
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="millones de euros de {financ_hitos[0]?.anio_base}"
    colorPalette={['#1d4ed8', '#f59e0b']}
    title="Gasto en dependencia por quién lo paga, descontada la inflación"
/>

<LineChart
    data={financ_es}
    x=anio
    y=gasto_por_atendida_eur_real
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ de {financ_hitos[0]?.anio_base} al año"
    startingAtZero={false}
    colorPalette={['#0f766e']}
    title="Gasto público en dependencia por persona atendida, descontada la inflación"
/>

<DataTable data={financ_ccaa} rows=all link=ruta>
    <Column id=comunidad title="Comunidad" />
    <Column id=gasto_por_mayor_eur_real title="Gasto por persona de 65 y más (€)" fmt='#,##0' contentType=colorscale colorScale=positive />
    <Column id=gasto_por_atendida_eur_real title="Gasto por persona atendida (€)" fmt='#,##0' />
    <Column id=age_pct title="Pagado por el Estado (%)" fmt='#,##0' />
</DataTable>

<p class="text-xs text-gray-500">IMSERSO, financiación del SAAD: nivel mínimo (por persona atendida y grado) y nivel acordado (convenios con cada comunidad) que abona el Estado, y gasto en dependencia certificado por cada comunidad desde 2012. Navarra y País Vasco se financian por sus regímenes forales; Ceuta y Melilla las gestiona el IMSERSO y no entran. Gasto por persona atendida: gasto certificado entre las personas con prestación en diciembre. Euros constantes con el IPC del INE.</p>

## España en Europa

Eurostat solo compara entre países la parte sanitaria de los cuidados de larga duración (función HC.3 de las cuentas de salud). En España fue el {formatNumber(europa_hitos[0]?.gasto_es, 2)} % del PIB en {europa_hitos[0]?.gasto_anio}. La parte social, donde está casi todo el gasto en dependencia de las comunidades, no se recoge igual en todos los países. España tiene {formatNumber(europa_hitos[0]?.camas_es, 1)} camas en centros de cuidados de larga duración por cada 1.000 personas de 65 y más ({europa_hitos[0]?.camas_anio}), el puesto {europa_hitos[0]?.camas_puesto} de {europa_hitos[0]?.camas_paises} países europeos con dato.

<BarChart
    data={europa_camas}
    x=pais
    y=camas_cld_por_1000_mayores
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    seriesColors={{'España': '#b91c1c', 'Países de referencia': '#1d4ed8', 'Otros países europeos': '#94a3b8'}}
    title="Camas en centros de cuidados de larga duración por cada 1.000 personas de 65 y más (último año con dato)"
/>

<LineChart
    data={europa_gasto_serie}
    x=anio
    y=gasto_cld_sanitario_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    title="Gasto en cuidados de larga duración, parte sanitaria (HC.3), % del PIB"
/>

En España vive solo el {formatNumber(europa_hitos[0]?.solos_es, 1)} % de las personas de 65 y más ({europa_hitos[0]?.solos_anio}), frente al {formatNumber(europa_hitos[0]?.solos_ue, 1)} % de la media de la UE. Según la Encuesta Europea de Salud de 2019, el {formatNumber(europa_hitos[0]?.cuidadores_es, 1)} % de la población de 15 y más cuida al menos una vez por semana a alguien por edad o enfermedad (media UE: {formatNumber(europa_hitos[0]?.cuidadores_ue, 1)} %).

<LineChart
    data={europa_solos}
    x=anio
    y=mayores_viven_solos_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de las personas de 65 y más"
    startingAtZero={false}
    title="Personas de 65 y más que viven solas"
/>

## Un país que envejece: cuántos mayores habrá

Según las proyecciones de Eurostat (escenario base), las personas de 80 años o más pasarán del {formatNumber(proyeccion_es[0]?.p80_ini, 1)} % de la población en {proyeccion_es[0]?.anio_ini} al {formatNumber(proyeccion_es[0]?.p80_2050, 1)} % en 2050 y al {formatNumber(proyeccion_es[0]?.p80_2070, 1)} % en 2070. Es la edad en la que más se necesita el sistema de dependencia. Por cada 100 personas de 15 a 64 años habrá {formatNumber(proyeccion_es[0]?.dep_2050, 0)} de 65 o más en 2050, frente a {formatNumber(proyeccion_es[0]?.dep_ini, 0)} en {proyeccion_es[0]?.anio_ini}; el máximo, {formatNumber(proyeccion_es[0]?.dep_max, 0)}, llegaría hacia {proyeccion_es[0]?.dep_max_anio}.

<LineChart
    data={proyeccion}
    x=anio
    y=poblacion_80_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% de la población"
    title="Población de 80 años o más, % del total (proyección EUROPOP2023)"
/>

<LineChart
    data={proyeccion}
    x=anio
    y=dependencia_mayores
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="personas de 65+ por 100 de 15 a 64"
    title="Tasa de dependencia de los mayores (proyección EUROPOP2023)"
/>

Más sobre el envejecimiento en [Estructura por edades](/demografia/estructura-edades), sobre lo que cobran los mayores en [Pensiones](/cuentas-publicas/pensiones) y sobre la gestión privada de servicios públicos en [Público y privado](/sociedad/publico-privado).

---

**Fuentes y notas:** [IMSERSO, estadística mensual del Sistema para la Autonomía y Atención a la Dependencia](https://imserso.es/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual) (libros mensuales desde 2012, [histórico](https://imserso.es/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual/historico-informes-publicados); cuidadores no profesionales con convenio especial, datos de la TGSS; personas fallecidas por fase del procedimiento); [IMSERSO, financiación del SAAD](https://imserso.es/autonomia-personal-dependencia/sistema-autonomia-atencion-dependencia-saad/financiacion-saad) (niveles mínimo y acordado y gasto certificado por las comunidades); [IMSERSO, Censo de centros residenciales](https://imserso.es/el-imserso/documentacion/estadisticas/censo-de-centros-residenciales-en-espana) (agregado por provincia); Eurostat: [hlth_sha11_hc](https://ec.europa.eu/eurostat/databrowser/view/hlth_sha11_hc/default/table) (gasto en cuidados de larga duración, HC.3), [hlth_rs_bdltc](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_bdltc/default/table) (camas), [demo_pjanbroad](https://ec.europa.eu/eurostat/databrowser/view/demo_pjanbroad/default/table) (población de 65 y más), [ilc_lvps30](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvps30/default/table) (mayores que viven solos), [hlth_ehis_ic1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_ic1e/default/table) (cuidadores informales) y [proj_23ndbi](https://ec.europa.eu/eurostat/databrowser/view/proj_23ndbi/default/table) (proyecciones); [INE, padrón municipal](https://www.ine.es/jaxiT3/Tabla.htm?t=56940) para la población de 65 y más. Las cifras del IMSERSO son provisionales y se revisan. **Elaboración propia:** el «limbo» (solicitudes sin valorar más lista de espera), el tiempo de espera implícito, la aportación de las comunidades y el gasto por persona atendida; método en [docs/elaboracion-propia/dependencia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/dependencia.md). Euros deflactados con el IPC general del INE.
