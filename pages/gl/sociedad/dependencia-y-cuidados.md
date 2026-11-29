---
title: Dependencia e coidado dos maiores
description: "O sistema de dependencia en España mes a mes: persoas atendidas e en lista de espera por cada 1.000 maiores, tempo de espera oficial e real por comunidade, prestacións, coidadoras, residencias, quen o paga e comparación con Europa."
i18n_origen: eb6d11cf4bd7
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    // Os meses chegan do SQL en castelán ('octubre de 2026')
    const mesesGl = {enero: 'xaneiro', febrero: 'febreiro', marzo: 'marzo', abril: 'abril', mayo: 'maio', junio: 'xuño', julio: 'xullo', agosto: 'agosto', septiembre: 'setembro', octubre: 'outubro', noviembre: 'novembro', diciembre: 'decembro'};
    const mesGl = (t) => (t == null ? t : String(t).replace(/^(\S+) de /, (m, mes) => (mesesGl[mes] ?? mes) + ' de '));
    // Etiquetas de las series: llegan del SQL en castellano
    const TR = {
        "Personas con derecho a prestación": "Persoas con dereito a prestación",
        "Personas con prestación": "Persoas con prestación",
        "Con derecho y sin prestación (lista de espera oficial)": "Con dereito e sen prestación (lista de espera oficial)",
        "Solicitudes sin valorar": "Solicitudes sen valorar",
        "Oficial: media de las resoluciones del último año": "Oficial: media das resolucións do último ano",
        "Implícito: cola actual / ritmo de resolución (elaboración propia)": "Implícito: cola actual / ritmo de resolución (elaboración propia)",
        "Paga por cuidados familiares": "Paga por coidados familiares",
        "Teleasistencia": "Teleasistencia",
        "Ayuda a domicilio": "Axuda no fogar",
        "Residencia": "Residencia",
        "Paga vinculada a un servicio": "Paga vinculada a un servizo",
        "Centro de día": "Centro de día",
        "Prevención y asistente personal": "Prevención e asistente persoal",
        "Pública": "Pública",
        "Pública de gestión privada": "Pública de xestión privada",
        "Privada sin ánimo de lucro": "Privada sen ánimo de lucro",
        "Privada con ánimo de lucro": "Privada con ánimo de lucro",
        "Administración General del Estado": "Administración Xeral do Estado",
        "Comunidades autónomas y usuarios": "Comunidades autónomas e usuarios",
        "España": "España",
        "Países de referencia": "Países de referencia",
        "Otros países europeos": "Outros países europeos"
    };
    const tr = (s) => TR[s] ?? s;
    const anioTxt = (s) => String(s ?? String()).replace('incompleto', "incompleto").replace('meses', "meses");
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
SELECT g.nombre AS comunidad, '/gl' || t.ruta AS ruta, g.dias_solicitud_pia, g.espera_implicita_total_dias,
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
    m.cod, m.nombre AS comunidad, '/gl' || t.ruta AS ruta,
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
SELECT f.anio, f.meses, f.es_parcial, f.cod, f.nombre AS comunidad, '/gl' || t.ruta AS ruta,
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
SELECT r.nivel, r.cod, r.nombre, '/gl' || t.ruta AS ruta, CAST(r.anio AS INTEGER) AS anio,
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
SELECT f.nombre AS comunidad, '/gl' || t.ruta AS ruta, f.age_pct, f.gasto_por_atendida_eur_real, f.gasto_por_mayor_eur_real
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

# 🧓 Dependencia e coidado dos maiores

Cantas persoas atende o sistema de dependencia, cantas agardan e canto tempo, que reciben, quen as coida e quen o paga. A lei de dependencia (Lei 39/2006) recoñece o dereito a unha prestación a quen non pode valerse por si mesmo. Xestiónana as comunidades autónomas e finánciana elas e o Estado. As cifras van **por cada 1.000 persoas de 65 anos ou máis**, porque o peso dos maiores cambia moito dunha comunidade a outra, e os euros, **descontada a inflación**.

<Grid cols=4>
    <KpiCard
        title="Persoas con prestación"
        value={hitos[0]?.con_prestacion_por_1000_mayores}
        formattedValue="{formatNumber(hitos[0]?.con_prestacion_por_1000_mayores, 0)} por 1.000 maiores"
        period="{mesGl(hitos[0]?.mes_ult)} · {formatNumber(hitos[0]?.con_prestacion, 0)} persoas de todas as idades"
        direction="positive-up"
        source="IMSERSO"
        sparklineData={espana.map(d => ({...d, y: d.con_prestacion_por_1000_mayores}))}
    />
    <KpiCard
        title="Lista de espera"
        value={hitos[0]?.lista_espera_por_1000_mayores}
        formattedValue="{formatNumber(hitos[0]?.lista_espera_por_1000_mayores, 1)} por 1.000 maiores"
        period="{mesGl(hitos[0]?.mes_ult)} · {formatNumber(hitos[0]?.lista_espera, 0)} persoas con dereito e sen prestación"
        direction="positive-down"
        source="IMSERSO"
        sparklineData={espana.map(d => ({...d, y: d.lista_espera_por_1000_mayores}))}
    />
    <KpiCard
        title="Tempo medio oficial"
        value={gestion_es[0]?.dias_solicitud_pia}
        formattedValue="{formatNumber(gestion_es[0]?.dias_solicitud_pia, 0)} días"
        period="da solicitude á prestación · implícito coa cola actual: {formatNumber(gestion_es[0]?.espera_implicita_total_dias, 0)} días (elaboración propia)"
        direction="positive-down"
        source="IMSERSO"
        sparklineData={gestion_serie.map(d => ({...d, y: d.dias_solicitud_pia}))}
    />
    <KpiCard
        title="Prazas en residencias"
        value={residencias_es[0]?.plazas_por_100_mayores}
        formattedValue="{formatNumber(residencias_es[0]?.plazas_por_100_mayores, 1)} por 100 maiores"
        period="Censo {residencias_es[0]?.anio} · {formatNumber(residencias_es[0]?.plazas, 0)} prazas"
        source="IMSERSO"
    />
</Grid>

## A cantas persoas atende o sistema?

En {mesGl(hitos[0]?.mes_ult)} recibían algunha prestación {formatNumber(hitos[0]?.con_prestacion, 0)} persoas, {formatNumber(hitos[0]?.con_prestacion_por_1000_mayores, 0)} por cada 1.000 persoas de 65 anos ou máis. En {mesGl(hitos[0]?.mes_ini)} eran {formatNumber(hitos[0]?.con_prestacion_ini, 0)} ({formatNumber(hitos[0]?.con_prestacion_1000_ini, 0)} por 1.000 maiores): un {formatNumber(hitos[0]?.con_prestacion_var, 0)} % máis de persoas atendidas, mentres a poboación de 65 e máis medrou un {formatNumber(hitos[0]?.poblacion_65_var, 0)} %. A cifra inclúe as persoas atendidas menores de 65 anos: a taxa compara o tamaño do sistema coa poboación maior, non é a parte dos maiores que recibe axuda.

<LineChart
    data={atendidos_t}
    x=fecha
    y=valor
    series=serie
    yFmt='#,##0'
    yAxisTitle="por 1.000 persoas de 65 e máis"
    colorPalette={['#94a3b8', '#0f766e']}
    title="Persoas con dereito e persoas con prestación por cada 1.000 maiores"
/>

Entre 2012 e 2015 o sistema freouse: o Real decreto lei 20/2012 recortou a achega do Estado e as contías, e atrasou a entrada das persoas con grao I, que non tiveron dereito a prestación ata xullo de 2015. Por iso a liña de persoas con dereito salta ese ano.

## Cantas persoas agardan?

A «lista de espera» oficial conta as persoas que teñen o dereito recoñecido e aínda non reciben ningunha prestación. En {mesGl(hitos[0]?.mes_ult)} eran {formatNumber(hitos[0]?.lista_espera, 0)}, o {formatNumber(hitos[0]?.lista_espera_pct, 1)} % das persoas con dereito. O máximo da serie foi de {formatNumber(hitos[0]?.lista_espera_max, 0)} persoas en {mesGl(hitos[0]?.lista_espera_max_mes)}. Antes desa lista hai outra cola: as solicitudes que aínda non se valoraron, {formatNumber(hitos[0]?.pendientes_valoracion, 0)} en {mesGl(hitos[0]?.mes_ult)}.

<LineChart
    data={espera_t}
    x=fecha
    y=valor
    series=serie
    yFmt='#,##0.0'
    yAxisTitle="por 1.000 persoas de 65 e máis"
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Persoas que agardan, por cada 1.000 maiores"
/>

### Morren agardando

O IMSERSO publica desde 2024 cantas persoas morren coa solicitude sen valorar ou co dereito recoñecido e sen prestación. En {fallecidos_ultimo_completo[0]?.anio} foron {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_en_espera, 0)}: {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_sin_valorar, 0)} sen valorar e {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_pendientes_prestacion, 0)} pendentes de prestación, o {formatNumber(fallecidos_ultimo_completo[0]?.en_espera_pct, 1)} % de todas as persoas solicitantes que morreron ese ano. Moitas delas morrerían igual: a dependencia chega sobre todo ao final da vida. A cifra non mide mortes causadas pola espera, senón axudas que non chegaron a tempo.

<BarChart
    data={fallecidos_es_t}
    x=anio_txt
    y=fallecidos_en_espera
    yFmt='#,##0'
    sort=false
    colorPalette={['#b91c1c']}
    title="Persoas falecidas sen valorar ou con dereito e sen prestación"
/>

<BarChart
    data={fallecidos_ccaa}
    x=comunidad
    y=en_espera_por_100k_mayores
    swapXY=true
    yFmt='#,##0'
    colorPalette={['#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Falecidas en espera en {fallecidos_ultimo_completo[0]?.anio} por cada 100.000 maiores"
/>

## Canto se tarda? O tempo oficial e o implícito

O IMSERSO dá un tempo medio de {formatNumber(gestion_es[0]?.dias_solicitud_pia, 0)} días desde a solicitude ata a resolución da prestación. Esa media só conta a quen xa ten resolución: quen segue agardando non entra. SpainFacts calcula tamén un **tempo implícito**: cantos días tardaría en baleirarse a cola actual (solicitudes sen valorar e lista de espera) ao ritmo ao que se resolveu o último ano. Con ese cálculo saen {formatNumber(gestion_es[0]?.espera_implicita_total_dias, 0)} días en España. En {tiempos_extremos[0]?.n_mayor} das {tiempos_ccaa.length} comunidades o implícito supera o oficial.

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
    title="Días de espera da solicitude á prestación por comunidade"
/>

<p class="text-xs text-gray-500">Oficial: IMSERSO, media das primeiras resolucións de prestación dos 12 meses anteriores. Implícito: elaboración propia, 365 × (solicitudes sen valorar / resolucións de grao do último ano + lista de espera / resolucións de prestación do último ano), cos mesmos datos do IMSERSO. Andalucía, Aragón, Asturias, Canarias, Castela e León, Madrid e o País Vasco resolven case sempre o grao e a prestación á vez. Método e límites en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/dependencia.md">docs/elaboracion-propia/dependencia.md</a>.</p>

O oficial máis longo é o de {tiempos_extremos[0]?.of_max_nombre} ({formatNumber(tiempos_extremos[0]?.of_max, 0)} días) e o máis curto o de {tiempos_extremos[0]?.of_min_nombre} ({formatNumber(tiempos_extremos[0]?.of_min, 0)}). Polo cálculo implícito, a espera máis longa é a de {tiempos_extremos[0]?.imp_max_nombre}, con {formatNumber(tiempos_extremos[0]?.imp_max, 0)} días. A lei fixa un prazo máximo de seis meses (180 días) para todo o procedemento; en España había {formatNumber(gestion_es[0]?.pendientes_6m, 0)} persoas que o superaran sen que a demora se debese a elas.

## O «limbo» da dependencia, comunidade a comunidade

O «limbo» suma as dúas colas: solicitudes sen valorar e persoas con dereito e sen prestación. É unha **elaboración propia** cos datos do IMSERSO. Por cada 1.000 persoas de 65 anos ou máis, vai de {formatNumber(limbo_extremos[0]?.max_valor, 1)} en {limbo_extremos[0]?.max_nombre} a {formatNumber(limbo_extremos[0]?.min_valor, 1)} en {limbo_extremos[0]?.min_nombre}.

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
        {id: 'limbo_por_1000_mayores', title: 'Limbo por 1.000 maiores', fmt: '#,##0.0'},
        {id: 'pendientes_valoracion_por_1000_mayores', title: 'Sen valorar por 1.000 maiores', fmt: '#,##0.0'},
        {id: 'lista_espera_por_1000_mayores', title: 'Lista de espera por 1.000 maiores', fmt: '#,##0.0'},
        {id: 'limbo', title: 'Persoas no limbo', fmt: '#,##0'}
    ]}
/>

<DataTable data={limbo_ccaa} rows=all link=ruta>
    <Column id=comunidad title="Comunidade" />
    <Column id=limbo_por_1000_mayores title="Limbo por 1.000 maiores" fmt='#,##0.0' contentType=colorscale colorScale=negative />
    <Column id=pendientes_valoracion_por_1000_mayores title="Sen valorar por 1.000 maiores" fmt='#,##0.0' />
    <Column id=lista_espera_por_1000_mayores title="Lista de espera por 1.000 maiores" fmt='#,##0.0' />
    <Column id=limbo_ampliado_por_1000_mayores title="Limbo ampliado (coa prestación aprobada que non chega) por 1.000 maiores" fmt='#,##0.0' />
    <Column id=pendientes_6m title="Máis de 6 meses agardando" fmt='#,##0' />
    <Column id=con_prestacion_por_1000_mayores title="Atendidas por 1.000 maiores" fmt='#,##0' />
    <Column id=limbo title="Persoas no limbo" fmt='#,##0' />
</DataTable>

<LineChart
    data={limbo_serie_ccaa}
    x=fecha
    y=limbo_por_1000_mayores
    series=comunidad
    yFmt='#,##0'
    yAxisTitle="por 1.000 persoas de 65 e máis"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Limbo por 1.000 maiores: España e as catro comunidades con máis"
/>

## Servizos ou unha paga? Que prestacións se dan

A lei di que a paga á familia para que coide na casa (prestación económica para coidados no contorno familiar) é excepcional e que o normal son os servizos. En {mesGl(hitos[0]?.mes_ult)} esa paga era o {formatNumber(hitos[0]?.cuidados_familiares_pct, 1)} % de todas as prestacións, fronte ao {formatNumber(hitos[0]?.cuidados_familiares_pct_ini, 1)} % de {mesGl(hitos[0]?.mes_ini)}. En número de prestacións, o que máis medrou é a teleasistencia.

<BarChart
    data={prestaciones_t}
    x=anio
    y=n
    series=tipo
    type=stacked100
    xFmt='0'
    sort=false
    colorPalette={['#f59e0b', '#1d4ed8', '#0f766e', '#7c3aed', '#64748b', '#0ea5e9', '#cbd5e1']}
    title="Prestacións de dependencia por tipo (% do total, decembro de cada ano e último mes)"
/>

### As coidadoras

Quen cobra a paga por coidados familiares pode ter unha persoa coidadora dada de alta na Seguridade Social cun convenio especial. Desde abril de 2019 a cota págaa o Estado (antes, entre 2012 e marzo de 2019, pagábaa a propia coidadora, e en 2018 chegou a haber só {formatNumber(cuidadores_hitos[0]?.min_2019, 0)} convenios). En {mesGl(cuidadores_hitos[0]?.mes_ult)} había {formatNumber(cuidadores_hitos[0]?.ult, 0)} convenios, un por cada {formatNumber(100 / cuidadores_hitos[0]?.por_100, 1)} pagas por coidados familiares; o {formatNumber(cuidadores_hitos[0]?.mujeres_pct, 0)} % son mulleres.

<LineChart
    data={cuidadores}
    x=fecha
    y=convenios
    yFmt='#,##0'
    yAxisTitle="convenios en alta"
    colorPalette={['#7c3aed']}
    title="Coidadoras non profesionais con convenio especial na Seguridade Social"
/>

## Residencias: prazas por cada 100 maiores

O censo do IMSERSO conta {formatNumber(residencias_es[0]?.plazas, 0)} prazas en centros residenciais, {formatNumber(residencias_es[0]?.plazas_por_100_mayores, 1)} por cada 100 persoas de 65 anos ou máis. O {formatNumber(residencias_es[0]?.plazas_concertadas_pct, 0)} % das prazas permanentes son concertadas (págaas a administración nun centro privado ou de xestión privada) e o {formatNumber(residencias_es[0]?.centros_privados_con_lucro_pct, 0)} % dos centros son privados con ánimo de lucro. Por provincia, as prazas van de {formatNumber(residencias_extremos[0]?.max_valor, 1)} por 100 maiores en {residencias_extremos[0]?.max_nombre} a {formatNumber(residencias_extremos[0]?.min_valor, 1)} en {residencias_extremos[0]?.min_nombre}.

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
    title="Prazas residenciais por cada 100 persoas de 65 e máis"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'plazas_por_100_mayores', title: 'Prazas por 100 maiores', fmt: '#,##0.0'},
        {id: 'residentes_65_por_100_mayores', title: 'Maiores residentes por 100 maiores', fmt: '#,##0.0'},
        {id: 'plazas_concertadas_pct', title: 'Prazas concertadas (%)', fmt: '#,##0'},
        {id: 'plazas', title: 'Prazas', fmt: '#,##0'}
    ]}
/>

<DataTable data={residencias_ccaa} rows=all link=ruta>
    <Column id=nombre title="Comunidade" />
    <Column id=plazas_por_100_mayores title="Prazas por 100 maiores" fmt='#,##0.0' contentType=colorscale colorScale=positive />
    <Column id=residentes_65_por_100_mayores title="Maiores residentes por 100 maiores" fmt='#,##0.0' />
    <Column id=plazas_concertadas_pct title="Prazas concertadas (%)" fmt='#,##0' />
    <Column id=centros_privados_con_lucro_pct title="Centros privados con lucro (%)" fmt='#,##0' />
    <Column id=ocupacion_pct title="Ocupación (%)" fmt='#,##0' />
    <Column id=personal_por_100_plazas title="Traballadores por 100 prazas" fmt='#,##0' />
    <Column id=plazas title="Prazas" fmt='#,##0' />
</DataTable>

<BarChart
    data={titularidad_t}
    x=titularidad
    y=centros
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#0f766e']}
    title="Centros residenciais por titularidade e xestión (España, censo {residencias_es[0]?.anio})"
/>

<p class="text-xs text-gray-500">Censo de centros residenciais do IMSERSO. As prazas, os centros e a titularidade inclúen as residencias para persoas con discapacidade (o agregado provincial non as separa); os residentes si se contan por idade. Censo dun só ano: non hai serie comparable (o censo anterior, de 2022, usaba outra metodoloxía).</p>

## Quen paga a dependencia?

A lei obriga cada comunidade a achegar polo menos o mesmo ca o Estado (artigo 32 da Lei 39/2006). En {financ_hitos[0]?.anio} a Administración Xeral do Estado puxo o {formatNumber(financ_hitos[0]?.age_pct, 0)} % do gasto en dependencia que certificaron as comunidades. O resto pagárono as comunidades e, co copagamento, as persoas usuarias. O mínimo da serie foi o {formatNumber(financ_hitos[0]?.age_pct_min, 0)} % de {financ_hitos[0]?.age_pct_min_anio}. Por persoa atendida, o gasto foi de {formatNumber(financ_hitos[0]?.gasto_por_atendida_eur_real, 0)} € en {financ_hitos[0]?.anio}, fronte a {formatNumber(financ_hitos[0]?.gasto_por_atendida_ini, 0)} € en {financ_hitos[0]?.anio_ini}, en euros de {financ_hitos[0]?.anio_base}.

<BarChart
    data={financ_reparto_t}
    x=anio
    y=meur
    series=pagador
    type=stacked
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="millóns de euros de {financ_hitos[0]?.anio_base}"
    colorPalette={['#1d4ed8', '#f59e0b']}
    title="Gasto en dependencia segundo quen o paga, descontada a inflación"
/>

<LineChart
    data={financ_es}
    x=anio
    y=gasto_por_atendida_eur_real
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ de {financ_hitos[0]?.anio_base} ao ano"
    startingAtZero={false}
    colorPalette={['#0f766e']}
    title="Gasto público en dependencia por persoa atendida, descontada a inflación"
/>

<DataTable data={financ_ccaa} rows=all link=ruta>
    <Column id=comunidad title="Comunidade" />
    <Column id=gasto_por_mayor_eur_real title="Gasto por persoa de 65 e máis (€)" fmt='#,##0' contentType=colorscale colorScale=positive />
    <Column id=gasto_por_atendida_eur_real title="Gasto por persoa atendida (€)" fmt='#,##0' />
    <Column id=age_pct title="Pagado polo Estado (%)" fmt='#,##0' />
</DataTable>

<p class="text-xs text-gray-500">IMSERSO, financiamento do SAAD: nivel mínimo (por persoa atendida e grao) e nivel acordado (convenios con cada comunidade) que aboa o Estado, e gasto en dependencia certificado por cada comunidade desde 2012. Navarra e o País Vasco finánciense polos seus réximes forais; Ceuta e Melilla xestiónaas o IMSERSO e non entran. Gasto por persoa atendida: gasto certificado entre as persoas con prestación en decembro. Euros constantes co IPC do INE.</p>

## España en Europa

Eurostat só compara entre países a parte sanitaria dos coidados de longa duración (función HC.3 das contas de saúde). En España foi o {formatNumber(europa_hitos[0]?.gasto_es, 2)} % do PIB en {europa_hitos[0]?.gasto_anio}. A parte social, onde está case todo o gasto en dependencia das comunidades, non se recolle igual en todos os países. España ten {formatNumber(europa_hitos[0]?.camas_es, 1)} camas en centros de coidados de longa duración por cada 1.000 persoas de 65 e máis ({europa_hitos[0]?.camas_anio}), o posto {europa_hitos[0]?.camas_puesto} de {europa_hitos[0]?.camas_paises} países europeos con dato.

<BarChart
    data={europa_camas_t}
    x=pais
    y=camas_cld_por_1000_mayores
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    seriesColors={{'España': '#b91c1c', 'Países de referencia': '#1d4ed8', 'Outros países europeos': '#94a3b8'}}
    title="Camas en centros de coidados de longa duración por cada 1.000 persoas de 65 e máis (último ano con dato)"
/>

<LineChart
    data={europa_gasto_serie}
    x=anio
    y=gasto_cld_sanitario_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% do PIB"
    title="Gasto en coidados de longa duración, parte sanitaria (HC.3), % do PIB"
/>

En España vive soa o {formatNumber(europa_hitos[0]?.solos_es, 1)} % das persoas de 65 e máis ({europa_hitos[0]?.solos_anio}), fronte ao {formatNumber(europa_hitos[0]?.solos_ue, 1)} % da media da UE. Segundo a Enquisa Europea de Saúde de 2019, o {formatNumber(europa_hitos[0]?.cuidadores_es, 1)} % da poboación de 15 e máis coida polo menos unha vez por semana a alguén por idade ou enfermidade (media UE: {formatNumber(europa_hitos[0]?.cuidadores_ue, 1)} %).

<LineChart
    data={europa_solos}
    x=anio
    y=mayores_viven_solos_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% das persoas de 65 e máis"
    startingAtZero={false}
    title="Persoas de 65 e máis que viven soas"
/>

## Un país que envellece: cantos maiores haberá

Segundo as proxeccións de Eurostat (escenario base), as persoas de 80 anos ou máis pasarán do {formatNumber(proyeccion_es[0]?.p80_ini, 1)} % da poboación en {proyeccion_es[0]?.anio_ini} ao {formatNumber(proyeccion_es[0]?.p80_2050, 1)} % en 2050 e ao {formatNumber(proyeccion_es[0]?.p80_2070, 1)} % en 2070. É a idade na que máis se necesita o sistema de dependencia. Por cada 100 persoas de 15 a 64 anos haberá {formatNumber(proyeccion_es[0]?.dep_2050, 0)} de 65 ou máis en 2050, fronte a {formatNumber(proyeccion_es[0]?.dep_ini, 0)} en {proyeccion_es[0]?.anio_ini}; o máximo, {formatNumber(proyeccion_es[0]?.dep_max, 0)}, chegaría cara a {proyeccion_es[0]?.dep_max_anio}.

<LineChart
    data={proyeccion}
    x=anio
    y=poblacion_80_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% da poboación"
    title="Poboación de 80 anos ou máis, % do total (proxección EUROPOP2023)"
/>

<LineChart
    data={proyeccion}
    x=anio
    y=dependencia_mayores
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="persoas de 65+ por 100 de 15 a 64"
    title="Taxa de dependencia dos maiores (proxección EUROPOP2023)"
/>

Máis sobre o envellecemento en [Estrutura por idades](/gl/demografia/estructura-edades), sobre o que cobran os maiores en [Pensións](/gl/cuentas-publicas/pensiones) e sobre a xestión privada de servizos públicos en [Público e privado](/gl/sociedad/publico-privado).

---

**Fontes e notas:** [IMSERSO, estatística mensual do Sistema para a Autonomía e Atención á Dependencia](https://imserso.es/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual) (libros mensuais desde 2012, [histórico](https://imserso.es/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual/historico-informes-publicados); coidadores non profesionais con convenio especial, datos da TGSS; persoas falecidas por fase do procedemento); [IMSERSO, financiamento do SAAD](https://imserso.es/autonomia-personal-dependencia/sistema-autonomia-atencion-dependencia-saad/financiacion-saad) (niveis mínimo e acordado e gasto certificado polas comunidades); [IMSERSO, Censo de centros residenciais](https://imserso.es/el-imserso/documentacion/estadisticas/censo-de-centros-residenciales-en-espana) (agregado por provincia); Eurostat: [hlth_sha11_hc](https://ec.europa.eu/eurostat/databrowser/view/hlth_sha11_hc/default/table) (gasto en coidados de longa duración, HC.3), [hlth_rs_bdltc](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_bdltc/default/table) (camas), [demo_pjanbroad](https://ec.europa.eu/eurostat/databrowser/view/demo_pjanbroad/default/table) (poboación de 65 e máis), [ilc_lvps30](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvps30/default/table) (maiores que viven sós), [hlth_ehis_ic1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_ic1e/default/table) (coidadores informais) e [proj_23ndbi](https://ec.europa.eu/eurostat/databrowser/view/proj_23ndbi/default/table) (proxeccións); [INE, padrón municipal](https://www.ine.es/jaxiT3/Tabla.htm?t=56940) para a poboación de 65 e máis. As cifras do IMSERSO son provisionais e revísanse. **Elaboración propia:** o «limbo» (solicitudes sen valorar máis lista de espera), o tempo de espera implícito, a achega das comunidades e o gasto por persoa atendida; método en [docs/elaboracion-propia/dependencia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/dependencia.md). Euros deflactados co IPC xeral do INE.
