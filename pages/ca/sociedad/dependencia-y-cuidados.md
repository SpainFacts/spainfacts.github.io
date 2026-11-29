---
title: Dependència i cura de la gent gran
description: "El sistema de dependència a Espanya mes a mes: persones ateses i en llista d'espera per cada 1.000 persones grans, temps d'espera oficial i real per comunitat, prestacions, cuidadores, residències, qui ho paga i comparació amb Europa."
i18n_origen: eb6d11cf4bd7
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    // Els mesos arriben de SQL en castellà ('octubre de 2026')
    const MESOS = {enero: 'gener', febrero: 'febrer', marzo: 'març', abril: 'abril', mayo: 'maig', junio: 'juny', julio: 'juliol', agosto: 'agost', septiembre: 'setembre', octubre: 'octubre', noviembre: 'novembre', diciembre: 'desembre'};
    const mesCa = (s) => s == null ? s : String(s).replace(/^[a-z]+/, (m) => MESOS[m] ?? m);
    // Etiquetas de las series: llegan del SQL en castellano
    const TR = {
        "Personas con derecho a prestación": "Persones amb dret a prestació",
        "Personas con prestación": "Persones amb prestació",
        "Con derecho y sin prestación (lista de espera oficial)": "Amb dret i sense prestació (llista d'espera oficial)",
        "Solicitudes sin valorar": "Sol·licituds sense valorar",
        "Oficial: media de las resoluciones del último año": "Oficial: mitjana de les resolucions de l'últim any",
        "Implícito: cola actual / ritmo de resolución (elaboración propia)": "Implícit: cua actual / ritme de resolució (elaboració pròpia)",
        "Paga por cuidados familiares": "Paga per cures familiars",
        "Teleasistencia": "Teleassistència",
        "Ayuda a domicilio": "Ajuda a domicili",
        "Residencia": "Residència",
        "Paga vinculada a un servicio": "Paga vinculada a un servei",
        "Centro de día": "Centre de dia",
        "Prevención y asistente personal": "Prevenció i assistent personal",
        "Pública": "Pública",
        "Pública de gestión privada": "Pública de gestió privada",
        "Privada sin ánimo de lucro": "Privada sense ànim de lucre",
        "Privada con ánimo de lucro": "Privada amb ànim de lucre",
        "Administración General del Estado": "Administració General de l'Estat",
        "Comunidades autónomas y usuarios": "Comunitats autònomes i usuaris",
        "España": "Espanya",
        "Países de referencia": "Països de referència",
        "Otros países europeos": "Altres països europeus"
    };
    const tr = (s) => TR[s] ?? s;
    const anioTxt = (s) => String(s ?? String()).replace('incompleto', "incomplet").replace('meses', "mesos");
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
SELECT g.nombre AS comunidad, '/ca' || t.ruta AS ruta, g.dias_solicitud_pia, g.espera_implicita_total_dias,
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
    m.cod, m.nombre AS comunidad, '/ca' || t.ruta AS ruta,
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
SELECT f.anio, f.meses, f.es_parcial, f.cod, f.nombre AS comunidad, '/ca' || t.ruta AS ruta,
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
SELECT r.nivel, r.cod, r.nombre, '/ca' || t.ruta AS ruta, CAST(r.anio AS INTEGER) AS anio,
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
SELECT f.nombre AS comunidad, '/ca' || t.ruta AS ruta, f.age_pct, f.gasto_por_atendida_eur_real, f.gasto_por_mayor_eur_real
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

# 🧓 Dependència i cura de la gent gran

Quantes persones atén el sistema de dependència, quantes n'esperen i quant de temps, què reben, qui les cuida i qui ho paga. La llei de dependència (Llei 39/2006) reconeix el dret a una prestació a qui no es pot valer per si mateix. La gestionen les comunitats autònomes i la financen elles i l'Estat. Les xifres van **per cada 1.000 persones de 65 anys o més**, perquè el pes de la gent gran canvia molt d'una comunitat a una altra, i els euros, **descomptada la inflació**.

<Grid cols=4>
    <KpiCard
        title="Persones amb prestació"
        value={hitos[0]?.con_prestacion_por_1000_mayores}
        formattedValue="{formatNumber(hitos[0]?.con_prestacion_por_1000_mayores, 0)} per 1.000 persones grans"
        period="{mesCa(hitos[0]?.mes_ult)} · {formatNumber(hitos[0]?.con_prestacion, 0)} persones de totes les edats"
        direction="positive-up"
        source="IMSERSO"
        sparklineData={espana.map(d => ({...d, y: d.con_prestacion_por_1000_mayores}))}
    />
    <KpiCard
        title="Llista d'espera"
        value={hitos[0]?.lista_espera_por_1000_mayores}
        formattedValue="{formatNumber(hitos[0]?.lista_espera_por_1000_mayores, 1)} per 1.000 persones grans"
        period="{mesCa(hitos[0]?.mes_ult)} · {formatNumber(hitos[0]?.lista_espera, 0)} persones amb dret i sense prestació"
        direction="positive-down"
        source="IMSERSO"
        sparklineData={espana.map(d => ({...d, y: d.lista_espera_por_1000_mayores}))}
    />
    <KpiCard
        title="Temps mitjà oficial"
        value={gestion_es[0]?.dias_solicitud_pia}
        formattedValue="{formatNumber(gestion_es[0]?.dias_solicitud_pia, 0)} dies"
        period="de la sol·licitud a la prestació · implícit amb la cua actual: {formatNumber(gestion_es[0]?.espera_implicita_total_dias, 0)} dies (elaboració pròpia)"
        direction="positive-down"
        source="IMSERSO"
        sparklineData={gestion_serie.map(d => ({...d, y: d.dias_solicitud_pia}))}
    />
    <KpiCard
        title="Places en residències"
        value={residencias_es[0]?.plazas_por_100_mayores}
        formattedValue="{formatNumber(residencias_es[0]?.plazas_por_100_mayores, 1)} per 100 persones grans"
        period="Cens {residencias_es[0]?.anio} · {formatNumber(residencias_es[0]?.plazas, 0)} places"
        source="IMSERSO"
    />
</Grid>

## A quantes persones atén el sistema?

A {mesCa(hitos[0]?.mes_ult)} rebien alguna prestació {formatNumber(hitos[0]?.con_prestacion, 0)} persones, {formatNumber(hitos[0]?.con_prestacion_por_1000_mayores, 0)} per cada 1.000 persones de 65 anys o més. A {mesCa(hitos[0]?.mes_ini)} n'eren {formatNumber(hitos[0]?.con_prestacion_ini, 0)} ({formatNumber(hitos[0]?.con_prestacion_1000_ini, 0)} per 1.000 persones grans): un {formatNumber(hitos[0]?.con_prestacion_var, 0)} % més de persones ateses, mentre que la població de 65 anys o més va créixer un {formatNumber(hitos[0]?.poblacion_65_var, 0)} %. La xifra inclou les persones ateses menors de 65 anys: la taxa compara la mida del sistema amb la població gran, no és la part de la gent gran que rep ajuda.

<LineChart
    data={atendidos_t}
    x=fecha
    y=valor
    series=serie
    yFmt='#,##0'
    yAxisTitle="per 1.000 persones de 65 anys o més"
    colorPalette={['#94a3b8', '#0f766e']}
    title="Persones amb dret i persones amb prestació per cada 1.000 persones grans"
/>

Entre 2012 i 2015 el sistema es va frenar: el Reial decret llei 20/2012 va retallar l'aportació de l'Estat i les quanties, i va endarrerir l'entrada de les persones amb grau I, que no van tenir dret a prestació fins al juliol de 2015. Per això la línia de persones amb dret fa un salt aquell any.

## Quantes persones esperen?

La «llista d'espera» oficial compta les persones que tenen el dret reconegut i encara no reben cap prestació. A {mesCa(hitos[0]?.mes_ult)} n'eren {formatNumber(hitos[0]?.lista_espera, 0)}, el {formatNumber(hitos[0]?.lista_espera_pct, 1)} % de les persones amb dret. El màxim de la sèrie va ser de {formatNumber(hitos[0]?.lista_espera_max, 0)} persones a {mesCa(hitos[0]?.lista_espera_max_mes)}. Abans d'aquesta llista hi ha una altra cua: les sol·licituds que encara no s'han valorat, {formatNumber(hitos[0]?.pendientes_valoracion, 0)} a {mesCa(hitos[0]?.mes_ult)}.

<LineChart
    data={espera_t}
    x=fecha
    y=valor
    series=serie
    yFmt='#,##0.0'
    yAxisTitle="per 1.000 persones de 65 anys o més"
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Persones que esperen, per cada 1.000 persones grans"
/>

### Moren esperant

L'IMSERSO publica des de 2024 quantes persones moren amb la sol·licitud sense valorar o amb el dret reconegut i sense prestació. El {fallecidos_ultimo_completo[0]?.anio} van ser {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_en_espera, 0)}: {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_sin_valorar, 0)} sense valorar i {formatNumber(fallecidos_ultimo_completo[0]?.fallecidos_pendientes_prestacion, 0)} pendents de prestació, el {formatNumber(fallecidos_ultimo_completo[0]?.en_espera_pct, 1)} % de totes les persones sol·licitants que van morir aquell any. Moltes haurien mort igualment: la dependència arriba sobretot al final de la vida. La xifra no mesura morts causades per l'espera, sinó ajudes que no van arribar a temps.

<BarChart
    data={fallecidos_es_t}
    x=anio_txt
    y=fallecidos_en_espera
    yFmt='#,##0'
    sort=false
    colorPalette={['#b91c1c']}
    title="Persones mortes sense valorar o amb dret i sense prestació"
/>

<BarChart
    data={fallecidos_ccaa}
    x=comunidad
    y=en_espera_por_100k_mayores
    swapXY=true
    yFmt='#,##0'
    colorPalette={['#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Mortes en espera el {fallecidos_ultimo_completo[0]?.anio} per cada 100.000 persones grans"
/>

## Quant es triga? El temps oficial i l'implícit

L'IMSERSO dona un temps mitjà de {formatNumber(gestion_es[0]?.dias_solicitud_pia, 0)} dies des de la sol·licitud fins a la resolució de la prestació. Aquesta mitjana només compta qui ja té resolució: qui continua esperant no hi entra. SpainFacts calcula també un **temps implícit**: quants dies trigaria a buidar-se la cua actual (sol·licituds sense valorar i llista d'espera) al ritme al qual s'ha resolt l'últim any. Amb aquest càlcul surten {formatNumber(gestion_es[0]?.espera_implicita_total_dias, 0)} dies a Espanya. En {tiempos_extremos[0]?.n_mayor} de les {tiempos_ccaa.length} comunitats l'implícit supera l'oficial.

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
    title="Dies d'espera de la sol·licitud a la prestació per comunitat"
/>

<p class="text-xs text-gray-500">Oficial: IMSERSO, mitjana de les primeres resolucions de prestació dels 12 mesos anteriors. Implícit: elaboració pròpia, 365 × (sol·licituds sense valorar / resolucions de grau de l'últim any + llista d'espera / resolucions de prestació de l'últim any), amb les mateixes dades de l'IMSERSO. Andalusia, Aragó, Astúries, Canàries, Castella i Lleó, Madrid i el País Basc resolen gairebé sempre el grau i la prestació alhora. Mètode i límits a <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/dependencia.md">docs/elaboracion-propia/dependencia.md</a>.</p>

L'oficial més llarg és el de {tiempos_extremos[0]?.of_max_nombre} ({formatNumber(tiempos_extremos[0]?.of_max, 0)} dies) i el més curt el de {tiempos_extremos[0]?.of_min_nombre} ({formatNumber(tiempos_extremos[0]?.of_min, 0)}). Pel càlcul implícit, l'espera més llarga és la de {tiempos_extremos[0]?.imp_max_nombre}, amb {formatNumber(tiempos_extremos[0]?.imp_max, 0)} dies. La llei fixa un termini màxim de sis mesos (180 dies) per a tot el procediment; a Espanya hi havia {formatNumber(gestion_es[0]?.pendientes_6m, 0)} persones que l'havien superat sense que la demora fos per causa seva.

## El «llimb» de la dependència, comunitat a comunitat

El «llimb» suma les dues cues: sol·licituds sense valorar i persones amb dret i sense prestació. És una **elaboració pròpia** amb les dades de l'IMSERSO. Per cada 1.000 persones de 65 anys o més, va de {formatNumber(limbo_extremos[0]?.max_valor, 1)} a {limbo_extremos[0]?.max_nombre} a {formatNumber(limbo_extremos[0]?.min_valor, 1)} a {limbo_extremos[0]?.min_nombre}.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: IMSERSO, INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'limbo_por_1000_mayores', title: 'Llimb per 1.000 persones grans', fmt: '#,##0.0'},
        {id: 'pendientes_valoracion_por_1000_mayores', title: 'Sense valorar per 1.000 persones grans', fmt: '#,##0.0'},
        {id: 'lista_espera_por_1000_mayores', title: "Llista d'espera per 1.000 persones grans", fmt: '#,##0.0'},
        {id: 'limbo', title: 'Persones al llimb', fmt: '#,##0'}
    ]}
/>

<DataTable data={limbo_ccaa} rows=all link=ruta>
    <Column id=comunidad title="Comunitat" />
    <Column id=limbo_por_1000_mayores title="Llimb per 1.000 persones grans" fmt='#,##0.0' contentType=colorscale colorScale=negative />
    <Column id=pendientes_valoracion_por_1000_mayores title="Sense valorar per 1.000 persones grans" fmt='#,##0.0' />
    <Column id=lista_espera_por_1000_mayores title="Llista d'espera per 1.000 persones grans" fmt='#,##0.0' />
    <Column id=limbo_ampliado_por_1000_mayores title="Llimb ampliat (amb la prestació aprovada que no arriba) per 1.000 persones grans" fmt='#,##0.0' />
    <Column id=pendientes_6m title="Més de 6 mesos esperant" fmt='#,##0' />
    <Column id=con_prestacion_por_1000_mayores title="Ateses per 1.000 persones grans" fmt='#,##0' />
    <Column id=limbo title="Persones al llimb" fmt='#,##0' />
</DataTable>

<LineChart
    data={limbo_serie_ccaa}
    x=fecha
    y=limbo_por_1000_mayores
    series=comunidad
    yFmt='#,##0'
    yAxisTitle="per 1.000 persones de 65 anys o més"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Llimb per 1.000 persones grans: Espanya i les quatre comunitats amb més"
/>

## Serveis o una paga? Quines prestacions es donen

La llei diu que la paga a la família perquè cuidi a casa (prestació econòmica per a cures en l'entorn familiar) és excepcional i que el normal són els serveis. A {mesCa(hitos[0]?.mes_ult)} aquesta paga era el {formatNumber(hitos[0]?.cuidados_familiares_pct, 1)} % de totes les prestacions, davant del {formatNumber(hitos[0]?.cuidados_familiares_pct_ini, 1)} % de {mesCa(hitos[0]?.mes_ini)}. En nombre de prestacions, el que més ha crescut és la teleassistència.

<BarChart
    data={prestaciones_t}
    x=anio
    y=n
    series=tipo
    type=stacked100
    xFmt='0'
    sort=false
    colorPalette={['#f59e0b', '#1d4ed8', '#0f766e', '#7c3aed', '#64748b', '#0ea5e9', '#cbd5e1']}
    title="Prestacions de dependència per tipus (% del total, desembre de cada any i últim mes)"
/>

### Les cuidadores

Qui cobra la paga per cures familiars pot tenir una persona cuidadora donada d'alta a la Seguretat Social amb un conveni especial. Des d'abril de 2019 la quota la paga l'Estat (abans, entre 2012 i març de 2019, la pagava la mateixa cuidadora, i el 2018 hi va arribar a haver només {formatNumber(cuidadores_hitos[0]?.min_2019, 0)} convenis). A {mesCa(cuidadores_hitos[0]?.mes_ult)} hi havia {formatNumber(cuidadores_hitos[0]?.ult, 0)} convenis, un per cada {formatNumber(100 / cuidadores_hitos[0]?.por_100, 1)} pagues per cures familiars; el {formatNumber(cuidadores_hitos[0]?.mujeres_pct, 0)} % són dones.

<LineChart
    data={cuidadores}
    x=fecha
    y=convenios
    yFmt='#,##0'
    yAxisTitle="convenis en alta"
    colorPalette={['#7c3aed']}
    title="Cuidadores no professionals amb conveni especial a la Seguretat Social"
/>

## Residències: places per cada 100 persones grans

El cens de l'IMSERSO compta {formatNumber(residencias_es[0]?.plazas, 0)} places en centres residencials, {formatNumber(residencias_es[0]?.plazas_por_100_mayores, 1)} per cada 100 persones de 65 anys o més. El {formatNumber(residencias_es[0]?.plazas_concertadas_pct, 0)} % de les places permanents són concertades (les paga l'administració en un centre privat o de gestió privada) i el {formatNumber(residencias_es[0]?.centros_privados_con_lucro_pct, 0)} % dels centres són privats amb ànim de lucre. Per província, les places van de {formatNumber(residencias_extremos[0]?.max_valor, 1)} per 100 persones grans a {residencias_extremos[0]?.max_nombre} a {formatNumber(residencias_extremos[0]?.min_valor, 1)} a {residencias_extremos[0]?.min_nombre}.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: IMSERSO, INE"
    title="Places residencials per cada 100 persones de 65 anys o més"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'plazas_por_100_mayores', title: 'Places per 100 persones grans', fmt: '#,##0.0'},
        {id: 'residentes_65_por_100_mayores', title: 'Residents grans per 100 persones grans', fmt: '#,##0.0'},
        {id: 'plazas_concertadas_pct', title: 'Places concertades (%)', fmt: '#,##0'},
        {id: 'plazas', title: 'Places', fmt: '#,##0'}
    ]}
/>

<DataTable data={residencias_ccaa} rows=all link=ruta>
    <Column id=nombre title="Comunitat" />
    <Column id=plazas_por_100_mayores title="Places per 100 persones grans" fmt='#,##0.0' contentType=colorscale colorScale=positive />
    <Column id=residentes_65_por_100_mayores title="Residents grans per 100 persones grans" fmt='#,##0.0' />
    <Column id=plazas_concertadas_pct title="Places concertades (%)" fmt='#,##0' />
    <Column id=centros_privados_con_lucro_pct title="Centres privats amb lucre (%)" fmt='#,##0' />
    <Column id=ocupacion_pct title="Ocupació (%)" fmt='#,##0' />
    <Column id=personal_por_100_plazas title="Treballadors per 100 places" fmt='#,##0' />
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
    title="Centres residencials per titularitat i gestió (Espanya, cens {residencias_es[0]?.anio})"
/>

<p class="text-xs text-gray-500">Cens de centres residencials de l'IMSERSO. Les places, els centres i la titularitat inclouen les residències per a persones amb discapacitat (l'agregat provincial no les separa); els residents sí que es compten per edat. Cens d'un sol any: no hi ha sèrie comparable (el cens anterior, de 2022, feia servir una altra metodologia).</p>

## Qui paga la dependència?

La llei obliga cada comunitat a aportar com a mínim el mateix que l'Estat (article 32 de la Llei 39/2006). El {financ_hitos[0]?.anio} l'Administració General de l'Estat va posar el {formatNumber(financ_hitos[0]?.age_pct, 0)} % de la despesa en dependència que van certificar les comunitats. La resta la van pagar les comunitats i, amb el copagament, les persones usuàries. El mínim de la sèrie va ser el {formatNumber(financ_hitos[0]?.age_pct_min, 0)} % del {financ_hitos[0]?.age_pct_min_anio}. Per persona atesa, la despesa va ser de {formatNumber(financ_hitos[0]?.gasto_por_atendida_eur_real, 0)} € el {financ_hitos[0]?.anio}, davant de {formatNumber(financ_hitos[0]?.gasto_por_atendida_ini, 0)} € el {financ_hitos[0]?.anio_ini}, en euros de {financ_hitos[0]?.anio_base}.

<BarChart
    data={financ_reparto_t}
    x=anio
    y=meur
    series=pagador
    type=stacked
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="milions d'euros de {financ_hitos[0]?.anio_base}"
    colorPalette={['#1d4ed8', '#f59e0b']}
    title="Despesa en dependència segons qui la paga, descomptada la inflació"
/>

<LineChart
    data={financ_es}
    x=anio
    y=gasto_por_atendida_eur_real
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ de {financ_hitos[0]?.anio_base} l'any"
    startingAtZero={false}
    colorPalette={['#0f766e']}
    title="Despesa pública en dependència per persona atesa, descomptada la inflació"
/>

<DataTable data={financ_ccaa} rows=all link=ruta>
    <Column id=comunidad title="Comunitat" />
    <Column id=gasto_por_mayor_eur_real title="Despesa per persona de 65 anys o més (€)" fmt='#,##0' contentType=colorscale colorScale=positive />
    <Column id=gasto_por_atendida_eur_real title="Despesa per persona atesa (€)" fmt='#,##0' />
    <Column id=age_pct title="Pagat per l'Estat (%)" fmt='#,##0' />
</DataTable>

<p class="text-xs text-gray-500">IMSERSO, finançament del SAAD: nivell mínim (per persona atesa i grau) i nivell acordat (convenis amb cada comunitat) que abona l'Estat, i despesa en dependència certificada per cada comunitat des de 2012. Navarra i el País Basc es financen pels seus règims forals; Ceuta i Melilla les gestiona l'IMSERSO i no hi entren. Despesa per persona atesa: despesa certificada entre les persones amb prestació al desembre. Euros constants amb l'IPC de l'INE.</p>

## Espanya a Europa

Eurostat només compara entre països la part sanitària de les cures de llarga durada (funció HC.3 dels comptes de salut). A Espanya va ser el {formatNumber(europa_hitos[0]?.gasto_es, 2)} % del PIB el {europa_hitos[0]?.gasto_anio}. La part social, on hi ha gairebé tota la despesa en dependència de les comunitats, no es recull igual a tots els països. Espanya té {formatNumber(europa_hitos[0]?.camas_es, 1)} llits en centres de cures de llarga durada per cada 1.000 persones de 65 anys o més ({europa_hitos[0]?.camas_anio}), el lloc {europa_hitos[0]?.camas_puesto} de {europa_hitos[0]?.camas_paises} països europeus amb dades.

<BarChart
    data={europa_camas_t}
    x=pais
    y=camas_cld_por_1000_mayores
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    seriesColors={{'Espanya': '#b91c1c', 'Països de referència': '#1d4ed8', 'Altres països europeus': '#94a3b8'}}
    title="Llits en centres de cures de llarga durada per cada 1.000 persones de 65 anys o més (últim any amb dades)"
/>

<LineChart
    data={europa_gasto_serie}
    x=anio
    y=gasto_cld_sanitario_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    title="Despesa en cures de llarga durada, part sanitària (HC.3), % del PIB"
/>

A Espanya viu sol el {formatNumber(europa_hitos[0]?.solos_es, 1)} % de les persones de 65 anys o més ({europa_hitos[0]?.solos_anio}), davant del {formatNumber(europa_hitos[0]?.solos_ue, 1)} % de la mitjana de la UE. Segons l'Enquesta Europea de Salut de 2019, el {formatNumber(europa_hitos[0]?.cuidadores_es, 1)} % de la població de 15 anys o més cuida almenys un cop per setmana algú per edat o malaltia (mitjana UE: {formatNumber(europa_hitos[0]?.cuidadores_ue, 1)} %).

<LineChart
    data={europa_solos}
    x=anio
    y=mayores_viven_solos_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de les persones de 65 anys o més"
    startingAtZero={false}
    title="Persones de 65 anys o més que viuen soles"
/>

## Un país que envelleix: quanta gent gran hi haurà

Segons les projeccions d'Eurostat (escenari base), les persones de 80 anys o més passaran del {formatNumber(proyeccion_es[0]?.p80_ini, 1)} % de la població el {proyeccion_es[0]?.anio_ini} al {formatNumber(proyeccion_es[0]?.p80_2050, 1)} % el 2050 i al {formatNumber(proyeccion_es[0]?.p80_2070, 1)} % el 2070. És l'edat en què més es necessita el sistema de dependència. Per cada 100 persones de 15 a 64 anys n'hi haurà {formatNumber(proyeccion_es[0]?.dep_2050, 0)} de 65 o més el 2050, davant de {formatNumber(proyeccion_es[0]?.dep_ini, 0)} el {proyeccion_es[0]?.anio_ini}; el màxim, {formatNumber(proyeccion_es[0]?.dep_max, 0)}, arribaria cap al {proyeccion_es[0]?.dep_max_anio}.

<LineChart
    data={proyeccion}
    x=anio
    y=poblacion_80_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% de la població"
    title="Població de 80 anys o més, % del total (projecció EUROPOP2023)"
/>

<LineChart
    data={proyeccion}
    x=anio
    y=dependencia_mayores
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="persones de 65+ per 100 de 15 a 64"
    title="Taxa de dependència de la gent gran (projecció EUROPOP2023)"
/>

Més sobre l'envelliment a [Estructura per edats](/ca/demografia/estructura-edades), sobre el que cobra la gent gran a [Pensions](/ca/cuentas-publicas/pensiones) i sobre la gestió privada de serveis públics a [Públic i privat](/ca/sociedad/publico-privado).

---

**Fonts i notes:** [IMSERSO, estadística mensual del Sistema per a l'Autonomia i Atenció a la Dependència](https://imserso.es/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual) (llibres mensuals des de 2012, [històric](https://imserso.es/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual/historico-informes-publicados); cuidadors no professionals amb conveni especial, dades de la TGSS; persones mortes per fase del procediment); [IMSERSO, finançament del SAAD](https://imserso.es/autonomia-personal-dependencia/sistema-autonomia-atencion-dependencia-saad/financiacion-saad) (nivells mínim i acordat i despesa certificada per les comunitats); [IMSERSO, Cens de centres residencials](https://imserso.es/el-imserso/documentacion/estadisticas/censo-de-centros-residenciales-en-espana) (agregat per província); Eurostat: [hlth_sha11_hc](https://ec.europa.eu/eurostat/databrowser/view/hlth_sha11_hc/default/table) (despesa en cures de llarga durada, HC.3), [hlth_rs_bdltc](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_bdltc/default/table) (llits), [demo_pjanbroad](https://ec.europa.eu/eurostat/databrowser/view/demo_pjanbroad/default/table) (població de 65 anys o més), [ilc_lvps30](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvps30/default/table) (gent gran que viu sola), [hlth_ehis_ic1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_ic1e/default/table) (cuidadors informals) i [proj_23ndbi](https://ec.europa.eu/eurostat/databrowser/view/proj_23ndbi/default/table) (projeccions); [INE, padró municipal](https://www.ine.es/jaxiT3/Tabla.htm?t=56940) per a la població de 65 anys o més. Les xifres de l'IMSERSO són provisionals i es revisen. **Elaboració pròpia:** el «llimb» (sol·licituds sense valorar més llista d'espera), el temps d'espera implícit, l'aportació de les comunitats i la despesa per persona atesa; mètode a [docs/elaboracion-propia/dependencia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/dependencia.md). Euros deflactats amb l'IPC general de l'INE.
