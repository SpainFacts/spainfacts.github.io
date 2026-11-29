---
title: Long-term care for older people
description: "Spain's long-term care (dependency) system month by month: people served and on the waiting list per 1,000 people aged 65+, official and real waiting times by region, benefits, carers, care homes, who pays and comparison with Europe."
i18n_origen: eb6d11cf4bd7
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    // Months arrive from SQL in Spanish ('octubre de 2026')
    const MESES_EN = {enero: 'January', febrero: 'February', marzo: 'March', abril: 'April', mayo: 'May', junio: 'June', julio: 'July', agosto: 'August', septiembre: 'September', octubre: 'October', noviembre: 'November', diciembre: 'December'};
    const mesEn = (t) => { if (t == null) return t; const p = String(t).split(' '); return (MESES_EN[p[0]] ?? p[0]) + ' ' + p[p.length - 1]; };
    // Etiquetas de las series: llegan del SQL en castellano
    const TR = {
        "Personas con derecho a prestación": "People entitled to support",
        "Personas con prestación": "People receiving support",
        "Con derecho y sin prestación (lista de espera oficial)": "Entitled but without support (official waiting list)",
        "Solicitudes sin valorar": "Applications not yet assessed",
        "Oficial: media de las resoluciones del último año": "Official: average of decisions in the last year",
        "Implícito: cola actual / ritmo de resolución (elaboración propia)": "Implied: current queue / pace of decisions (own calculation)",
        "Paga por cuidados familiares": "Family care allowance",
        "Teleasistencia": "Telecare",
        "Ayuda a domicilio": "Home help",
        "Residencia": "Care home",
        "Paga vinculada a un servicio": "Allowance linked to a service",
        "Centro de día": "Day centre",
        "Prevención y asistente personal": "Prevention and personal assistant",
        "Pública": "Public",
        "Pública de gestión privada": "Public, privately managed",
        "Privada sin ánimo de lucro": "Private non-profit",
        "Privada con ánimo de lucro": "Private for-profit",
        "Administración General del Estado": "Central government",
        "Comunidades autónomas y usuarios": "Regions and users",
        "España": "Spain",
        "Países de referencia": "Reference countries",
        "Otros países europeos": "Other European countries"
    };
    const tr = (s) => TR[s] ?? s;
    const anioTxt = (s) => String(s ?? String()).replace('incompleto', "incomplete").replace('meses', "months");
    $: atendidos_t = atendidos_series.map(d => ({...d, serie: tr(d.serie)}));
    $: espera_t = espera_series.map(d => ({...d, serie: tr(d.serie)}));
    $: fallecidos_es_t = fallecidos_es.map(d => ({...d, anio_txt: anioTxt(d.anio_txt)}));
    $: tiempos_t = tiempos_graf.map(d => ({...d, medida: tr(d.medida)}));
    $: prestaciones_t = prestaciones_tipo.map(d => ({...d, tipo: tr(d.tipo)}));
    $: titularidad_t = titularidad.map(d => ({...d, titularidad: tr(d.titularidad)}));
    $: financ_reparto_t = financ_reparto.map(d => ({...d, pagador: tr(d.pagador)}));
    $: europa_camas_t = europa_camas.map(d => ({...d, grupo: tr(d.grupo)}));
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
SELECT g.nombre AS comunidad, '/en' || t.ruta AS ruta, g.dias_solicitud_pia, g.espera_implicita_total_dias,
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
    m.cod, m.nombre AS comunidad, '/en' || t.ruta AS ruta,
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
SELECT f.anio, f.meses, f.es_parcial, f.cod, f.nombre AS comunidad, '/en' || t.ruta AS ruta,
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
SELECT r.nivel, r.cod, r.nombre, '/en' || t.ruta AS ruta, CAST(r.anio AS INTEGER) AS anio,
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
SELECT f.nombre AS comunidad, '/en' || t.ruta AS ruta, f.age_pct, f.gasto_por_atendida_eur_real, f.gasto_por_mayor_eur_real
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

# 🧓 Long-term care for older people

How many people Spain's long-term care system (the «dependency» system) serves, how many are waiting and for how long, what they receive, who cares for them and who pays. The Dependency Act (Law 39/2006) gives anyone who cannot look after themselves the right to support. The regions run the system, and they and the central government fund it. Figures are given **per 1,000 people aged 65 or over**, because the weight of older people varies widely from one region to another, and euros are **adjusted for inflation**.

<Grid cols=4>
    <KpiCard
        title="People receiving support"
        value={hitos[0]?.con_prestacion_por_1000_mayores}
        formattedValue="{formatNumber(hitos[0]?.con_prestacion_por_1000_mayores, 0)} per 1,000 people 65+"
        period="{mesEn(hitos[0]?.mes_ult)} · {formatNumber(hitos[0]?.con_prestacion, 0)} people of all ages"
        direction="positive-up"
        source="IMSERSO"
        sparklineData={espana.map(d => ({...d, y: d.con_prestacion_por_1000_mayores}))}
    />
    <KpiCard
        title="Waiting list"
        value={hitos[0]?.lista_espera_por_1000_mayores}
        formattedValue="{formatNumber(hitos[0]?.lista_espera_por_1000_mayores, 1)} per 1,000 people 65+"
        period="{mesEn(hitos[0]?.mes_ult)} · {formatNumber(hitos[0]?.lista_espera, 0)} people entitled and without support"
        direction="positive-down"
        source="IMSERSO"
        sparklineData={espana.map(d => ({...d, y: d.lista_espera_por_1000_mayores}))}
    />
    <KpiCard
        title="Official average wait"
        value={gestion_es[0]?.dias_solicitud_pia}
        formattedValue="{formatNumber(gestion_es[0]?.dias_solicitud_pia, 0)} days"
        period="from application to support · implied by the current queue: {formatNumber(gestion_es[0]?.espera_implicita_total_dias, 0)} days (own calculation)"
        direction="positive-down"
        source="IMSERSO"
        sparklineData={gestion_serie.map(d => ({...d, y: d.dias_solicitud_pia}))}
    />
    <KpiCard
        title="Care home places"
        value={residencias_es[0]?.plazas_por_100_mayores}
        formattedValue="{formatNumber(residencias_es[0]?.plazas_por_100_mayores, 1)} per 100 people 65+"
        period="Census {residencias_es[0]?.anio} · {formatNumber(residencias_es[0]?.plazas, 0)} places"
        source="IMSERSO"
    />
</Grid>

## How many people does the system serve?

In {mesEn(hitos[0]?.mes_ult)}, {formatNumber(hitos[0]?.con_prestacion, 0)} people were receiving some kind of support, {formatNumber(hitos[0]?.con_prestacion_por_1000_mayores, 0)} for every 1,000 people aged 65 or over. In {mesEn(hitos[0]?.mes_ini)} there were {formatNumber(hitos[0]?.con_prestacion_ini, 0)} ({formatNumber(hitos[0]?.con_prestacion_1000_ini, 0)} per 1,000 people 65+): {formatNumber(hitos[0]?.con_prestacion_var, 0)}% more people served, while the population aged 65 and over grew by {formatNumber(hitos[0]?.poblacion_65_var, 0)}%. The figure includes people under 65 who receive support: the rate compares the size of the system with the older population; it is not the share of older people who receive help.

<LineChart
    data={atendidos_t}
    x=fecha
    y=valor
    series=serie
    yFmt='#,##0'
    yAxisTitle="per 1,000 people aged 65+"
    colorPalette={['#94a3b8', '#0f766e']}
    title="People entitled and people receiving support per 1,000 people aged 65+"
/>

Between 2012 and 2015 the system slowed down: Royal Decree-law 20/2012 cut the central government's contribution and the amounts paid, and delayed the entry of people with grade I dependency, who had no right to support until July 2015. That is why the line for people entitled jumps that year.

## How many people are waiting?

The official «waiting list» counts people whose entitlement has been recognised but who are not yet receiving any support. In {mesEn(hitos[0]?.mes_ult)} there were {formatNumber(hitos[0]?.lista_espera, 0)}, {formatNumber(hitos[0]?.lista_espera_pct, 1)}% of those entitled. The peak of the series was {formatNumber(hitos[0]?.lista_espera_max, 0)} people in {mesEn(hitos[0]?.lista_espera_max_mes)}. Before that list there is another queue: applications not yet assessed, {formatNumber(hitos[0]?.pendientes_valoracion, 0)} in {mesEn(hitos[0]?.mes_ult)}.

<LineChart
    data={espera_t}
    x=fecha
    y=valor
    series=serie
    yFmt='#,##0.0'
    yAxisTitle="per 1,000 people aged 65+"
    colorPalette={['#b91c1c', '#f59e0b']}
    title="People waiting, per 1,000 people aged 65+"
/>

### Dying while waiting

Since 2024 IMSERSO has published how many people die with their application still unassessed, or entitled and without support. In {fallecidos_ultimo_completo[0]?.anio} there were {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_en_espera, 0)}: {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_sin_valorar, 0)} not yet assessed and {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_pendientes_prestacion, 0)} awaiting support, {formatNumber(fallecidos_ultimo_completo[0]?.en_espera_pct, 1)}% of all applicants who died that year. Many of them would have died anyway: dependency comes mostly at the end of life. The figure does not measure deaths caused by waiting, but help that did not arrive in time.

<BarChart
    data={fallecidos_es_t}
    x=anio_txt
    y=fallecidos_en_espera
    yFmt='#,##0'
    sort=false
    colorPalette={['#b91c1c']}
    title="People who died unassessed or entitled and without support"
/>

<BarChart
    data={fallecidos_ccaa}
    x=comunidad
    y=en_espera_por_100k_mayores
    swapXY=true
    yFmt='#,##0'
    colorPalette={['#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Deaths while waiting in {fallecidos_ultimo_completo[0]?.anio} per 100,000 people aged 65+"
/>

## How long does it take? The official and the implied wait

IMSERSO gives an average of {formatNumber(gestion_es[0]?.dias_solicitud_pia, 0)} days from application to the decision on support. That average only counts people who already have a decision: those still waiting are left out. SpainFacts also calculates an **implied wait**: how many days it would take to clear the current queue (applications not yet assessed and the waiting list) at the pace of decisions over the last year. That gives {formatNumber(gestion_es[0]?.espera_implicita_total_dias, 0)} days for Spain. In {tiempos_extremos[0]?.n_mayor} of the {tiempos_ccaa.length} regions the implied wait is longer than the official one.

<BarChart
    data={tiempos_t}
    x=comunidad
    y=dias
    series=medida
    type=grouped
    swapXY=true
    yFmt='#,##0'
    colorPalette={['#94a3b8', '#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Days waiting from application to support, by region"
/>

<p class="text-xs text-gray-500">Official: IMSERSO, average of first decisions on support over the previous 12 months. Implied: own calculation, 365 × (applications not yet assessed / grade decisions in the last year + waiting list / support decisions in the last year), with the same IMSERSO data. Andalusia, Aragon, Asturias, the Canary Islands, Castile and León, Madrid and the Basque Country almost always decide the grade and the support at the same time. Method and limitations in <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/dependencia.md">docs/elaboracion-propia/dependencia.md</a>.</p>

The longest official wait is in {tiempos_extremos[0]?.of_max_nombre} ({formatNumber(tiempos_extremos[0]?.of_max, 0)} days) and the shortest in {tiempos_extremos[0]?.of_min_nombre} ({formatNumber(tiempos_extremos[0]?.of_min, 0)}). By the implied calculation, the longest wait is in {tiempos_extremos[0]?.imp_max_nombre}, with {formatNumber(tiempos_extremos[0]?.imp_max, 0)} days. The law sets a maximum of six months (180 days) for the whole procedure; in Spain {formatNumber(gestion_es[0]?.pendientes_6m, 0)} people had gone past it through no fault of their own.

## The dependency «limbo», region by region

The «limbo» adds up both queues: applications not yet assessed and people entitled without support. It is **SpainFacts' own calculation** with IMSERSO data. Per 1,000 people aged 65 or over, it ranges from {formatNumber(limbo_extremos[0]?.max_valor, 1)} in {limbo_extremos[0]?.max_nombre} to {formatNumber(limbo_extremos[0]?.min_valor, 1)} in {limbo_extremos[0]?.min_nombre}.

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: IMSERSO, INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'limbo_por_1000_mayores', title: 'Limbo per 1,000 people 65+', fmt: '#,##0.0'},
        {id: 'pendientes_valoracion_por_1000_mayores', title: 'Not yet assessed per 1,000 people 65+', fmt: '#,##0.0'},
        {id: 'lista_espera_por_1000_mayores', title: 'Waiting list per 1,000 people 65+', fmt: '#,##0.0'},
        {id: 'limbo', title: 'People in limbo', fmt: '#,##0'}
    ]}
/>

<DataTable data={limbo_ccaa} rows=all link=ruta>
    <Column id=comunidad title="Region" />
    <Column id=limbo_por_1000_mayores title="Limbo per 1,000 people 65+" fmt='#,##0.0' contentType=colorscale colorScale=negative />
    <Column id=pendientes_valoracion_por_1000_mayores title="Not yet assessed per 1,000 people 65+" fmt='#,##0.0' />
    <Column id=lista_espera_por_1000_mayores title="Waiting list per 1,000 people 65+" fmt='#,##0.0' />
    <Column id=limbo_ampliado_por_1000_mayores title="Extended limbo (support approved but not arriving) per 1,000 people 65+" fmt='#,##0.0' />
    <Column id=pendientes_6m title="Waiting more than 6 months" fmt='#,##0' />
    <Column id=con_prestacion_por_1000_mayores title="Served per 1,000 people 65+" fmt='#,##0' />
    <Column id=limbo title="People in limbo" fmt='#,##0' />
</DataTable>

<LineChart
    data={limbo_serie_ccaa}
    x=fecha
    y=limbo_por_1000_mayores
    series=comunidad
    yFmt='#,##0'
    yAxisTitle="per 1,000 people aged 65+"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Limbo per 1,000 people aged 65+: Spain and the four regions with the most"
/>

## Services or cash? What kind of support is given

The law says that the allowance paid to the family to provide care at home (the cash benefit for care in the family setting) is the exception and that services are the norm. In {mesEn(hitos[0]?.mes_ult)} that allowance was {formatNumber(hitos[0]?.cuidados_familiares_pct, 1)}% of all benefits, compared with {formatNumber(hitos[0]?.cuidados_familiares_pct_ini, 1)}% in {mesEn(hitos[0]?.mes_ini)}. By number of benefits, telecare is what has grown most.

<BarChart
    data={prestaciones_t}
    x=anio
    y=n
    series=tipo
    type=stacked100
    xFmt='0'
    sort=false
    colorPalette={['#f59e0b', '#1d4ed8', '#0f766e', '#7c3aed', '#64748b', '#0ea5e9', '#cbd5e1']}
    title="Dependency benefits by type (% of total, December of each year and latest month)"
/>

### The carers

Anyone receiving the family care allowance can have a carer registered with Social Security under a special agreement. Since April 2019 the central government has paid the contributions (before that, between 2012 and March 2019, the carer paid them herself, and in 2018 there were only {formatNumber(cuidadores_hitos[0]?.min_2019, 0)} agreements). In {mesEn(cuidadores_hitos[0]?.mes_ult)} there were {formatNumber(cuidadores_hitos[0]?.ult, 0)} agreements, one for every {formatNumber(100 / cuidadores_hitos[0]?.por_100, 1)} family care allowances; {formatNumber(cuidadores_hitos[0]?.mujeres_pct, 0)}% are women.

<LineChart
    data={cuidadores}
    x=fecha
    y=convenios
    yFmt='#,##0'
    yAxisTitle="agreements in force"
    colorPalette={['#7c3aed']}
    title="Non-professional carers with a special Social Security agreement"
/>

## Care homes: places per 100 people aged 65+

The IMSERSO census counts {formatNumber(residencias_es[0]?.plazas, 0)} places in residential centres, {formatNumber(residencias_es[0]?.plazas_por_100_mayores, 1)} for every 100 people aged 65 or over. {formatNumber(residencias_es[0]?.plazas_concertadas_pct, 0)}% of permanent places are contracted places (paid for by the authorities in a private or privately managed centre) and {formatNumber(residencias_es[0]?.centros_privados_con_lucro_pct, 0)}% of centres are private for-profit. By province, places range from {formatNumber(residencias_extremos[0]?.max_valor, 1)} per 100 people 65+ in {residencias_extremos[0]?.max_nombre} to {formatNumber(residencias_extremos[0]?.min_valor, 1)} in {residencias_extremos[0]?.min_nombre}.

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: IMSERSO, INE"
    title="Residential places per 100 people aged 65+"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'plazas_por_100_mayores', title: 'Places per 100 people 65+', fmt: '#,##0.0'},
        {id: 'residentes_65_por_100_mayores', title: 'Residents 65+ per 100 people 65+', fmt: '#,##0.0'},
        {id: 'plazas_concertadas_pct', title: 'Contracted places (%)', fmt: '#,##0'},
        {id: 'plazas', title: 'Places', fmt: '#,##0'}
    ]}
/>

<DataTable data={residencias_ccaa} rows=all link=ruta>
    <Column id=nombre title="Region" />
    <Column id=plazas_por_100_mayores title="Places per 100 people 65+" fmt='#,##0.0' contentType=colorscale colorScale=positive />
    <Column id=residentes_65_por_100_mayores title="Residents 65+ per 100 people 65+" fmt='#,##0.0' />
    <Column id=plazas_concertadas_pct title="Contracted places (%)" fmt='#,##0' />
    <Column id=centros_privados_con_lucro_pct title="Private for-profit centres (%)" fmt='#,##0' />
    <Column id=ocupacion_pct title="Occupancy (%)" fmt='#,##0' />
    <Column id=personal_por_100_plazas title="Staff per 100 places" fmt='#,##0' />
    <Column id=plazas title="Places" fmt='#,##0' />
</DataTable>

<BarChart
    data={titularidad_t}
    x=titularidad
    y=centros
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#0f766e']}
    title="Residential centres by ownership and management (Spain, {residencias_es[0]?.anio} census)"
/>

<p class="text-xs text-gray-500">IMSERSO census of residential centres. Places, centres and ownership include homes for people with disabilities (the provincial aggregate does not separate them); residents are counted by age. Single-year census: there is no comparable series (the previous census, from 2022, used a different method).</p>

## Who pays for long-term care?

The law requires each region to contribute at least as much as the central government (article 32 of Law 39/2006). In {financ_hitos[0]?.anio} the central government paid {formatNumber(financ_hitos[0]?.age_pct, 0)}% of the dependency spending certified by the regions. The rest was paid by the regions and, through co-payments, by users. The low point of the series was {formatNumber(financ_hitos[0]?.age_pct_min, 0)}% in {financ_hitos[0]?.age_pct_min_anio}. Per person served, spending was €{formatNumber(financ_hitos[0]?.gasto_por_atendida_eur_real, 0)} in {financ_hitos[0]?.anio}, compared with €{formatNumber(financ_hitos[0]?.gasto_por_atendida_ini, 0)} in {financ_hitos[0]?.anio_ini}, in {financ_hitos[0]?.anio_base} euros.

<BarChart
    data={financ_reparto_t}
    x=anio
    y=meur
    series=pagador
    type=stacked
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="millions of {financ_hitos[0]?.anio_base} euros"
    colorPalette={['#1d4ed8', '#f59e0b']}
    title="Dependency spending by who pays, adjusted for inflation"
/>

<LineChart
    data={financ_es}
    x=anio
    y=gasto_por_atendida_eur_real
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="{financ_hitos[0]?.anio_base} € per year"
    startingAtZero={false}
    colorPalette={['#0f766e']}
    title="Public dependency spending per person served, adjusted for inflation"
/>

<DataTable data={financ_ccaa} rows=all link=ruta>
    <Column id=comunidad title="Region" />
    <Column id=gasto_por_mayor_eur_real title="Spending per person aged 65+ (€)" fmt='#,##0' contentType=colorscale colorScale=positive />
    <Column id=gasto_por_atendida_eur_real title="Spending per person served (€)" fmt='#,##0' />
    <Column id=age_pct title="Paid by central government (%)" fmt='#,##0' />
</DataTable>

<p class="text-xs text-gray-500">IMSERSO, SAAD funding: minimum level (per person served and grade) and agreed level (agreements with each region) paid by the central government, and dependency spending certified by each region since 2012. Navarre and the Basque Country are funded under their foral systems; Ceuta and Melilla are run by IMSERSO and are not included. Spending per person served: certified spending divided by people receiving support in December. Constant euros with the INE CPI.</p>

## Spain in Europe

Eurostat only compares across countries the health part of long-term care (function HC.3 of the health accounts). In Spain it was {formatNumber(europa_hitos[0]?.gasto_es, 2)}% of GDP in {europa_hitos[0]?.gasto_anio}. The social part, which holds almost all of the regions' dependency spending, is not recorded the same way in every country. Spain has {formatNumber(europa_hitos[0]?.camas_es, 1)} beds in long-term care facilities per 1,000 people aged 65 or over ({europa_hitos[0]?.camas_anio}), position {europa_hitos[0]?.camas_puesto} of {europa_hitos[0]?.camas_paises} European countries with data.

<BarChart
    data={europa_camas_t}
    x=pais
    y=camas_cld_por_1000_mayores
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    seriesColors={{'Spain': '#b91c1c', 'Reference countries': '#1d4ed8', 'Other European countries': '#94a3b8'}}
    title="Beds in long-term care facilities per 1,000 people aged 65+ (latest year with data)"
/>

<LineChart
    data={europa_gasto_serie}
    x=anio
    y=gasto_cld_sanitario_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of GDP"
    title="Long-term care spending, health part (HC.3), % of GDP"
/>

In Spain {formatNumber(europa_hitos[0]?.solos_es, 1)}% of people aged 65 and over live alone ({europa_hitos[0]?.solos_anio}), compared with {formatNumber(europa_hitos[0]?.solos_ue, 1)}% on average in the EU. According to the 2019 European Health Interview Survey, {formatNumber(europa_hitos[0]?.cuidadores_es, 1)}% of people aged 15 and over care at least once a week for someone because of age or illness (EU average: {formatNumber(europa_hitos[0]?.cuidadores_ue, 1)}%).

<LineChart
    data={europa_solos}
    x=anio
    y=mayores_viven_solos_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% of people aged 65+"
    startingAtZero={false}
    title="People aged 65+ living alone"
/>

## An ageing country: how many older people there will be

According to Eurostat's projections (baseline scenario), people aged 80 or over will go from {formatNumber(proyeccion_es[0]?.p80_ini, 1)}% of the population in {proyeccion_es[0]?.anio_ini} to {formatNumber(proyeccion_es[0]?.p80_2050, 1)}% in 2050 and {formatNumber(proyeccion_es[0]?.p80_2070, 1)}% in 2070. That is the age at which the dependency system is needed most. For every 100 people aged 15 to 64 there will be {formatNumber(proyeccion_es[0]?.dep_2050, 0)} aged 65 or over in 2050, compared with {formatNumber(proyeccion_es[0]?.dep_ini, 0)} in {proyeccion_es[0]?.anio_ini}; the peak, {formatNumber(proyeccion_es[0]?.dep_max, 0)}, would come around {proyeccion_es[0]?.dep_max_anio}.

<LineChart
    data={proyeccion}
    x=anio
    y=poblacion_80_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of population"
    title="Population aged 80 or over, % of total (EUROPOP2023 projection)"
/>

<LineChart
    data={proyeccion}
    x=anio
    y=dependencia_mayores
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="people 65+ per 100 aged 15–64"
    title="Old-age dependency ratio (EUROPOP2023 projection)"
/>

More on ageing in [Age structure](/en/demografia/estructura-edades), on what older people receive in [Pensions](/en/cuentas-publicas/pensiones) and on private management of public services in [Public and private](/en/sociedad/publico-privado).

---

**Sources and notes:** [IMSERSO, monthly statistics of the System for Autonomy and Dependency Care](https://imserso.es/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual) (monthly books since 2012, [archive](https://imserso.es/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual/historico-informes-publicados); non-professional carers with a special agreement, TGSS data; deaths by stage of the procedure); [IMSERSO, SAAD funding](https://imserso.es/autonomia-personal-dependencia/sistema-autonomia-atencion-dependencia-saad/financiacion-saad) (minimum and agreed levels and spending certified by the regions); [IMSERSO, census of residential centres](https://imserso.es/el-imserso/documentacion/estadisticas/censo-de-centros-residenciales-en-espana) (aggregate by province); Eurostat: [hlth_sha11_hc](https://ec.europa.eu/eurostat/databrowser/view/hlth_sha11_hc/default/table) (long-term care spending, HC.3), [hlth_rs_bdltc](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_bdltc/default/table) (beds), [demo_pjanbroad](https://ec.europa.eu/eurostat/databrowser/view/demo_pjanbroad/default/table) (population 65+), [ilc_lvps30](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvps30/default/table) (older people living alone), [hlth_ehis_ic1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_ic1e/default/table) (informal carers) and [proj_23ndbi](https://ec.europa.eu/eurostat/databrowser/view/proj_23ndbi/default/table) (projections); [INE, municipal register](https://www.ine.es/jaxiT3/Tabla.htm?t=56940) for the population aged 65+. IMSERSO figures are provisional and are revised. **Own calculation:** the «limbo» (applications not yet assessed plus waiting list), the implied waiting time, the regions' contribution and spending per person served; method in [docs/elaboracion-propia/dependencia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/dependencia.md). Euros deflated with the INE general CPI.
