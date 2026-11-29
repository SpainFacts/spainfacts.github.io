---
title: Zor publikoa
description: "Espainiako zor publikoa: biztanle bakoitzak zenbat zor duen inflazioa kenduta, administrazio bakoitzaren zorra, interesek zenbat balio duten, nork duen zorra, arrisku-prima eta EBrekiko konparazioa."
i18n_origen: 2d95fe13345e
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    // Urteen atzizkiak (euskara): 2021ean, 2022an, 2011n · 2021eko, 2022ko · 2010etik, 2020tik
    const urteK = (y) => { const n = Number(y) % 100, k = n < 20 ? n : n % 20; return [1, 5, 10, 15].includes(k); };
    const urteN = (y) => { const n = Number(y) % 100, k = n < 20 ? n : n % 20; return k === 11 || (n === 0 && Number(y) % 1000 === 0); };
    const urtean = (y) => (y == null ? String() : `${y}${urteN(y) ? 'n' : urteK(y) ? 'ean' : 'an'}`);
    const urteko = (y) => (y == null ? String() : `${y}${urteK(y) ? 'eko' : 'ko'}`);
    const urtetik = (y) => (y == null ? String() : `${y}${urteK(y) ? 'etik' : 'tik'}`);
    const urtera = (y) => (y == null ? String() : `${y}${urteK(y) ? 'era' : 'ra'}`);
    // Hilabeteak (datuetan gaztelaniaz datoz): 'enero de 2024' -> '2024ko urtarrila' / 'urtarrilean' / 'urtarriletik'
    const HIL_EU = {
        enero: ['urtarrila', 'urtarrilean', 'urtarriletik'], febrero: ['otsaila', 'otsailean', 'otsailetik'],
        marzo: ['martxoa', 'martxoan', 'martxotik'], abril: ['apirila', 'apirilean', 'apiriletik'],
        mayo: ['maiatza', 'maiatzean', 'maiatzetik'], junio: ['ekaina', 'ekainean', 'ekainetik'],
        julio: ['uztaila', 'uztailean', 'uztailetik'], agosto: ['abuztua', 'abuztuan', 'abuztutik'],
        septiembre: ['iraila', 'irailean', 'irailetik'], octubre: ['urria', 'urrian', 'urritik'],
        noviembre: ['azaroa', 'azaroan', 'azarotik'], diciembre: ['abendua', 'abenduan', 'abendutik']
    };
    const hilabetea = (s, kasua = 0) => {
        const m = String(s ?? String()).match(/^([a-z]+) de (\d{4})$/);
        return m && HIL_EU[m[1]] ? `${urteko(m[2])} ${HIL_EU[m[1]][kasua]}` : (s ?? String());
    };
    // Hiruhilekoa SQLtik: 'T2 de 2026' -> '2026ko 2. hiruhilekoan'
    const hiruhilekoan = (t) => {
        const m = String(t ?? String()).match(/^T(\d) de (\d{4})$/);
        return m ? `${urteko(m[2])} ${m[1]}. hiruhilekoan` : (t ?? String());
    };
</script>

```sql mensual
SELECT
    fecha,
    CAST(anio AS INTEGER) AS anio,
    CAST(mes AS INTEGER) AS mes,
    sector,
    orden,
    deuda_meur,
    deuda_eur_hab,
    deuda_eur_hab_real,
    CAST(anio_base AS INTEGER) AS anio_base,
    CASE CAST(mes AS INTEGER) WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(anio AS INTEGER) AS mes_texto
FROM mother.deuda_mensual
ORDER BY fecha, orden
```

```sql total_mensual
SELECT * FROM ${mensual} WHERE sector = 'Total AAPP' AND deuda_eur_hab_real IS NOT NULL ORDER BY fecha
```

```sql habitante_serie
SELECT fecha, 'Descontada la inflación' AS serie, deuda_eur_hab_real AS euros FROM ${total_mensual}
UNION ALL
SELECT fecha, 'Sin descontar (euros de cada mes)', deuda_eur_hab FROM ${total_mensual}
ORDER BY fecha, serie
```

```sql habitante
SELECT
    (SELECT mes_texto FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS mes_texto,
    (SELECT anio_base FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS anio_base,
    (SELECT deuda_eur_hab_real FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS hab_real,
    (SELECT deuda_eur_hab FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS hab_nominal,
    (SELECT deuda_meur FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS deuda_meur,
    (SELECT deuda_eur_hab_real FROM ${total_mensual} ORDER BY fecha LIMIT 1) AS hab_real_ini,
    (SELECT mes_texto FROM ${total_mensual} ORDER BY fecha LIMIT 1) AS mes_ini,
    (SELECT deuda_eur_hab_real FROM ${total_mensual} WHERE fecha = DATE '2007-12-01') AS hab_real_2007,
    (SELECT 100 * (a.deuda_eur_hab_real / b.deuda_eur_hab_real - 1)
        FROM ${total_mensual} a, ${total_mensual} b
        WHERE a.fecha = (SELECT max(fecha) FROM ${total_mensual})
          AND b.fecha = (SELECT max(fecha) FROM ${total_mensual}) - INTERVAL 1 YEAR) AS var_real_anual
```

```sql sectores
SELECT
    CAST(anio AS INTEGER) AS anio,
    sector,
    orden,
    deuda_meur,
    deuda_pib_pct,
    deuda_eur_hab_real,
    saldo_pib_pct
FROM mother.deuda_sectores
ORDER BY anio, orden
```

```sql total_anual
SELECT * FROM ${sectores} WHERE sector = 'Total AAPP' ORDER BY anio
```

```sql pib_hitos
SELECT
    (SELECT anio FROM ${total_anual} ORDER BY anio DESC LIMIT 1) AS anio,
    (SELECT deuda_pib_pct FROM ${total_anual} ORDER BY anio DESC LIMIT 1) AS ultimo,
    (SELECT deuda_pib_pct FROM ${total_anual} ORDER BY anio DESC LIMIT 1 OFFSET 1) AS anterior,
    (SELECT anio FROM ${total_anual} ORDER BY deuda_pib_pct LIMIT 1) AS anio_min,
    (SELECT deuda_pib_pct FROM ${total_anual} ORDER BY deuda_pib_pct LIMIT 1) AS minimo,
    (SELECT anio FROM ${total_anual} ORDER BY deuda_pib_pct DESC LIMIT 1) AS anio_max,
    (SELECT deuda_pib_pct FROM ${total_anual} ORDER BY deuda_pib_pct DESC LIMIT 1) AS maximo
```

```sql subsectores
SELECT anio, sector, deuda_pib_pct FROM ${sectores} WHERE sector <> 'Total AAPP' ORDER BY anio, orden
```

```sql ultimo_mes_sectores
SELECT
    sector,
    deuda_meur / 1000 AS deuda_mm,
    deuda_eur_hab_real,
    100 * deuda_meur / (SELECT deuda_meur FROM ${mensual} m2 WHERE m2.fecha = m.fecha AND m2.sector = 'Total AAPP') AS sobre_total_pct
FROM ${mensual} m
WHERE fecha = (SELECT max(fecha) FROM ${mensual})
ORDER BY orden
```

```sql ccaa_hitos
SELECT
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Comunidades autónomas' AND anio = 2007) AS ccaa_2007,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Comunidades autónomas' ORDER BY anio DESC LIMIT 1) AS ccaa_ult,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Seguridad Social' AND anio = 2007) AS ss_2007,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Seguridad Social' ORDER BY anio DESC LIMIT 1) AS ss_ult,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Corporaciones locales' AND anio = 2012) AS cl_2012,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Corporaciones locales' ORDER BY anio DESC LIMIT 1) AS cl_ult
```

```sql dinamica
SELECT
    CAST(anio AS INTEGER) AS anio,
    deuda_pib_pct,
    variacion_pp,
    efecto_saldo_primario_pp,
    efecto_intereses_pp,
    efecto_crecimiento_pp,
    ajuste_stock_flujo_pp,
    crecimiento_nominal_pct,
    tipo_implicito_pct
FROM mother.deuda_dinamica
WHERE cod_pais = 'ES'
ORDER BY anio
```

```sql dinamica_desc
SELECT * FROM ${dinamica} ORDER BY anio DESC
```

```sql dinamica_largo
SELECT anio, 'Déficit primario (o superávit, si resta)' AS componente, efecto_saldo_primario_pp AS puntos FROM ${dinamica}
UNION ALL
SELECT anio, 'Intereses', efecto_intereses_pp FROM ${dinamica}
UNION ALL
SELECT anio, 'Crecimiento del PIB nominal', efecto_crecimiento_pp FROM ${dinamica}
UNION ALL
SELECT anio, 'Otros ajustes (stock-flujo)', ajuste_stock_flujo_pp FROM ${dinamica}
ORDER BY anio, componente
```

```sql tramos
SELECT
    CASE WHEN anio <= 2007 THEN 1 WHEN anio <= 2014 THEN 2 WHEN anio <= 2019 THEN 3 WHEN anio = 2020 THEN 4 ELSE 5 END AS orden,
    min(anio) AS desde,
    max(anio) AS hasta,
    sum(variacion_pp) AS variacion,
    sum(efecto_saldo_primario_pp) AS primario,
    sum(efecto_intereses_pp) AS intereses,
    sum(efecto_crecimiento_pp) AS crecimiento,
    sum(ajuste_stock_flujo_pp) AS ajustes
FROM ${dinamica}
GROUP BY 1
ORDER BY 1
```

```sql intereses_paises
SELECT
    CAST(anio AS INTEGER) AS anio,
    cod_pais,
    pais,
    intereses_pib_pct,
    intereses_eur_hab_real,
    deuda_pib_pct,
    deuda_eur_hab_real,
    dias_gasto_intereses
FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, cod_pais
```

```sql intereses_es
SELECT
    CAST(anio AS INTEGER) AS anio,
    intereses_meur,
    intereses_pib_pct,
    intereses_eur_hab_real,
    intereses_gasto_pct,
    dias_gasto_intereses,
    saldo_pib_pct,
    saldo_primario_pib_pct,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.deuda_paises
WHERE cod_pais = 'ES' AND intereses_pib_pct IS NOT NULL
ORDER BY anio
```

```sql intereses_ult
SELECT
    e.*,
    u.intereses_pib_pct AS ue_pib,
    u.dias_gasto_intereses AS ue_dias,
    (SELECT intereses_eur_hab_real FROM ${intereses_es} ORDER BY intereses_eur_hab_real DESC LIMIT 1) AS max_hab,
    (SELECT anio FROM ${intereses_es} ORDER BY intereses_eur_hab_real DESC LIMIT 1) AS anio_max_hab,
    (SELECT intereses_eur_hab_real FROM ${intereses_es} ORDER BY intereses_eur_hab_real LIMIT 1) AS min_hab,
    (SELECT anio FROM ${intereses_es} ORDER BY intereses_eur_hab_real LIMIT 1) AS anio_min_hab,
    (SELECT min(anio) FROM ${intereses_es} WHERE intereses_eur_hab_real IS NOT NULL) AS anio_ini_hab
FROM ${intereses_es} e
LEFT JOIN mother.deuda_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio
ORDER BY e.anio DESC
LIMIT 1
```

```sql partidas
SELECT CAST(anio AS INTEGER) AS anio, pais, 'Intereses de la deuda' AS partida, 1 AS orden, intereses_pib_pct AS pib_pct
FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND educacion_pib_pct IS NOT NULL)
UNION ALL
SELECT CAST(anio AS INTEGER), pais, 'Educación', 2, educacion_pib_pct FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND educacion_pib_pct IS NOT NULL)
UNION ALL
SELECT CAST(anio AS INTEGER), pais, 'Sanidad', 3, sanidad_pib_pct FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND educacion_pib_pct IS NOT NULL)
UNION ALL
SELECT CAST(anio AS INTEGER), pais, 'Defensa', 4, defensa_pib_pct FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND educacion_pib_pct IS NOT NULL)
ORDER BY orden, pais
```

```sql frente_educacion
SELECT
    CAST(anio AS INTEGER) AS anio,
    pais,
    intereses_frente_educacion_pct
FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND intereses_frente_educacion_pct IS NOT NULL
ORDER BY anio, pais
```

```sql frente_educacion_es
SELECT anio, intereses_frente_educacion_pct
FROM ${frente_educacion}
WHERE pais = 'España'
ORDER BY anio DESC
LIMIT 1
```

```sql dias_paises
SELECT
    pais,
    dias_gasto_intereses,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_media_ue THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo
FROM mother.deuda_paises
WHERE anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND dias_gasto_intereses IS NOT NULL)
  AND dias_gasto_intereses IS NOT NULL
  AND (es_ue OR es_media_ue)
ORDER BY dias_gasto_intereses DESC
```

```sql tesoro_mensual
SELECT fecha, 'Tipo medio de toda la deuda viva' AS serie, tipo_medio_viva_pct AS tipo FROM mother.deuda_tesoro_mensual WHERE tipo_medio_viva_pct IS NOT NULL
UNION ALL
SELECT fecha, 'Tipo de lo emitido cada mes', tipo_nuevas_emisiones_pct FROM mother.deuda_tesoro_mensual WHERE tipo_nuevas_emisiones_pct IS NOT NULL
ORDER BY fecha, serie
```

```sql tesoro_anual
SELECT
    CAST(anio AS INTEGER) AS anio,
    tipo_medio_viva_pct,
    tipo_nuevas_emisiones_pct,
    vida_media_anios,
    ultimo_mes,
    es_parcial
FROM mother.deuda_tesoro_anual
ORDER BY anio
```

```sql tesoro_ult
SELECT
    t.*,
    CASE ultimo_mes WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(CAST(anio AS INTEGER) AS VARCHAR) AS mes_texto,
    (SELECT tipo_medio_viva_pct FROM ${tesoro_anual} ORDER BY tipo_medio_viva_pct LIMIT 1) AS tipo_min,
    (SELECT anio FROM ${tesoro_anual} ORDER BY tipo_medio_viva_pct LIMIT 1) AS anio_tipo_min,
    (SELECT tipo_medio_viva_pct FROM ${tesoro_anual} ORDER BY anio LIMIT 1) AS tipo_ini,
    (SELECT anio FROM ${tesoro_anual} ORDER BY anio LIMIT 1) AS anio_ini
FROM ${tesoro_anual} t
ORDER BY anio DESC
LIMIT 1
```

```sql vida_media
SELECT anio, vida_media_anios FROM ${tesoro_anual} WHERE vida_media_anios IS NOT NULL ORDER BY anio
```

```sql tenedores
SELECT
    fecha,
    tenedor,
    orden,
    deuda_meur,
    cuota_pct
FROM mother.deuda_tenedores
WHERE tenedor <> 'Total'
ORDER BY fecha, orden
```

```sql tenedores_ult
SELECT
    'T' || CAST(max(trimestre) AS INTEGER) || ' de ' || CAST(max(anio) AS INTEGER) AS periodo,
    max(CASE WHEN tenedor = 'No residentes' THEN cuota_pct END) AS no_residentes,
    max(CASE WHEN tenedor = 'Banco de España' THEN cuota_pct END) AS banco_espana,
    max(CASE WHEN tenedor = 'Otras instituciones financieras residentes' THEN cuota_pct END) AS financieras,
    max(CASE WHEN tenedor = 'Otros residentes' THEN cuota_pct END) AS otros,
    max(CASE WHEN tenedor = 'Banco de España' THEN deuda_meur END) / 1000 AS banco_espana_mm,
    (SELECT cuota_pct FROM mother.deuda_tenedores WHERE tenedor = 'Banco de España' AND fecha = DATE '2014-10-01') AS banco_espana_2014
FROM mother.deuda_tenedores
WHERE fecha = (SELECT max(fecha) FROM mother.deuda_tenedores)
```

```sql prima
SELECT fecha, pais, diferencial_alemania_pb
FROM mother.deuda_bono_10
WHERE cod_pais IN ('ES', 'IT', 'PT', 'FR') AND fecha >= DATE '1995-01-01' AND diferencial_alemania_pb IS NOT NULL
ORDER BY fecha, pais
```

```sql rendimientos
SELECT fecha, pais, rendimiento_pct
FROM mother.deuda_bono_10
WHERE cod_pais IN ('ES', 'DE', 'IT', 'PT', 'FR') AND fecha >= DATE '1995-01-01'
ORDER BY fecha, pais
```

```sql prima_es
SELECT
    fecha,
    diferencial_alemania_pb,
    rendimiento_pct,
    CASE CAST(mes AS INTEGER) WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(anio AS INTEGER) AS mes_texto
FROM mother.deuda_bono_10
WHERE cod_pais = 'ES' AND diferencial_alemania_pb IS NOT NULL AND fecha >= DATE '1999-01-01'
ORDER BY fecha
```

```sql prima_hitos
SELECT
    (SELECT mes_texto FROM ${prima_es} ORDER BY fecha DESC LIMIT 1) AS mes_texto,
    (SELECT diferencial_alemania_pb FROM ${prima_es} ORDER BY fecha DESC LIMIT 1) AS ultimo,
    (SELECT rendimiento_pct FROM ${prima_es} ORDER BY fecha DESC LIMIT 1) AS rendimiento,
    (SELECT diferencial_alemania_pb FROM ${prima_es} ORDER BY fecha DESC LIMIT 1 OFFSET 12) AS hace_un_anio,
    (SELECT diferencial_alemania_pb FROM ${prima_es} ORDER BY diferencial_alemania_pb DESC LIMIT 1) AS maximo,
    (SELECT mes_texto FROM ${prima_es} ORDER BY diferencial_alemania_pb DESC LIMIT 1) AS mes_maximo,
    (SELECT diferencial_alemania_pb FROM mother.deuda_bono_10 WHERE cod_pais = 'IT' ORDER BY fecha DESC LIMIT 1) AS italia
```

```sql europa_ult
SELECT
    pais,
    cod_pais,
    deuda_pib_pct,
    deuda_eur_hab_real,
    intereses_pib_pct,
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_media_ue THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo
FROM mother.deuda_paises
WHERE anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES')
  AND (es_ue OR es_media_ue)
ORDER BY deuda_pib_pct DESC
```

```sql europa_hab
SELECT * FROM ${europa_ult} WHERE deuda_eur_hab_real IS NOT NULL ORDER BY deuda_eur_hab_real DESC
```

```sql europa_puesto
SELECT
    max(anio) AS anio,
    (SELECT count(*) + 1 FROM ${europa_ult} o WHERE o.cod_pais <> 'EU27_2020'
        AND o.deuda_pib_pct > (SELECT deuda_pib_pct FROM ${europa_ult} WHERE cod_pais = 'ES')) AS puesto_pib,
    (SELECT count(*) + 1 FROM ${europa_ult} o WHERE o.cod_pais <> 'EU27_2020'
        AND o.deuda_eur_hab_real > (SELECT deuda_eur_hab_real FROM ${europa_ult} WHERE cod_pais = 'ES')) AS puesto_hab,
    (SELECT count(*) FROM ${europa_ult} WHERE cod_pais <> 'EU27_2020') AS paises,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN deuda_pib_pct END) AS ue_pib,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN deuda_eur_hab_real END) AS ue_hab,
    max(CASE WHEN cod_pais = 'ES' THEN deuda_eur_hab_real END) AS es_hab,
    max(CASE WHEN cod_pais = 'DE' THEN deuda_eur_hab_real END) AS de_hab
FROM ${europa_ult}
```

```sql europa_serie
SELECT CAST(anio AS INTEGER) AS anio, pais, deuda_pib_pct, deuda_eur_hab_real
FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

# 💳 Zor publikoa

Espainiako administrazio publikoek (Estatua, autonomia-erkidegoak, udalak eta Gizarte Segurantza) zenbat zor duten, interesak ordaintzeak zenbat balio duen, nork uzten duen diru hori eta Espainia Europako gainerako herrialdeekin nola konparatzen den. **Gehiegizko Defizitaren Prozeduraren (GDP) araberako zorra** da, Europar Batasunean erabiltzen dena: baloreak, maileguak eta gordailuak balio nominalean, administrazio batzuek beste batzuekin duten zorra kontatu gabe. Euroko zifrak **biztanleko eta inflazioa kenduta** ematen dira, {urteko(habitante[0]?.anio_base)} eurotan.

<Grid cols=4>
    <KpiCard
        title="Zorra biztanleko"
        value={habitante[0]?.hab_real}
        formattedValue="{formatNumber(habitante[0]?.hab_real, 0)} €"
        period="{hilabetea(habitante[0]?.mes_texto)}, {urteko(habitante[0]?.anio_base)} eurotan · guztira: {formatNumber(habitante[0]?.deuda_meur / 1e6, 2)} bilioi €"
        change={habitante[0]?.var_real_anual?.toFixed(1)}
        changeUnit="%"
        changePeriod="erreala, urtebete lehenagorekin"
        direction="positive-down"
        source="Espainiako Bankua"
        sparklineData={total_mensual.map(d => ({...d, y: d.deuda_eur_hab_real}))}
    />
    <KpiCard
        title="Zorra BPGaren %"
        value={pib_hitos[0]?.ultimo}
        formattedValue="% {formatNumber(pib_hitos[0]?.ultimo, 1)}"
        period="{pib_hitos[0]?.anio} · EB-27ko batez bestekoa: % {formatNumber(europa_puesto[0]?.ue_pib, 1)}"
        change={(pib_hitos[0]?.ultimo - pib_hitos[0]?.anterior)?.toFixed(1)}
        changeUnit=" p.p."
        changePeriod="aurreko urtearekin"
        direction="positive-down"
        source="Eurostat (GDP)"
        sparklineData={total_anual.map(d => ({...d, y: d.deuda_pib_pct}))}
    />
    <KpiCard
        title="Interesak biztanleko"
        value={intereses_ult[0]?.intereses_eur_hab_real}
        formattedValue="{formatNumber(intereses_ult[0]?.intereses_eur_hab_real, 0)} €"
        period="{intereses_ult[0]?.anio}, {urteko(intereses_ult[0]?.anio_base)} eurotan · BPGaren % {formatNumber(intereses_ult[0]?.intereses_pib_pct, 1)} · {formatNumber(intereses_ult[0]?.dias_gasto_intereses, 0)} egun gastu publiko"
        direction="positive-down"
        source="Eurostat (GDP)"
        sparklineData={intereses_es.filter(d => d.intereses_eur_hab_real != null).map(d => ({...d, y: d.intereses_eur_hab_real}))}
    />
    <KpiCard
        title="Arrisku-prima"
        value={prima_hitos[0]?.ultimo}
        formattedValue="{formatNumber(prima_hitos[0]?.ultimo, 0)} o.p."
        period="{hilabetea(prima_hitos[0]?.mes_texto)} · 10 urteko bonua: % {formatNumber(prima_hitos[0]?.rendimiento, 2)}"
        change={(prima_hitos[0]?.ultimo - prima_hitos[0]?.hace_un_anio)?.toFixed(0)}
        changeUnit=" o.p."
        changePeriod="urtebete lehenagorekin"
        direction="positive-down"
        source="Eurostat"
        sparklineData={prima_es.map(d => ({...d, y: d.diferencial_alemania_pb}))}
    />
</Grid>

## Zenbat zor du biztanle bakoitzak?

{hilabetea(habitante[0]?.mes_texto, 1)} administrazio publikoen zorra biztanleko {formatNumber(habitante[0]?.hab_real, 0)} €-ren baliokidea zen, {urteko(habitante[0]?.anio_base)} eurotan (gaurko {formatNumber(habitante[0]?.hab_nominal, 0)} €, doitu gabe). 2007aren amaieran, finantza-krisiaren aurretik, {formatNumber(habitante[0]?.hab_real_2007, 0)} € ziren, eta {hilabetea(habitante[0]?.mes_ini, 1)}, {formatNumber(habitante[0]?.hab_real_ini, 0)} €, hori ere inflazioa kenduta. Zor osoa biztanleriaren artean zatitzea da (lan propioa, Espainiako Bankuaren eta INEren erroldaren datuekin): ez da pertsona bakoitzak zor duena, zifra eskalan jartzeko modu bat baizik.

<LineChart
    data={habitante_serie}
    x=fecha
    y=euros
    series=serie
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko"
    seriesColors={{'Descontada la inflación': '#b91c1c', 'Sin descontar (euros de cada mes)': '#94a3b8'}}
    title="Zor publikoa biztanleko, {urteko(habitante[0]?.anio_base)} eurotan eta hilabete bakoitzeko eurotan"
/>

Ekonomiaren tamainarekin neurtuta, zorra BPGaren % {formatNumber(pib_hitos[0]?.minimo, 1)}eko minimotik ({urtean(pib_hitos[0]?.anio_min)}) % {formatNumber(pib_hitos[0]?.maximo, 1)}eko maximora ({urtean(pib_hitos[0]?.anio_max)}) igaro zen, eta {pib_hitos[0]?.anio} urtea % {formatNumber(pib_hitos[0]?.ultimo, 1)}ean itxi zuen. Ratioa jaitsi daiteke euroetan zorrak gora egiten jarraitu arren, BPG nominala azkarrago hazten bada.

<LineChart
    data={total_anual}
    x=anio
    y=deuda_pib_pct
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="BPGaren %"
    colorPalette={['#b91c1c']}
    title="Espainiako zor publikoa BPGaren % gisa (urte bakoitzeko abenduaren 31n)"
/>

## Zein administraziok du zor gehien?

Gehiena Estatuaren zorra da, eta Estatuak, gainera, autonomia-erkidegoei (Autonomia Erkidegoen Likidezia Funtsa eta beste mekanismo batzuk) eta Gizarte Segurantzari mailegatzen die. Administrazioen arteko mailegu horiek jasotzen dituenaren zorrean eta ematen dituenaren zorrean agertzen dira; horregatik kentzen dira guztizkora iristeko. Erkidegoen zorra BPGaren % {formatNumber(ccaa_hitos[0]?.ccaa_2007, 1)} izatetik (2007an) % {formatNumber(ccaa_hitos[0]?.ccaa_ult, 1)} izatera igaro zen; Gizarte Segurantzarena, % {formatNumber(ccaa_hitos[0]?.ss_2007, 1)}etik % {formatNumber(ccaa_hitos[0]?.ss_ult, 1)}era, ia osorik Estatuaren maileguak pentsioak ordaintzeko. Udalena % {formatNumber(ccaa_hitos[0]?.cl_2012, 1)}etik (2012an) % {formatNumber(ccaa_hitos[0]?.cl_ult, 1)}era jaitsi zen.

<LineChart
    data={subsectores}
    x=anio
    y=deuda_pib_pct
    series=sector
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="BPGaren %"
    seriesColors={{'Administración central': '#b91c1c', 'Comunidades autónomas': '#1d4ed8', 'Corporaciones locales': '#0f766e', 'Seguridad Social': '#f59e0b'}}
    title="Administrazio bakoitzaren zorra BPGaren % gisa (beste administrazio batzuei zor dietena kendu gabe)"
/>

Egoera {hilabetea(habitante[0]?.mes_texto, 1)}, Espainiako Bankuak argitaratutako azken hilabetea:

<DataTable data={ultimo_mes_sectores} rows=all>
    <Column id=sector title="Administrazioa" />
    <Column id=deuda_mm title="Zorra (mila milioi €)" fmt='#,##0.0' />
    <Column id=deuda_eur_hab_real title="Biztanleko ({urteko(habitante[0]?.anio_base)} €)" fmt='#,##0' />
    <Column id=sobre_total_pct title="Guztizko bateratuaren %" fmt='0.0' />
</DataTable>

Autonomia-erkidego eta udal bakoitzaren zorra [Lurraldeak](/eu/territorios) atalean dago.

## Zergatik igotzen edo jaisten da zorra?

Lan propioa, Eurostaten Gehiegizko Defizitaren Prozeduraren jakinarazpenetik abiatuta. Urtero, BPGaren % gisa zorrak duen aldaketa lau zatitan banatzen da: **defizit primarioa** (interesak kontatu gabe, sartzen dena baino gehiago gastatzea), **interesak**, **BPG nominalaren hazkundea** (ratioa murrizten du izendatzailea handitzen duelako) eta **beste doikuntza batzuk** (aktiboen erosketak, bankuei laguntzak, Altxorraren gordailuen aldaketa). Zerotik gorako barrek zorra igotzen dute; azpikoek, jaitsi.

<BarChart
    data={dinamica_largo}
    x=anio
    y=puntos
    series=componente
    type=stacked
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="BPGaren puntuak"
    seriesColors={{'Déficit primario (o superávit, si resta)': '#b91c1c', 'Intereses': '#f59e0b', 'Crecimiento del PIB nominal': '#0f766e', 'Otros ajustes (stock-flujo)': '#94a3b8'}}
    title="Zer osatzen duen zorraren urteko aldaketa BPGaren % gisa"
/>

{urtetik(tramos[1]?.desde)} {urtera(tramos[1]?.hasta)} zorra BPGaren {formatNumber(tramos[1]?.variacion, 0)} puntu igo zen: {formatNumber(tramos[1]?.primario, 0)} defizit primarioagatik, {formatNumber(tramos[1]?.intereses, 0)} interesengatik, {formatNumber(tramos[1]?.crecimiento, 0)} BPGaren eraginagatik eta {formatNumber(tramos[1]?.ajustes, 0)} beste doikuntza batzuengatik, horien artean 2012ko bankuei laguntzak. {urtean(tramos[3]?.desde)}, pandemiaren urtean, {formatNumber(tramos[3]?.variacion, 0)} puntu igo zen: {formatNumber(tramos[3]?.crecimiento, 0)} BPGaren jaitsieragatik eta {formatNumber(tramos[3]?.primario, 0)} defizit primarioagatik. {urtetik(tramos[4]?.desde)} {urtera(tramos[4]?.hasta)} {formatNumber(-tramos[4]?.variacion, 0)} puntu jaitsi zen, defizit primarioak gehitzen jarraitu bazuen ere ({formatNumber(tramos[4]?.primario, 0)} puntu) eta interesek beste {formatNumber(tramos[4]?.intereses, 0)}: BPG nominalaren hazkundeak, 2022an eta 2023an inflazio handiarekin, {formatNumber(-tramos[4]?.crecimiento, 0)} puntu kendu zituen.

<DataTable data={dinamica_desc} rows=10>
    <Column id=anio title="Urtea" fmt='0' />
    <Column id=deuda_pib_pct title="Zorra (BPGaren %)" fmt='0.0' />
    <Column id=variacion_pp title="Aldaketa (p.p.)" fmt='0.0' contentType=colorscale colorScale=negative />
    <Column id=efecto_saldo_primario_pp title="Defizit primarioa" fmt='0.0' />
    <Column id=efecto_intereses_pp title="Interesak" fmt='0.0' />
    <Column id=efecto_crecimiento_pp title="BPGaren hazkundea" fmt='0.0' />
    <Column id=ajuste_stock_flujo_pp title="Beste doikuntzak" fmt='0.0' />
    <Column id=crecimiento_nominal_pct title="BPG nominala (urteko %)" fmt='0.0' />
</DataTable>

## Zenbat balio dute interesek?

{urtean(intereses_ult[0]?.anio)} administrazioek {formatNumber(intereses_ult[0]?.intereses_meur / 1000, 1)} mila milioi euro ordaindu zituzten interesetan: BPGaren % {formatNumber(intereses_ult[0]?.intereses_pib_pct, 1)} (EB-27ko batez bestekoa: % {formatNumber(intereses_ult[0]?.ue_pib, 1)}) eta {formatNumber(intereses_ult[0]?.intereses_eur_hab_real, 0)} € biztanleko, {urteko(intereses_ult[0]?.anio_base)} eurotan. Biztanleko eta inflazioa kenduta, {urtetik(intereses_ult[0]?.anio_ini_hab)} maximoa {formatNumber(intereses_ult[0]?.max_hab, 0)} € izan zen ({urtean(intereses_ult[0]?.anio_max_hab)}) eta minimoa {formatNumber(intereses_ult[0]?.min_hab, 0)} € ({urtean(intereses_ult[0]?.anio_min_hab)}).

<LineChart
    data={intereses_paises}
    x=anio
    y=intereses_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="BPGaren %"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Zor publikoaren interesak BPGaren % gisa"
/>

### Interesetara joaten diren gastu publikoko egunak

Lan propioa: urte bateko administrazioen gastu guztia bere 365 egunetan berdin banatuko balitz, {urteko(intereses_ult[0]?.anio)} interesek **{formatNumber(intereses_ult[0]?.dias_gasto_intereses, 0)} egun** eramango zituzketen (gastuaren % {formatNumber(intereses_ult[0]?.intereses_gasto_pct, 1)}). EB-27ko batez bestekoan {formatNumber(intereses_ult[0]?.ue_dias, 0)} egun dira.

<BarChart
    data={dias_paises}
    x=pais
    y=dias_gasto_intereses
    series=grupo
    swapXY=true
    sort=false
    yFmt='0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Urteko gastu publikoaren zenbat egun diren interesen baliokide, {intereses_ult[0]?.anio}"
/>

### Interesak hezkuntzarekin, osasunarekin eta defentsarekin alderatuta

Gastuaren funtziokako sailkapenarekin (COFOG), Eurostatek urtebete beranduago argitaratzen duena. {urtean(frente_educacion_es[0]?.anio)}, Espainiak interesetan ordaindutakoa hezkuntzako gastu publiko osoaren % {formatNumber(frente_educacion_es[0]?.intereses_frente_educacion_pct, 0)}ren baliokidea zen (lan propioa).

<BarChart
    data={partidas}
    x=partida
    y=pib_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="BPGaren %"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8'}}
    title="Gastu publikoa interesetan eta beste partida batzuetan, BPGaren %, {partidas[0]?.anio}"
/>

<LineChart
    data={frente_educacion}
    x=anio
    y=intereses_frente_educacion_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="hezkuntzako gastuaren %"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Zorraren interesak hezkuntzako gastu publikoaren % gisa"
/>

### Estatuak ordaintzen duen interes-tasa

Zorraren kostua poliki aldatzen da: hilero zati bat baino ez da berritzen. Zirkulazioan dagoen Estatuaren zor osoaren batez besteko tasa % {formatNumber(tesoro_ult[0]?.tipo_ini, 2)} izatetik ({urtean(tesoro_ult[0]?.anio_ini)}) % {formatNumber(tesoro_ult[0]?.tipo_min, 2)}eko minimora jaitsi zen ({urtean(tesoro_ult[0]?.anio_tipo_min)}), eta {hilabetea(tesoro_ult[0]?.mes_texto, 1)} % {formatNumber(tesoro_ult[0]?.tipo_medio_viva_pct, 2)} zen. {urtean(tesoro_ult[0]?.anio)} jaulkitakoa{#if tesoro_ult[0]?.es_parcial} ({hilabetea(tesoro_ult[0]?.mes_texto)} arte){/if} % {formatNumber(tesoro_ult[0]?.tipo_nuevas_emisiones_pct, 2)}eko batez besteko tasan kokatu zen: zor biziaren batez besteko tasa baino handiagoa den bitartean, batez besteko kostuak gora egiten jarraituko du. Estatuaren zorraren batez besteko bizitza {formatNumber(tesoro_ult[0]?.vida_media_anios, 1)} urtekoa da.

<LineChart
    data={tesoro_mensual}
    x=fecha
    y=tipo
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="urteko %"
    seriesColors={{'Tipo medio de toda la deuda viva': '#b91c1c', 'Tipo de lo emitido cada mes': '#94a3b8'}}
    title="Estatuaren zorra: zor biziaren eta jaulkipen berrien batez besteko tasa"
/>

<LineChart
    data={vida_media}
    x=anio
    y=vida_media_anios
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="urteak"
    startingAtZero={false}
    colorPalette={['#1d4ed8']}
    title="Estatuaren zorraren batez besteko bizitza (urteak, urte amaieran)"
/>

## Nork du zorra?

{hiruhilekoan(tenedores_ult[0]?.periodo)}, administrazioen zorraren % {formatNumber(tenedores_ult[0]?.no_residentes, 0)} **egoiliar ez direnen** esku zegoen (Espainiatik kanpoko inbertitzaileak, bankuak eta banku zentralak). **Espainiako Bankuak** % {formatNumber(tenedores_ult[0]?.banco_espana, 0)} zuen ({formatNumber(tenedores_ult[0]?.banco_espana_mm, 0)} mila milioi euro), 2014aren amaierako % {formatNumber(tenedores_ult[0]?.banco_espana_2014, 0)}aren aldean, Eurosistemak 2015ean zor publikoa erosten hasi aurretik. Espainiako bankuek, aseguru-etxeek eta funtsek % {formatNumber(tenedores_ult[0]?.financieras, 0)} zuten, eta gainerako egoiliarrek (enpresak, etxeak eta beste administrazio batzuk), % {formatNumber(tenedores_ult[0]?.otros, 0)}.

<AreaChart
    data={tenedores}
    x=fecha
    y=deuda_meur
    series=tenedor
    type=stacked100
    yAxisTitle="zorraren %"
    seriesColors={{'Banco de España': '#b91c1c', 'Otras instituciones financieras residentes': '#1d4ed8', 'Otros residentes': '#0f766e', 'No residentes': '#94a3b8'}}
    title="Nork duen administrazio publikoen zorra (guztizkoaren %, hiruhilekoaren amaieran)"
/>

## Arrisku-prima

Arrisku-prima Espainiako 10 urteko bonuak eta alemaniarrak ordaintzen dutenaren arteko aldea da, oinarrizko puntutan (100 oinarrizko puntu ehuneko puntu 1 dira). {hilabetea(prima_hitos[0]?.mes_texto, 1)} {formatNumber(prima_hitos[0]?.ultimo, 0)} oinarrizko puntukoa zen, 10 urteko bonua % {formatNumber(prima_hitos[0]?.rendimiento, 2)}ean zegoela. 1999an eurora sartu zenetik, hileko maximoa {formatNumber(prima_hitos[0]?.maximo, 0)} puntukoa izan zen ({hilabetea(prima_hitos[0]?.mes_maximo, 1)}). Italiakoa {formatNumber(prima_hitos[0]?.italia, 0)} puntukoa zen.

<LineChart
    data={prima}
    x=fecha
    y=diferencial_alemania_pb
    series=pais
    yFmt='0'
    yAxisTitle="oinarrizko puntuak Alemaniaren gainetik"
    seriesColors={{'España': '#b91c1c', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Arrisku-prima: 10 urteko bonu alemaniarrarekiko aldea (hileko batez bestekoa)"
/>

<LineChart
    data={rendimientos}
    x=fecha
    y=rendimiento_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="urteko %"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="10 urteko bonuaren errendimendua"
/>

## Espainia Europarekin alderatuta

{urtean(europa_puesto[0]?.anio)}, Espainia EBko {europa_puesto[0]?.paises} herrialdeetatik {europa_puesto[0]?.puesto_pib}. zen zorrari dagokionez BPGaren % gisa (% {formatNumber(pib_hitos[0]?.ultimo, 1)}, batez bestekoaren % {formatNumber(europa_puesto[0]?.ue_pib, 1)}aren aldean). Biztanleko, {europa_puesto[0]?.puesto_hab}.: {formatNumber(europa_puesto[0]?.es_hab, 0)} €, EB-27ko batez bestekoaren {formatNumber(europa_puesto[0]?.ue_hab, 0)} € eta Alemaniaren {formatNumber(europa_puesto[0]?.de_hab, 0)} €-ren aldean. Biztanleko zorra zorraren eta errentaren araberakoa da: Alemaniak gutxiago zor du bere BPGaren proportzioan, baina bere biztanleko BPGa handiagoa da.

<BarChart
    data={europa_ult}
    x=pais
    y=deuda_pib_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Zor publikoa BPGaren % gisa herrialdeka, {europa_puesto[0]?.anio}"
/>

<BarChart
    data={europa_hab}
    x=pais
    y=deuda_eur_hab_real
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Zor publikoa biztanleko, {europa_puesto[0]?.anio} (euroak)"
/>

<LineChart
    data={europa_serie}
    x=anio
    y=deuda_pib_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="BPGaren %"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Zor publikoa BPGaren % gisa: Espainia eta erreferentziako herrialdeak"
/>

<LineChart
    data={europa_serie.filter(d => d.deuda_eur_hab_real != null)}
    x=anio
    y=deuda_eur_hab_real
    series=pais
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, inflazioa kenduta"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Zor publikoa biztanleko, {urteko(habitante[0]?.anio_base)} eurotan (herrialde bakoitzeko KPIHarekin deflaktatua)"
/>

<DataTable data={europa_ult} rows=all>
    <Column id=pais title="Herrialdea" />
    <Column id=deuda_pib_pct title="Zorra (BPGaren %)" fmt='0.0' contentType=colorscale colorScale=negative />
    <Column id=deuda_eur_hab_real title="Zorra biztanleko (€)" fmt='#,##0' />
    <Column id=intereses_pib_pct title="Interesak (BPGaren %)" fmt='0.0' />
</DataTable>

Administrazio guztien defizitari eta kontuei buruz gehiago [Kontu publikoak](/eu/cuentas-publicas) atalean, funtziokako gastuari buruz [Gastuak](/eu/cuentas-publicas/gastos) atalean eta Gizarte Segurantzari buruz [Pentsioak](/eu/cuentas-publicas/pensiones) atalean.

---

**Iturriak eta oharrak**

- [Espainiako Bankua, Estatistika Buletina, 11. kapitulua «Administrazio Publikoak»](https://www.bde.es/webbe/es/estadisticas/temas/administraciones-publicas.html): GDP zorra hilero, guztizkoa eta azpisektore bakoitzarena (11.b taula) eta zorra edukitzaileen arabera (11.13 taula). Berrerabilpen librea, iturria aipatuz.
- [Eurostat, gov_10dd_edpt1](https://ec.europa.eu/eurostat/databrowser/view/gov_10dd_edpt1/default/table): Gehiegizko Defizitaren Prozeduraren jakinarazpena (zorra, defizita, interesak eta BPG herrialde eta azpisektoreka). [gov_10a_main](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_main/default/table): administrazioen gastu osoa. [gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table): funtziokako gastua (COFOG). [irt_lt_mcby_m](https://ec.europa.eu/eurostat/databrowser/view/irt_lt_mcby_m/default/table): 10 urteko bonuaren errendimendua. CC BY 4.0 lizentzia.
- [Altxor Publikoa, Estatuaren zorraren hileko estatistikak](https://www.tesoro.es/deuda-publica/estad%C3%ADsticas-mensuales): zirkulazioan dagoen zorraren batez besteko interes-tasa, jaulkipen berrien tasa eta batez besteko bizitza (eta [2001etik aurrerako historikoak](https://www.tesoro.es/deuda-publica/historico-de-estadisticas/tipo-inter%C3%A9s-medio)).
- Biztanleria: INEren errolda Espainiarako eta Eurostaten biztanleria herrialdeen arteko konparaziorako (horregatik Espainiako biztanleko zorra apur bat aldatzen da atal batetik bestera). Inflazioa: INEren KPI Espainiarako eta herrialde bakoitzeko KPIH konparaziorako. Hileko serian, hilabete bakoitza bere urteko KPIaren urteko batez bestekoarekin deflaktatzen da; aurtengo urtean, argitaratutako hilabeteenarekin. Eurorik gabeko herrialdeak urte bakoitzeko truke-tasan bihurtzen dira.
- Administrazio bakoitzaren zorra ez dago haien artean bateratuta: haien batura guztizkoa baino handiagoa da. Altxorraren batez besteko tasa eta bizitza Estatuaren zorrarenak dira, ez administrazio guztienak.
- Lan propioa: zorra eta interesak biztanleko, interesetan gastatutako egunak, interesak hezkuntzako gastuarekin alderatuta, arrisku-prima eta zorraren aldaketaren deskonposizioa. Metodoa: [docs/elaboracion-propia/deuda.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/deuda.md).
