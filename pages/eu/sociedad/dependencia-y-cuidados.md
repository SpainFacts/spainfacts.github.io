---
title: Mendekotasuna eta adinekoen zainketa
description: "Espainiako mendekotasun-sistema hilabetez hilabete: artatutako pertsonak eta itxaron-zerrendan daudenak 1.000 adineko bakoitzeko, itxaronaldi ofiziala eta erreala erkidegoka, prestazioak, zaintzaileak, egoitzak, nork ordaintzen duen eta Europarekiko alderaketa."
i18n_origen: eb6d11cf4bd7
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    // Urteen atzizkiak: 2021ean, 2022an, 2011n · 2021eko, 2022ko
    const urteK = (y) => { const n = Number(y) % 100, k = n < 20 ? n : n % 20; return [1, 5, 10, 15].includes(k); };
    const urteN = (y) => { const n = Number(y) % 100, k = n < 20 ? n : n % 20; return k === 11 || (n === 0 && Number(y) % 1000 === 0); };
    const urtean = (y) => (y == null ? String() : `${y}${urteN(y) ? 'n' : urteK(y) ? 'ean' : 'an'}`);
    const urteko = (y) => (y == null ? String() : `${y}${urteK(y) ? 'eko' : 'ko'}`);
    // Hilabeteak (datuetan gaztelaniaz datoz): 'octubre de 2026' -> '2026ko urria' / '2026ko urrian'
    const HIL_EU = {
        enero: ['urtarrila', 'urtarrilean'], febrero: ['otsaila', 'otsailean'], marzo: ['martxoa', 'martxoan'],
        abril: ['apirila', 'apirilean'], mayo: ['maiatza', 'maiatzean'], junio: ['ekaina', 'ekainean'],
        julio: ['uztaila', 'uztailean'], agosto: ['abuztua', 'abuztuan'], septiembre: ['iraila', 'irailean'],
        octubre: ['urria', 'urrian'], noviembre: ['azaroa', 'azaroan'], diciembre: ['abendua', 'abenduan']
    };
    const hilabetea = (s, kasua = 0) => {
        const m = String(s ?? String()).match(/^([a-z]+) de (\d{4})$/);
        return m && HIL_EU[m[1]] ? `${urteko(m[2])} ${HIL_EU[m[1]][kasua]}` : (s ?? String());
    };
    // Etiquetas de las series: llegan del SQL en castellano
    const TR = {
        "Personas con derecho a prestación": "Prestaziorako eskubidea duten pertsonak",
        "Personas con prestación": "Prestazioa duten pertsonak",
        "Con derecho y sin prestación (lista de espera oficial)": "Eskubidearekin eta prestaziorik gabe (itxaron-zerrenda ofiziala)",
        "Solicitudes sin valorar": "Baloratu gabeko eskaerak",
        "Oficial: media de las resoluciones del último año": "Ofiziala: azken urteko ebazpenen batez bestekoa",
        "Implícito: cola actual / ritmo de resolución (elaboración propia)": "Inplizitua: egungo ilara / ebazpen-erritmoa (egileen kalkulua)",
        "Paga por cuidados familiares": "Familia-zainketarako ordainsaria",
        "Teleasistencia": "Teleasistentzia",
        "Ayuda a domicilio": "Etxez etxeko laguntza",
        "Residencia": "Egoitza",
        "Paga vinculada a un servicio": "Zerbitzu bati lotutako ordainsaria",
        "Centro de día": "Eguneko zentroa",
        "Prevención y asistente personal": "Prebentzioa eta laguntzaile pertsonala",
        "Pública": "Publikoa",
        "Pública de gestión privada": "Publikoa, kudeaketa pribatukoa",
        "Privada sin ánimo de lucro": "Pribatua, irabazi-asmorik gabea",
        "Privada con ánimo de lucro": "Pribatua, irabazi-asmoduna",
        "Administración General del Estado": "Estatuko Administrazio Orokorra",
        "Comunidades autónomas y usuarios": "Autonomia-erkidegoak eta erabiltzaileak",
        "España": "Espainia",
        "Países de referencia": "Erreferentziako herrialdeak",
        "Otros países europeos": "Europako beste herrialde batzuk"
    };
    const tr = (s) => TR[s] ?? s;
    const anioTxt = (s) => String(s ?? String()).replace('incompleto', "osatu gabea").replace('meses', "hilabete");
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
SELECT g.nombre AS comunidad, '/eu' || t.ruta AS ruta, g.dias_solicitud_pia, g.espera_implicita_total_dias,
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
    m.cod, m.nombre AS comunidad, '/eu' || t.ruta AS ruta,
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
SELECT f.anio, f.meses, f.es_parcial, f.cod, f.nombre AS comunidad, '/eu' || t.ruta AS ruta,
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
SELECT r.nivel, r.cod, r.nombre, '/eu' || t.ruta AS ruta, CAST(r.anio AS INTEGER) AS anio,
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
SELECT f.nombre AS comunidad, '/eu' || t.ruta AS ruta, f.age_pct, f.gasto_por_atendida_eur_real, f.gasto_por_mayor_eur_real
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

# 🧓 Mendekotasuna eta adinekoen zainketa

Mendekotasun-sistemak zenbat pertsona artatzen dituen, zenbat dauden zain eta zenbat denboraz, zer jasotzen duten, nork zaintzen dituen eta nork ordaintzen duen. Mendekotasunaren legeak (39/2006 Legea) prestazio baterako eskubidea aitortzen dio bere kabuz moldatu ezin denari. Autonomia-erkidegoek kudeatzen dute, eta haiek eta Estatuak finantzatzen. Zifrak **65 urteko edo gehiagoko 1.000 pertsona bakoitzeko** ematen dira, adinekoen pisua asko aldatzen delako erkidego batetik bestera, eta euroak, **inflazioa kenduta**.

<Grid cols=4>
    <KpiCard
        title="Prestazioa duten pertsonak"
        value={hitos[0]?.con_prestacion_por_1000_mayores}
        formattedValue="{formatNumber(hitos[0]?.con_prestacion_por_1000_mayores, 0)} 1.000 adineko bakoitzeko"
        period="{hilabetea(hitos[0]?.mes_ult)} · adin guztietako {formatNumber(hitos[0]?.con_prestacion, 0)} pertsona"
        direction="positive-up"
        source="IMSERSO"
        sparklineData={espana.map(d => ({...d, y: d.con_prestacion_por_1000_mayores}))}
    />
    <KpiCard
        title="Itxaron-zerrenda"
        value={hitos[0]?.lista_espera_por_1000_mayores}
        formattedValue="{formatNumber(hitos[0]?.lista_espera_por_1000_mayores, 1)} 1.000 adineko bakoitzeko"
        period="{hilabetea(hitos[0]?.mes_ult)} · eskubidea bai baina prestaziorik ez duten {formatNumber(hitos[0]?.lista_espera, 0)} pertsona"
        direction="positive-down"
        source="IMSERSO"
        sparklineData={espana.map(d => ({...d, y: d.lista_espera_por_1000_mayores}))}
    />
    <KpiCard
        title="Batez besteko denbora ofiziala"
        value={gestion_es[0]?.dias_solicitud_pia}
        formattedValue="{formatNumber(gestion_es[0]?.dias_solicitud_pia, 0)} egun"
        period="eskaeratik prestaziora · egungo ilararekin inplizitua: {formatNumber(gestion_es[0]?.espera_implicita_total_dias, 0)} egun (egileen kalkulua)"
        direction="positive-down"
        source="IMSERSO"
        sparklineData={gestion_serie.map(d => ({...d, y: d.dias_solicitud_pia}))}
    />
    <KpiCard
        title="Egoitzetako plazak"
        value={residencias_es[0]?.plazas_por_100_mayores}
        formattedValue="{formatNumber(residencias_es[0]?.plazas_por_100_mayores, 1)} 100 adineko bakoitzeko"
        period="{urteko(residencias_es[0]?.anio)} errolda · {formatNumber(residencias_es[0]?.plazas, 0)} plaza"
        source="IMSERSO"
    />
</Grid>

## Zenbat pertsona artatzen ditu sistemak?

{hilabetea(hitos[0]?.mes_ult, 1)}, {formatNumber(hitos[0]?.con_prestacion, 0)} pertsonak jasotzen zuten prestazioren bat: {formatNumber(hitos[0]?.con_prestacion_por_1000_mayores, 0)}, 65 urteko edo gehiagoko 1.000 pertsona bakoitzeko. {hilabetea(hitos[0]?.mes_ini, 1)}, {formatNumber(hitos[0]?.con_prestacion_ini, 0)} ziren ({formatNumber(hitos[0]?.con_prestacion_1000_ini, 0)} 1.000 adineko bakoitzeko): artatutako pertsonak % {formatNumber(hitos[0]?.con_prestacion_var, 0)} gehiago, eta 65 urteko eta gehiagoko biztanleria, berriz, % {formatNumber(hitos[0]?.poblacion_65_var, 0)} hazi zen. Zifran 65 urtetik beherako pertsona artatuak ere sartzen dira: tasak sistemaren tamaina adineko biztanleriarekin alderatzen du; ez da laguntza jasotzen duten adinekoen proportzioa.

<LineChart
    data={atendidos_t}
    x=fecha
    y=valor
    series=serie
    yFmt='#,##0'
    yAxisTitle="65 urteko eta gehiagoko 1.000 pertsona bakoitzeko"
    colorPalette={['#94a3b8', '#0f766e']}
    title="Eskubidea duten pertsonak eta prestazioa dutenak, 1.000 adineko bakoitzeko"
/>

2012tik 2015era sistema moteldu egin zen: 20/2012 Errege Lege Dekretuak Estatuaren ekarpena eta zenbatekoak murriztu zituen, eta I. graduko pertsonen sarrera atzeratu zuen; haiek ez zuten prestaziorako eskubiderik izan 2015eko uztailera arte. Horregatik egiten du jauzi urte horretan eskubidea dutenen lerroak.

## Zenbat pertsona daude zain?

«Itxaron-zerrenda» ofizialak eskubidea aitortuta izan eta oraindik prestaziorik jasotzen ez duten pertsonak zenbatzen ditu. {hilabetea(hitos[0]?.mes_ult, 1)} {formatNumber(hitos[0]?.lista_espera, 0)} ziren, eskubidea dutenen % {formatNumber(hitos[0]?.lista_espera_pct, 1)}. Serieko gehienekoa {formatNumber(hitos[0]?.lista_espera_max, 0)} pertsona izan zen ({hilabetea(hitos[0]?.lista_espera_max_mes)}). Zerrenda horren aurretik beste ilara bat dago: oraindik baloratu ez diren eskaerak, {formatNumber(hitos[0]?.pendientes_valoracion, 0)} {hilabetea(hitos[0]?.mes_ult, 1)}.

<LineChart
    data={espera_t}
    x=fecha
    y=valor
    series=serie
    yFmt='#,##0.0'
    yAxisTitle="65 urteko eta gehiagoko 1.000 pertsona bakoitzeko"
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Zain dauden pertsonak, 1.000 adineko bakoitzeko"
/>

### Zain zeudela hil direnak

IMSERSOk 2024az geroztik argitaratzen du zenbat pertsona hiltzen diren eskaera baloratu gabe edo eskubidea aitortuta eta prestaziorik gabe. {urtean(fallecidos_ultimo_completo[0]?.anio)} {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_en_espera, 0)} izan ziren: {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_sin_valorar, 0)} baloratu gabe eta {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_pendientes_prestacion, 0)} prestazioaren zain, urte hartan hildako eskatzaile guztien % {formatNumber(fallecidos_ultimo_completo[0]?.en_espera_pct, 1)}. Horietako asko berdin hilko ziren: mendekotasuna batez ere bizitzaren amaieran iristen da. Zifrak ez ditu itxaronaldiak eragindako heriotzak neurtzen, garaiz iritsi ez ziren laguntzak baizik.

<BarChart
    data={fallecidos_es_t}
    x=anio_txt
    y=fallecidos_en_espera
    yFmt='#,##0'
    sort=false
    colorPalette={['#b91c1c']}
    title="Baloratu gabe edo eskubidearekin eta prestaziorik gabe hildako pertsonak"
/>

<BarChart
    data={fallecidos_ccaa}
    x=comunidad
    y=en_espera_por_100k_mayores
    swapXY=true
    yFmt='#,##0'
    colorPalette={['#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Zain zeudela hildakoak ({fallecidos_ultimo_completo[0]?.anio}), 100.000 adineko bakoitzeko"
/>

## Zenbat denbora behar da? Denbora ofiziala eta inplizitua

IMSERSOren arabera, batez beste {formatNumber(gestion_es[0]?.dias_solicitud_pia, 0)} egun igarotzen dira eskaeratik prestazioaren ebazpenera arte. Batez besteko horrek ebazpena dutenak bakarrik zenbatzen ditu: zain jarraitzen dutenak ez dira sartzen. SpainFactsek **denbora inplizitua** ere kalkulatzen du: egungo ilara (baloratu gabeko eskaerak eta itxaron-zerrenda) hustutzeko zenbat egun beharko liratekeen, azken urteko ebazpen-erritmoan. Kalkulu horrekin {formatNumber(gestion_es[0]?.espera_implicita_total_dias, 0)} egun ateratzen dira Espainian. Inplizitua ofiziala baino handiagoa da {tiempos_extremos[0]?.n_mayor} erkidegotan ({tiempos_ccaa.length} guztira).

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
    title="Itxaron-egunak eskaeratik prestaziora, erkidegoka"
/>

<p class="text-xs text-gray-500">Ofiziala: IMSERSO, aurreko 12 hilabeteetako lehen prestazio-ebazpenen batez bestekoa. Inplizitua: egileen kalkulua, 365 × (baloratu gabeko eskaerak / azken urteko gradu-ebazpenak + itxaron-zerrenda / azken urteko prestazio-ebazpenak), IMSERSOren datu berberekin. Andaluziak, Aragoik, Asturiasek, Kanariek, Gaztela eta Leonek, Madrilek eta Euskadik ia beti batera ebazten dituzte gradua eta prestazioa. Metodoa eta mugak: <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/dependencia.md">docs/elaboracion-propia/dependencia.md</a>.</p>

Ofizial luzeena {tiempos_extremos[0]?.of_max_nombre} erkidegokoa da ({formatNumber(tiempos_extremos[0]?.of_max, 0)} egun) eta laburrena {tiempos_extremos[0]?.of_min_nombre} erkidegokoa ({formatNumber(tiempos_extremos[0]?.of_min, 0)}). Kalkulu inplizituaren arabera, itxaronaldirik luzeena {tiempos_extremos[0]?.imp_max_nombre} erkidegokoa da: {formatNumber(tiempos_extremos[0]?.imp_max, 0)} egun. Legeak sei hilabeteko (180 egun) epe maximoa ezartzen du prozedura osorako; Espainian {formatNumber(gestion_es[0]?.pendientes_6m, 0)} pertsonak zuten epe hori gaindituta, beren erruz izan gabe.

## Mendekotasunaren «linboa», erkidegoz erkidego

«Linboak» bi ilarak batzen ditu: baloratu gabeko eskaerak eta eskubidea izan baina prestaziorik ez duten pertsonak. **Egileen kalkulua** da, IMSERSOren datuekin. 65 urteko edo gehiagoko 1.000 pertsona bakoitzeko, {formatNumber(limbo_extremos[0]?.max_valor, 1)} ({limbo_extremos[0]?.max_nombre}) eta {formatNumber(limbo_extremos[0]?.min_valor, 1)} ({limbo_extremos[0]?.min_nombre}) artean dago.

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: IMSERSO, INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'limbo_por_1000_mayores', title: 'Linboa 1.000 adineko bakoitzeko', fmt: '#,##0.0'},
        {id: 'pendientes_valoracion_por_1000_mayores', title: 'Baloratu gabe 1.000 adineko bakoitzeko', fmt: '#,##0.0'},
        {id: 'lista_espera_por_1000_mayores', title: 'Itxaron-zerrenda 1.000 adineko bakoitzeko', fmt: '#,##0.0'},
        {id: 'limbo', title: 'Linboan dauden pertsonak', fmt: '#,##0'}
    ]}
/>

<DataTable data={limbo_ccaa} rows=all link=ruta>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=limbo_por_1000_mayores title="Linboa 1.000 adineko bakoitzeko" fmt='#,##0.0' contentType=colorscale colorScale=negative />
    <Column id=pendientes_valoracion_por_1000_mayores title="Baloratu gabe 1.000 adineko bakoitzeko" fmt='#,##0.0' />
    <Column id=lista_espera_por_1000_mayores title="Itxaron-zerrenda 1.000 adineko bakoitzeko" fmt='#,##0.0' />
    <Column id=limbo_ampliado_por_1000_mayores title="Linbo zabaldua (onartutako prestazioa iristen ez dela) 1.000 adineko bakoitzeko" fmt='#,##0.0' />
    <Column id=pendientes_6m title="6 hilabete baino gehiago zain" fmt='#,##0' />
    <Column id=con_prestacion_por_1000_mayores title="Artatuak 1.000 adineko bakoitzeko" fmt='#,##0' />
    <Column id=limbo title="Linboan dauden pertsonak" fmt='#,##0' />
</DataTable>

<LineChart
    data={limbo_serie_ccaa}
    x=fecha
    y=limbo_por_1000_mayores
    series=comunidad
    yFmt='#,##0'
    yAxisTitle="65 urteko eta gehiagoko 1.000 pertsona bakoitzeko"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Linboa 1.000 adineko bakoitzeko: Espainia eta handiena duten lau erkidegoak"
/>

## Zerbitzuak ala ordainsari bat? Zer prestazio ematen diren

Legeak dio familiari etxean zaintzeko ematen zaion ordainsaria (familia-ingurunean zaintzeko prestazio ekonomikoa) salbuespena dela, eta zerbitzuak direla ohikoa. {hilabetea(hitos[0]?.mes_ult, 1)} ordainsari hori prestazio guztien % {formatNumber(hitos[0]?.cuidados_familiares_pct, 1)} zen; {hilabetea(hitos[0]?.mes_ini, 1)}, berriz, % {formatNumber(hitos[0]?.cuidados_familiares_pct_ini, 1)}. Prestazio kopuruari dagokionez, teleasistentzia da gehien hazi dena.

<BarChart
    data={prestaciones_t}
    x=anio
    y=n
    series=tipo
    type=stacked100
    xFmt='0'
    sort=false
    colorPalette={['#f59e0b', '#1d4ed8', '#0f766e', '#7c3aed', '#64748b', '#0ea5e9', '#cbd5e1']}
    title="Mendekotasun-prestazioak motaren arabera (guztizkoaren %, urte bakoitzeko abendua eta azken hilabetea)"
/>

### Zaintzaileak

Familia-zainketarako ordainsaria kobratzen duenak zaintzaile bat izan dezake Gizarte Segurantzan alta emanda, hitzarmen berezi batekin. 2019ko apirilaz geroztik Estatuak ordaintzen du kuota (lehen, 2012tik 2019ko martxora arte, zaintzaileak berak ordaintzen zuen, eta 2018an {formatNumber(cuidadores_hitos[0]?.min_2019, 0)} hitzarmen baino ez ziren izatera iritsi). {hilabetea(cuidadores_hitos[0]?.mes_ult, 1)} {formatNumber(cuidadores_hitos[0]?.ult, 0)} hitzarmen zeuden, bat familia-zainketarako {formatNumber(100 / cuidadores_hitos[0]?.por_100, 1)} ordainsari bakoitzeko; % {formatNumber(cuidadores_hitos[0]?.mujeres_pct, 0)} emakumeak dira.

<LineChart
    data={cuidadores}
    x=fecha
    y=convenios
    yFmt='#,##0'
    yAxisTitle="indarreko hitzarmenak"
    colorPalette={['#7c3aed']}
    title="Gizarte Segurantzan hitzarmen berezia duten zaintzaile ez-profesionalak"
/>

## Egoitzak: plazak 100 adineko bakoitzeko

IMSERSOren erroldak {formatNumber(residencias_es[0]?.plazas, 0)} plaza zenbatzen ditu egoitza-zentroetan: {formatNumber(residencias_es[0]?.plazas_por_100_mayores, 1)}, 65 urteko edo gehiagoko 100 pertsona bakoitzeko. Plaza iraunkorren % {formatNumber(residencias_es[0]?.plazas_concertadas_pct, 0)} itunpekoak dira (administrazioak ordaintzen ditu zentro pribatu batean edo kudeaketa pribatuko batean), eta zentroen % {formatNumber(residencias_es[0]?.centros_privados_con_lucro_pct, 0)} pribatuak dira, irabazi-asmodunak. Probintziaka, plazak 100 adineko bakoitzeko {formatNumber(residencias_extremos[0]?.max_valor, 1)} ({residencias_extremos[0]?.max_nombre}) eta {formatNumber(residencias_extremos[0]?.min_valor, 1)} ({residencias_extremos[0]?.min_nombre}) artean daude.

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: IMSERSO, INE"
    title="Egoitza-plazak 65 urteko eta gehiagoko 100 pertsona bakoitzeko"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'plazas_por_100_mayores', title: 'Plazak 100 adineko bakoitzeko', fmt: '#,##0.0'},
        {id: 'residentes_65_por_100_mayores', title: 'Egoiliar adinekoak 100 adineko bakoitzeko', fmt: '#,##0.0'},
        {id: 'plazas_concertadas_pct', title: 'Itunpeko plazak (%)', fmt: '#,##0'},
        {id: 'plazas', title: 'Plazak', fmt: '#,##0'}
    ]}
/>

<DataTable data={residencias_ccaa} rows=all link=ruta>
    <Column id=nombre title="Erkidegoa" />
    <Column id=plazas_por_100_mayores title="Plazak 100 adineko bakoitzeko" fmt='#,##0.0' contentType=colorscale colorScale=positive />
    <Column id=residentes_65_por_100_mayores title="Egoiliar adinekoak 100 adineko bakoitzeko" fmt='#,##0.0' />
    <Column id=plazas_concertadas_pct title="Itunpeko plazak (%)" fmt='#,##0' />
    <Column id=centros_privados_con_lucro_pct title="Irabazi-asmoko zentro pribatuak (%)" fmt='#,##0' />
    <Column id=ocupacion_pct title="Okupazioa (%)" fmt='#,##0' />
    <Column id=personal_por_100_plazas title="Langileak 100 plaza bakoitzeko" fmt='#,##0' />
    <Column id=plazas title="Plazak" fmt='#,##0' />
</DataTable>

<BarChart
    data={titularidad_t}
    x=titularidad
    y=centros
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#0f766e']}
    title="Egoitza-zentroak titulartasunaren eta kudeaketaren arabera (Espainia, {urteko(residencias_es[0]?.anio)} errolda)"
/>

<p class="text-xs text-gray-500">IMSERSOren egoitza-zentroen errolda. Plazetan, zentroetan eta titulartasunean desgaitasuna duten pertsonentzako egoitzak ere sartzen dira (probintziako agregatuak ez ditu bereizten); egoiliarrak, berriz, adinaren arabera zenbatzen dira. Urte bakarreko errolda: ez dago serie alderagarririk (aurreko erroldak, 2022koak, beste metodologia bat erabiltzen zuen).</p>

## Nork ordaintzen du mendekotasuna?

Legeak erkidego bakoitza behartzen du gutxienez Estatuak adina jartzera (39/2006 Legearen 32. artikulua). {urtean(financ_hitos[0]?.anio)} Estatuko Administrazio Orokorrak erkidegoek ziurtatutako mendekotasun-gastuaren % {formatNumber(financ_hitos[0]?.age_pct, 0)} jarri zuen. Gainerakoa erkidegoek ordaindu zuten eta, kopagamenduaren bidez, erabiltzaileek. Serieko gutxienekoa % {formatNumber(financ_hitos[0]?.age_pct_min, 0)} izan zen ({financ_hitos[0]?.age_pct_min_anio}). Artatutako pertsona bakoitzeko, gastua {formatNumber(financ_hitos[0]?.gasto_por_atendida_eur_real, 0)} € izan zen {urtean(financ_hitos[0]?.anio)}, eta {formatNumber(financ_hitos[0]?.gasto_por_atendida_ini, 0)} € {urtean(financ_hitos[0]?.anio_ini)}, {urteko(financ_hitos[0]?.anio_base)} eurotan.

<BarChart
    data={financ_reparto_t}
    x=anio
    y=meur
    series=pagador
    type=stacked
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="{urteko(financ_hitos[0]?.anio_base)} milioi euro"
    colorPalette={['#1d4ed8', '#f59e0b']}
    title="Mendekotasun-gastua nork ordaintzen duen, inflazioa kenduta"
/>

<LineChart
    data={financ_es}
    x=anio
    y=gasto_por_atendida_eur_real
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="{urteko(financ_hitos[0]?.anio_base)} € urtean"
    startingAtZero={false}
    colorPalette={['#0f766e']}
    title="Mendekotasunean egindako gastu publikoa artatutako pertsona bakoitzeko, inflazioa kenduta"
/>

<DataTable data={financ_ccaa} rows=all link=ruta>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=gasto_por_mayor_eur_real title="Gastua 65 urteko edo gehiagoko pertsona bakoitzeko (€)" fmt='#,##0' contentType=colorscale colorScale=positive />
    <Column id=gasto_por_atendida_eur_real title="Gastua artatutako pertsona bakoitzeko (€)" fmt='#,##0' />
    <Column id=age_pct title="Estatuak ordaindua (%)" fmt='#,##0' />
</DataTable>

<p class="text-xs text-gray-500">IMSERSO, SAADen finantzaketa: Estatuak ordaintzen dituen maila minimoa (artatutako pertsona eta gradu bakoitzeko) eta adostutako maila (erkidego bakoitzarekin hitzarmenak), eta erkidego bakoitzak 2012az geroztik ziurtatutako mendekotasun-gastua. Nafarroa eta Euskadi beren foru-erregimenen bidez finantzatzen dira; Ceuta eta Melilla IMSERSOk kudeatzen ditu eta ez dira sartzen. Artatutako pertsona bakoitzeko gastua: ziurtatutako gastua zati abenduan prestazioa zuten pertsonak. Euro konstanteak, INEren KPIarekin.</p>

## Espainia Europan

Eurostatek epe luzeko zainketen osasun-zatia bakarrik alderatzen du herrialdeen artean (osasun-kontuen HC.3 funtzioa). Espainian BPGaren % {formatNumber(europa_hitos[0]?.gasto_es, 2)} izan zen {urtean(europa_hitos[0]?.gasto_anio)}. Gizarte-zatia, non dagoen erkidegoen mendekotasun-gastu ia guztia, ez da berdin jasotzen herrialde guztietan. Espainiak {formatNumber(europa_hitos[0]?.camas_es, 1)} ohe ditu epe luzeko zainketa-zentroetan 65 urteko edo gehiagoko 1.000 pertsona bakoitzeko ({europa_hitos[0]?.camas_anio}): {europa_hitos[0]?.camas_paises} herrialde europarretatik {europa_hitos[0]?.camas_puesto}. postua.

<BarChart
    data={europa_camas_t}
    x=pais
    y=camas_cld_por_1000_mayores
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    seriesColors={{'Espainia': '#b91c1c', 'Erreferentziako herrialdeak': '#1d4ed8', 'Europako beste herrialde batzuk': '#94a3b8'}}
    title="Oheak epe luzeko zainketa-zentroetan 65 urteko eta gehiagoko 1.000 pertsona bakoitzeko (datua duen azken urtea)"
/>

<LineChart
    data={europa_gasto_serie}
    x=anio
    y=gasto_cld_sanitario_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="BPGaren %"
    title="Epe luzeko zainketetako gastua, osasun-zatia (HC.3), BPGaren %"
/>

Espainian 65 urteko eta gehiagoko pertsonen % {formatNumber(europa_hitos[0]?.solos_es, 1)} bizi da bakarrik ({europa_hitos[0]?.solos_anio}); EBko batez bestekoa % {formatNumber(europa_hitos[0]?.solos_ue, 1)} da. 2019ko Europako Osasun Inkestaren arabera, 15 urteko eta gehiagoko biztanleen % {formatNumber(europa_hitos[0]?.cuidadores_es, 1)} gutxienez astean behin norbait zaintzen du adinagatik edo gaixotasunagatik (EBko batez bestekoa: % {formatNumber(europa_hitos[0]?.cuidadores_ue, 1)}).

<LineChart
    data={europa_solos}
    x=anio
    y=mayores_viven_solos_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="65 urteko eta gehiagoko pertsonen %"
    startingAtZero={false}
    title="Bakarrik bizi diren 65 urteko eta gehiagoko pertsonak"
/>

## Zahartzen ari den herrialdea: zenbat adineko egongo diren

Eurostaten proiekzioen arabera (oinarrizko agertokia), 80 urteko edo gehiagoko pertsonak biztanleriaren % {formatNumber(proyeccion_es[0]?.p80_ini, 1)} izatetik ({proyeccion_es[0]?.anio_ini}) % {formatNumber(proyeccion_es[0]?.p80_2050, 1)} izatera igaroko dira 2050ean, eta % {formatNumber(proyeccion_es[0]?.p80_2070, 1)} izatera 2070ean. Adin horretan behar da gehien mendekotasun-sistema. 15 eta 64 urte arteko 100 pertsona bakoitzeko, 65 urteko edo gehiagoko {formatNumber(proyeccion_es[0]?.dep_2050, 0)} egongo dira 2050ean; {proyeccion_es[0]?.anio_ini} urtean, {formatNumber(proyeccion_es[0]?.dep_ini, 0)}. Gehienekoa, {formatNumber(proyeccion_es[0]?.dep_max, 0)}, {proyeccion_es[0]?.dep_max_anio} inguruan iritsiko litzateke.

<LineChart
    data={proyeccion}
    x=anio
    y=poblacion_80_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="Biztanleriaren %"
    title="80 urteko edo gehiagoko biztanleria, guztizkoaren % (EUROPOP2023 proiekzioa)"
/>

<LineChart
    data={proyeccion}
    x=anio
    y=dependencia_mayores
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="65+ urteko pertsonak 15-64 urteko 100 bakoitzeko"
    title="Adinekoen mendekotasun-tasa (EUROPOP2023 proiekzioa)"
/>

Zahartzeari buruz gehiago: [Adinaren araberako egitura](/eu/demografia/estructura-edades); adinekoek kobratzen dutenari buruz: [Pentsioak](/eu/cuentas-publicas/pensiones); zerbitzu publikoen kudeaketa pribatuari buruz: [Publikoa eta pribatua](/eu/sociedad/publico-privado).

---

**Iturriak eta oharrak:** [IMSERSO, Autonomiarako eta Mendekotasunaren Arretarako Sistemaren hileko estatistika](https://imserso.es/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual) (hileko liburuak 2012tik, [historikoa](https://imserso.es/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual/historico-informes-publicados); hitzarmen berezia duten zaintzaile ez-profesionalak, TGSSren datuak; hildakoak prozeduraren faseka); [IMSERSO, SAADen finantzaketa](https://imserso.es/autonomia-personal-dependencia/sistema-autonomia-atencion-dependencia-saad/financiacion-saad) (maila minimoa eta adostua eta erkidegoek ziurtatutako gastua); [IMSERSO, egoitza-zentroen errolda](https://imserso.es/el-imserso/documentacion/estadisticas/censo-de-centros-residenciales-en-espana) (probintziako agregatua); Eurostat: [hlth_sha11_hc](https://ec.europa.eu/eurostat/databrowser/view/hlth_sha11_hc/default/table) (epe luzeko zainketetako gastua, HC.3), [hlth_rs_bdltc](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_bdltc/default/table) (oheak), [demo_pjanbroad](https://ec.europa.eu/eurostat/databrowser/view/demo_pjanbroad/default/table) (65 urteko eta gehiagoko biztanleria), [ilc_lvps30](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvps30/default/table) (bakarrik bizi diren adinekoak), [hlth_ehis_ic1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_ic1e/default/table) (zaintzaile informalak) eta [proj_23ndbi](https://ec.europa.eu/eurostat/databrowser/view/proj_23ndbi/default/table) (proiekzioak); [INE, udal-errolda](https://www.ine.es/jaxiT3/Tabla.htm?t=56940) 65 urteko eta gehiagoko biztanleriarako. IMSERSOren zifrak behin-behinekoak dira eta berrikusi egiten dira. **Egileen kalkulua:** «linboa» (baloratu gabeko eskaerak gehi itxaron-zerrenda), itxaronaldi inplizitua, erkidegoen ekarpena eta artatutako pertsona bakoitzeko gastua; metodoa: [docs/elaboracion-propia/dependencia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/dependencia.md). Euroak INEren KPI orokorrarekin deflaktatuta.
