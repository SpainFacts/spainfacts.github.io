---
title: Seguridade viaria
description: "Mortos e feridos en accidentes de tráfico en España desde 1970: por habitante, por vehículo e por quilómetro percorrido; quen morre (peóns, motoristas, ciclistas, condutores), en que vías e a que horas, alcohol e drogas nos condutores falecidos, provincias e comunidades, e comparación con Europa e o obxectivo de 2030."
i18n_origen: 2443b162e1c2
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import Comparativa from '../../../../../../../src/lib/components/Comparativa.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Etiquetas visibles: aquí y no en el SQL, que es idéntico en todas las traducciones
    const TIPO_DIA = { laborable: 'De luns a xoves', viernes: 'Venres', finde: 'Sábado e domingo' };
    const VEHICULO = { turismo: 'Turismos', moto: 'Motos e ciclomotores' };
    const SUSTANCIA = { alcohol: 'Alcohol', drogas: 'Drogas', psicofarmacos: 'Psicofármacos' };
    const COMPUTO = { '24 horas': 'Nas primeiras 24 horas', '30 días': 'Nos 30 días seguintes' };
    const USUARIO = {
        peaton: 'Peóns', bicicleta: 'Bicicletas', vmp: 'Patinetes e outros VMP', ciclomotor: 'Ciclomotores',
        motocicleta: 'Motocicletas', turismo: 'Turismos', furgoneta: 'Furgonetas e camións lixeiros',
        camion: 'Camións de máis de 3.500 kg', autobus: 'Autobuses', otro: 'Outros'
    };
    const DIA = { 1: 'Luns', 2: 'Martes', 3: 'Mércores', 4: 'Xoves', 5: 'Venres', 6: 'Sábado', 7: 'Domingo' };
    const DIA_ART = { 1: 'luns', 2: 'martes', 3: 'mércores', 4: 'xoves', 5: 'venres', 6: 'sábado', 7: 'domingo' };
    const SERIE = {
        por_habitante: 'Por habitante', por_vehiculo: 'Por vehículo', por_km: 'Por km percorrido',
        fallecidos_esperados_tasa_2003: 'Coa taxa de 2003', fallecidos: 'Rexistrados',
        interurbanas: 'Vías interurbanas', urbanas: 'Vías urbanas', hombres: 'Homes', mujeres: 'Mulleres',
        ES: 'España', EU27_2020: 'UE-27'
    };
    const TIPO_VIA = {
        autopista: 'Autoestradas e autovías', convencional: 'Estradas convencionais',
        enlace: 'Ramais de enlace e vías de servizo', calle: 'Rúas', ciclista: 'Vías e sendas ciclistas',
        otra: 'Outras (camiños, recintos...)'
    };
    // Grupos de edad tal como salen del SQL: la clave es el texto del SQL
    const EDAD = {
        '0 a 14': '0 a 14', '15 a 24': '15 a 24', '25 a 34': '25 a 34', '35 a 44': '35 a 44', '45 a 54': '45 a 54',
        '55 a 64': '55 a 64', '65 y más': '65 e máis', 'Menos de 15': 'Menos de 15', '15 a 17': '15 a 17',
        '18 a 24': '18 a 24', '25 a 49': '25 a 49', '50 a 64': '50 a 64'
    };
    const edadTexto = (g) => EDAD[g] ?? g;
    const etiquetar = (filas, columna, f) => Array.from(filas ?? []).map((d) => ({ ...d, [columna]: f(d) }));
    // De ancho a largo, con el nombre visible de cada serie
    const alargar = (filas, columnas) => Array.from(filas ?? []).flatMap((d) =>
        columnas.map((c) => ({ anio: d.anio, serie: SERIE[c], valor: d[c] })));
</script>

```sql espana
SELECT * FROM mother.vial_espana ORDER BY anio
```

```sql ultimo
SELECT e.*,
    lag_f.fallecidos AS fallecidos_anterior,
    100.0 * (e.fallecidos / lag_f.fallecidos - 1) AS variacion_pct,
    (SELECT fallecidos FROM mother.vial_espana WHERE anio = 1993) AS fallecidos_1993,
    (SELECT max(fallecidos) FROM mother.vial_espana) AS fallecidos_max,
    (SELECT arg_max(anio, fallecidos) FROM mother.vial_espana) AS anio_max,
    (SELECT sum(vidas_ahorradas_2003) FROM mother.vial_espana WHERE anio > 2003) AS vidas_ahorradas_total,
    (SELECT min(anio) FROM mother.vial_espana WHERE anio > 2003) AS vidas_desde
FROM mother.vial_espana e
LEFT JOIN mother.vial_espana lag_f ON lag_f.anio = e.anio - 1
WHERE e.anio = (SELECT max(anio) FROM mother.vial_espana)
```

```sql serie_30d
SELECT anio, fallecidos, fallecidos_por_millon_hab, heridos_hospitalizados_por_100k_hab
FROM mother.vial_espana
WHERE computo = '30 días'
ORDER BY anio
```

```sql ue_ultimo
SELECT e.anio, e.fallecidos_por_millon_hab AS espana, u.fallecidos_por_millon_hab AS ue,
    (SELECT count(*) + 1 FROM mother.vial_europa x
        WHERE x.anio = e.anio AND x.cod_pais <> 'EU27_2020' AND x.fallecidos_por_millon_hab < e.fallecidos_por_millon_hab
        AND x.cod_pais IN ('AT','BE','BG','CY','CZ','DE','DK','EE','GR','ES','FI','FR','HR','HU','IE','IT','LT','LU','LV','MT','NL','PL','PT','RO','SE','SI','SK')) AS puesto
FROM mother.vial_europa e
JOIN mother.vial_europa u ON u.anio = e.anio AND u.cod_pais = 'EU27_2020'
WHERE e.cod_pais = 'ES' AND e.fallecidos_por_millon_hab IS NOT NULL
ORDER BY e.anio DESC
LIMIT 1
```

# 🚦 Seguridade viaria: accidentes de tráfico

En {ultimo[0]?.anio} morreron {formatNumber(ultimo[0]?.fallecidos, 0)} persoas nas estradas e rúas de España, contando a quen faleceu nos 30 días seguintes ao accidente: {formatNumber(ultimo[0]?.fallecidos_por_millon_hab, 0)} por cada millón de habitantes. En {ultimo[0]?.anio_max} foron {formatNumber(ultimo[0]?.fallecidos_max, 0)} contando só as primeiras 24 horas. Esta páxina conta cantos morren e cantos acaban no hospital, quen son, onde e cando ocorre, que papel teñen o alcohol e as drogas, e como está España fronte a Europa.

<Grid cols=4>
    <KpiCard
        title="Falecidos en accidentes de tráfico"
        value={ultimo[0]?.fallecidos_por_millon_hab}
        formattedValue="{formatNumber(ultimo[0]?.fallecidos_por_millon_hab, 1)} por millón de hab."
        period="{formatNumber(ultimo[0]?.fallecidos, 0)} falecidos a 30 días en {ultimo[0]?.anio} ({formatNumber(ultimo[0]?.variacion_pct, 1)} % fronte ao ano anterior)"
        direction="positive-down"
        source="DGT"
        sparklineData={serie_30d.map(d => ({...d, y: d.fallecidos_por_millon_hab}))}
    />
    <KpiCard
        title="Feridos hospitalizados"
        value={ultimo[0]?.heridos_hospitalizados_por_100k_hab}
        formattedValue="{formatNumber(ultimo[0]?.heridos_hospitalizados_por_100k_hab, 1)} por 100.000 hab."
        period="{formatNumber(ultimo[0]?.heridos_hospitalizados, 0)} feridos ingresados máis de 24 horas en {ultimo[0]?.anio}"
        direction="positive-down"
        source="DGT"
        sparklineData={serie_30d.map(d => ({...d, y: d.heridos_hospitalizados_por_100k_hab}))}
    />
    <KpiCard
        title="Fronte á UE"
        value={ue_ultimo[0]?.espana}
        formattedValue="{formatNumber(ue_ultimo[0]?.espana, 0)} fronte a {formatNumber(ue_ultimo[0]?.ue, 0)}"
        period="falecidos por millón de hab. en España e na UE-27 en {ue_ultimo[0]?.anio}; posto {ue_ultimo[0]?.puesto} de 27 (1 = menos mortes)"
        direction="positive-down"
        source="Eurostat"
    />
    <KpiCard
        title="Vidas aforradas fronte a 2003"
        value={ultimo[0]?.vidas_ahorradas_total}
        formattedValue={formatNumber(ultimo[0]?.vidas_ahorradas_total, 0)}
        period="falecidos de menos entre {ultimo[0]?.vidas_desde} e {ultimo[0]?.anio} que se o risco por habitante seguise como en 2003 · elaboración propia"
        direction="positive-up"
        source="DGT e INE"
        sparklineData={espana.filter(d => d.vidas_ahorradas_2003 != null).map(d => ({...d, y: d.vidas_ahorradas_2003}))}
    />
</Grid>

## Cantos morren cada ano?

<LineChart
    data={espana}
    x=anio
    y=fallecidos_por_millon_hab
    xFmt="0"
    yFmt=num0
    colorPalette={['#dc2626']}
    title="Falecidos en accidentes de tráfico por millón de habitantes desde 1970"
/>

<p class="text-xs text-gray-500">Ata 1992 só se contaban os mortos nas primeiras 24 horas (OCDE / Foro Internacional do Transporte, con datos da DGT); desde 1993, os que morren nos 30 días seguintes. A DGT estima que a 30 días os mortos dos anos 80 serían un 30 % máis (en 1989, uns 9.344). Poboación: padrón do INE desde 1996, Eurostat antes.</p>

```sql serie_barras
SELECT anio, fallecidos, computo FROM mother.vial_espana ORDER BY anio
```

<BarChart
    data={etiquetar(serie_barras, 'computo_texto', (d) => COMPUTO[d.computo])}
    x=anio
    y=fallecidos
    series=computo_texto
    xFmt="0"
    yFmt=num0
    colorPalette={['#fca5a5', '#dc2626']}
    seriesOrder={[COMPUTO['24 horas'], COMPUTO['30 días']]}
    title="Falecidos (número total), segundo o prazo do cómputo"
/>

Algunhas datas de contexto, sen que se poida atribuír a unha soa delas a baixada: o permiso de conducir por puntos entrou en vigor o 1 de xullo de 2006; a reforma do Código Penal que converteu en delito conducir a máis de 60 km/h por riba do límite en cidade ou 80 en estrada, ou con máis de 1,2 g/l de alcohol no sangue, o 2 de decembro de 2007; o límite de 90 km/h en todas as estradas convencionais, o 29 de xaneiro de 2019; e o de 30 km/h nas rúas dun carril por sentido, o 11 de maio de 2021. En 2020 o confinamento reduciu o tráfico.

```sql heridos
SELECT anio, heridos_hospitalizados_por_100k_hab, 1e5 * heridos_no_hospitalizados / poblacion AS heridos_no_hospitalizados_por_100k_hab
FROM mother.vial_espana
WHERE heridos_hospitalizados IS NOT NULL AND poblacion IS NOT NULL
ORDER BY anio
```

<LineChart
    data={heridos}
    x=anio
    y=heridos_hospitalizados_por_100k_hab
    xFmt="0"
    yFmt=num0
    colorPalette={['#f97316']}
    title="Feridos hospitalizados por 100.000 habitantes desde 1993"
/>

<p class="text-xs text-gray-500">Feridos hospitalizados: ingresados máis de 24 horas (ata 2013, «feridos graves»). Os feridos leves rexistrados subiron en lugar de baixar ({formatNumber(ultimo[0]?.heridos_no_hospitalizados, 0)} en {ultimo[0]?.anio}), en parte porque se rexistran máis ca antes.</p>

## Por habitante, por vehículo e por quilómetro

```sql tasas
SELECT anio,
    100.0 * fallecidos_por_millon_hab / first_value(fallecidos_por_millon_hab) OVER (ORDER BY anio) AS por_habitante,
    100.0 * fallecidos_por_100k_vehiculos / first_value(fallecidos_por_100k_vehiculos) OVER (ORDER BY anio) AS por_vehiculo,
    100.0 * fallecidos_por_1000m_vehkm / first_value(fallecidos_por_1000m_vehkm) OVER (ORDER BY anio) AS por_km
FROM mother.vial_espana
WHERE anio >= 1995 AND fallecidos_por_1000m_vehkm IS NOT NULL
ORDER BY anio
```

```sql tasas_ultimo
SELECT anio, fallecidos_por_100k_vehiculos, fallecidos_por_1000m_vehkm, parque_vehiculos
FROM mother.vial_espana
WHERE fallecidos_por_1000m_vehkm IS NOT NULL
ORDER BY anio DESC
LIMIT 1
```

Os mortos baixaron moito máis axiña do que medraban a poboación, os vehículos e os quilómetros percorridos. En {tasas_ultimo[0]?.anio} morreron {formatNumber(tasas_ultimo[0]?.fallecidos_por_100k_vehiculos, 1)} persoas por cada 100.000 vehículos do parque e {formatNumber(tasas_ultimo[0]?.fallecidos_por_1000m_vehkm, 1)} por cada 1.000 millóns de km percorridos polos vehículos.

<LineChart
    data={alargar(tasas, ['por_habitante', 'por_vehiculo', 'por_km'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.por_habitante, SERIE.por_vehiculo, SERIE.por_km]}
    yFmt=num0
    xFmt="0"
    colorPalette={['#dc2626', '#2563eb', '#16a34a']}
    title="Risco de morrer na estrada: por habitante, por vehículo e por km percorrido (1995 = 100)"
/>

<p class="text-xs text-gray-500">Por habitante: padrón do INE. Por vehículo: parque da DGT. Por km: falecidos por 1.000 millóns de vehículos-km segundo a OCDE / Foro Internacional do Transporte, que usa os vehículos-km que estima o Ministerio de Transportes.</p>

## Vidas aforradas fronte a 2003

```sql vidas
SELECT anio, fallecidos, fallecidos_esperados_tasa_2003, vidas_ahorradas_2003
FROM mother.vial_espana
WHERE anio >= 2003
ORDER BY anio
```

Se cada ano morrese a mesma proporción de habitantes ca en 2003, entre {ultimo[0]?.vidas_desde} e {ultimo[0]?.anio} falecerían {formatNumber(ultimo[0]?.vidas_ahorradas_total, 0)} persoas máis das que morreron. En {ultimo[0]?.anio}, coa taxa de 2003, morrerían {formatNumber(ultimo[0]?.fallecidos_esperados_tasa_2003, 0)} persoas; morreron {formatNumber(ultimo[0]?.fallecidos, 0)}.

<LineChart
    data={alargar(vidas, ['fallecidos_esperados_tasa_2003', 'fallecidos'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.fallecidos_esperados_tasa_2003, SERIE.fallecidos]}
    xFmt="0"
    yFmt=num0
    colorPalette={['#a3a3a3', '#dc2626']}
    title="Falecidos rexistrados e os que habería coa taxa por habitante de 2003"
/>

<p class="text-xs text-gray-500">Elaboración propia a partir da DGT e o padrón do INE. Non é un efecto causal de ningunha medida: recolle á vez coches máis seguros, autovías, máis controis, mellor atención sanitaria, crises económicas e a pandemia. Método e limitacións en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/vial.md">docs/elaboracion-propia/vial.md</a>.</p>

## Quen morre?

```sql usuarios_ultimo
SELECT anio, usuario, usuario_nombre, usuario_orden, vulnerable, fallecidos, heridos_hospitalizados,
    100.0 * fallecidos / sum(fallecidos) OVER () AS fallecidos_pct
FROM mother.vial_usuarios
WHERE zona = 'todas' AND anio = (SELECT max(anio) FROM mother.vial_usuarios)
ORDER BY usuario_orden
```

```sql vulnerables
SELECT anio,
    100.0 * sum(fallecidos) FILTER (WHERE vulnerable) / sum(fallecidos) AS vulnerables_pct,
    sum(fallecidos) FILTER (WHERE vulnerable) AS vulnerables
FROM mother.vial_usuarios
WHERE zona = 'todas'
GROUP BY anio
ORDER BY anio
```

En {usuarios_ultimo[0]?.anio}, {formatNumber(vulnerables[vulnerables.length - 1]?.vulnerables, 0)} dos falecidos ({formatNumber(vulnerables[vulnerables.length - 1]?.vulnerables_pct, 0)} %) eran peóns, ciclistas, usuarios de patinete ou motoristas: os que non teñen unha carrozaría que os protexa. En 1993 eran o {formatNumber(vulnerables[0]?.vulnerables_pct, 0)} %.

<BarChart
    data={etiquetar(usuarios_ultimo, 'usuario_texto', (d) => USUARIO[d.usuario])}
    x=usuario_texto
    y=fallecidos
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Falecidos por tipo de usuario, {usuarios_ultimo[0]?.anio}"
/>

```sql usuarios_serie
SELECT anio, usuario, usuario_orden, fallecidos
FROM mother.vial_usuarios
WHERE zona = 'todas' AND fallecidos IS NOT NULL
ORDER BY anio, usuario_orden
```

<BarChart
    data={etiquetar(usuarios_serie, 'usuario_texto', (d) => USUARIO[d.usuario])}
    x=anio
    y=fallecidos
    series=usuario_texto
    seriesOrder={Object.values(USUARIO)}
    type=stacked
    xFmt="0"
    yFmt=num0
    title="Falecidos por tipo de usuario desde 1993"
/>

<LineChart
    data={vulnerables}
    x=anio
    y=vulnerables_pct
    xFmt="0"
    yFmt=num0
    colorPalette={['#7c3aed']}
    title="Peóns, ciclistas, patinetes e motoristas: % dos falecidos"
/>

<p class="text-xs text-gray-500">Condutores e pasaxeiros de cada vehículo, e peóns. Os patinetes eléctricos e outros vehículos de mobilidade persoal (VMP) cóntanse á parte desde 2020; antes ían en «Outros».</p>

### En moto, por cada km percorrido

```sql riesgo
SELECT anio, vehiculo, fallecidos, mio_vehkm, fallecidos_por_1000m_vehkm, riesgo_relativo_turismo
FROM mother.vial_riesgo_vehiculo
ORDER BY anio, vehiculo
```

```sql riesgo_ultimo
SELECT anio, max(riesgo_relativo_turismo) AS veces,
    max(fallecidos_por_1000m_vehkm) FILTER (WHERE vehiculo = 'moto') AS moto,
    max(fallecidos_por_1000m_vehkm) FILTER (WHERE vehiculo = 'turismo') AS turismo
FROM mother.vial_riesgo_vehiculo
WHERE anio = (SELECT max(anio) FROM mother.vial_riesgo_vehiculo)
GROUP BY anio
```

Por cada 1.000 millóns de km percorridos, en {riesgo_ultimo[0]?.anio} morreron {formatNumber(riesgo_ultimo[0]?.moto, 0)} persoas que ían en moto ou ciclomotor e {formatNumber(riesgo_ultimo[0]?.turismo, 1)} que ían en turismo: o risco por km en moto foi {formatNumber(riesgo_ultimo[0]?.veces, 0)} veces o do coche.

<LineChart
    data={etiquetar(riesgo, 'vehiculo_texto', (d) => VEHICULO[d.vehiculo])}
    x=anio
    y=fallecidos_por_1000m_vehkm
    series=vehiculo_texto
    xFmt="0"
    yFmt=num1
    colorPalette={['#2563eb', '#dc2626']}
    seriesOrder={[VEHICULO.turismo, VEHICULO.moto]}
    title="Falecidos por 1.000 millóns de vehículos-km, en turismo e en moto"
/>

<p class="text-xs text-gray-500">Elaboración propia: condutores e pasaxeiros falecidos (DGT) entre os vehículos-km percorridos en España por cada tipo de vehículo (Eurostat, road_tf_vehmov, estimación do Ministerio de Transportes). Desde 2016: antes os km das motos calculábanse doutra forma. Non hai denominador oficial para peóns, ciclistas nin patinetes.</p>

### Por idade e por sexo

```sql edad
SELECT anio, grupo, grupo_orden, fallecidos, heridos_hospitalizados
FROM mother.vial_edad_sexo
WHERE dimension = 'edad' AND grupo <> 'No especifica'
    AND anio = (SELECT max(anio) FROM mother.vial_edad_sexo)
ORDER BY grupo_orden
```

```sql sexo
SELECT anio,
    sum(fallecidos) FILTER (WHERE grupo = 'Hombres') AS hombres,
    sum(fallecidos) FILTER (WHERE grupo = 'Mujeres') AS mujeres,
    100.0 * sum(fallecidos) FILTER (WHERE grupo = 'Hombres') / sum(fallecidos) AS hombres_pct
FROM mother.vial_edad_sexo
WHERE dimension = 'sexo'
GROUP BY anio
ORDER BY anio
```

```sql edad_europa
SELECT cod_pais, pais, edad, edad_orden, fallecidos_por_millon_hab
FROM mother.vial_europa_edad
WHERE cod_pais IN ('ES', 'EU27_2020') AND sexo = 'Total' AND edad_orden BETWEEN 1 AND 6
    AND anio = (SELECT max(anio) FROM mother.vial_europa_edad WHERE cod_pais = 'ES' AND fallecidos_por_millon_hab IS NOT NULL)
ORDER BY edad_orden, pais
```

```sql edad_max
SELECT arg_max(grupo, fallecidos) AS grupo, max(fallecidos) AS fallecidos FROM ${edad}
```

```sql edad_europa_max
SELECT arg_max(edad, fallecidos_por_millon_hab) AS edad, max(fallecidos_por_millon_hab) AS fallecidos_por_millon_hab
FROM ${edad_europa}
WHERE cod_pais = 'ES'
```

De cada 100 falecidos en {sexo[sexo.length - 1]?.anio}, {formatNumber(sexo[sexo.length - 1]?.hombres_pct, 0)} eran homes. Por idade, o grupo con máis mortos en {edad[0]?.anio} foi o de {edadTexto(edad_max[0]?.grupo)} anos ({formatNumber(edad_max[0]?.fallecidos, 0)}); por habitante de cada idade, segundo Eurostat, o de {edadTexto(edad_europa_max[0]?.edad)} anos ({formatNumber(edad_europa_max[0]?.fallecidos_por_millon_hab, 0)} por millón).

<BarChart
    data={etiquetar(edad, 'grupo_texto', (d) => edadTexto(d.grupo))}
    x=grupo_texto
    y=fallecidos
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Falecidos por grupo de idade, {edad[0]?.anio}"
/>

<BarChart
    data={etiquetar(etiquetar(edad_europa, 'edad_texto', (d) => edadTexto(d.edad)), 'pais_texto', (d) => SERIE[d.cod_pais])}
    x=edad_texto
    y=fallecidos_por_millon_hab
    series=pais_texto
    seriesOrder={[SERIE.ES, SERIE.EU27_2020]}
    type=grouped
    sort=false
    yFmt=num0
    colorPalette={['#dc2626', '#a3a3a3']}
    title="Falecidos por millón de habitantes de cada idade: España e UE-27"
/>

<LineChart
    data={alargar(sexo, ['hombres', 'mujeres'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.hombres, SERIE.mujeres]}
    xFmt="0"
    yFmt=num0
    colorPalette={['#2563eb', '#db2777']}
    title="Falecidos por sexo desde 1993"
/>

<p class="text-xs text-gray-500">Número de falecidos por idade e sexo: DGT. Taxa por idade: Eurostat (tran_sf_roadus), cos seus propios grupos de idade.</p>

## Onde?

```sql zonas
SELECT anio, fallecidos_interurbanas AS interurbanas, fallecidos_urbanas AS urbanas,
    100.0 * fallecidos_urbanas / fallecidos AS urbanas_pct
FROM mother.vial_espana
WHERE fallecidos_urbanas IS NOT NULL
ORDER BY anio
```

A maioría das mortes ocorren fóra das cidades: en {zonas[zonas.length - 1]?.anio}, o {formatNumber(100 - zonas[zonas.length - 1]?.urbanas_pct, 0)} % dos falecidos morreu en vías interurbanas e o {formatNumber(zonas[zonas.length - 1]?.urbanas_pct, 0)} % en vías urbanas.

<BarChart
    data={alargar(zonas, ['interurbanas', 'urbanas'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.interurbanas, SERIE.urbanas]}
    type=stacked
    xFmt="0"
    yFmt=num0
    colorPalette={['#dc2626', '#fca5a5']}
    title="Falecidos en vías interurbanas e urbanas desde 1993"
/>

```sql vias
SELECT tipo_via, tipo_via_orden, sum(accidentes) AS accidentes, sum(fallecidos) AS fallecidos,
    100.0 * sum(fallecidos) / sum(accidentes) AS fallecidos_por_100_accidentes, max(anio) AS anio
FROM mother.vial_tipo_via
WHERE anio = (SELECT max(anio) FROM mother.vial_tipo_via)
GROUP BY tipo_via, tipo_via_orden
ORDER BY tipo_via_orden
```

En {vias[0]?.anio}, nas estradas convencionais morreron {formatNumber(vias.find(d => d.tipo_via === 'convencional')?.fallecidos, 0)} persoas ({formatNumber(vias.find(d => d.tipo_via === 'convencional')?.fallecidos_por_100_accidentes, 1)} por cada 100 accidentes con vítimas); en autoestradas e autovías, {formatNumber(vias.find(d => d.tipo_via === 'autopista')?.fallecidos, 0)} ({formatNumber(vias.find(d => d.tipo_via === 'autopista')?.fallecidos_por_100_accidentes, 1)} por cada 100), e nas rúas, {formatNumber(vias.find(d => d.tipo_via === 'calle')?.fallecidos, 0)} ({formatNumber(vias.find(d => d.tipo_via === 'calle')?.fallecidos_por_100_accidentes, 1)} por cada 100).

<BarChart
    data={etiquetar(vias, 'tipo_via_texto', (d) => TIPO_VIA[d.tipo_via])}
    x=tipo_via_texto
    y=fallecidos
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Falecidos por tipo de vía, {vias[0]?.anio}"
/>

<BarChart
    data={etiquetar(vias, 'tipo_via_texto', (d) => TIPO_VIA[d.tipo_via])}
    x=tipo_via_texto
    y=fallecidos_por_100_accidentes
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#7f1d1d"
    title="Falecidos por cada 100 accidentes con vítimas, segundo o tipo de vía, {vias[0]?.anio}"
/>

<p class="text-xs text-gray-500">Microdatos de accidentes con vítimas da DGT. Estradas convencionais: as dun carril por sentido (ou con carril adicional), sen separación física entre sentidos. Non hai km percorridos por tipo de vía para toda a rede, así que non se pode calcular o risco por km de cada unha.</p>

## Cando?

```sql horas
SELECT hora,
    CASE WHEN dia_semana <= 4 THEN 'laborable' WHEN dia_semana = 5 THEN 'viernes' ELSE 'finde' END AS tipo_dia,
    sum(fallecidos) / count(DISTINCT anio) / 52.18 / (CASE WHEN dia_semana <= 4 THEN 4 WHEN dia_semana = 5 THEN 1 ELSE 2 END) AS fallecidos_dia,
    min(anio) AS desde, max(anio) AS hasta
FROM mother.vial_horario
WHERE anio >= (SELECT max(anio) - 2 FROM mother.vial_horario)
GROUP BY hora, 2, CASE WHEN dia_semana <= 4 THEN 4 WHEN dia_semana = 5 THEN 1 ELSE 2 END
ORDER BY hora
```

```sql dias
SELECT dia_semana, sum(fallecidos) AS fallecidos, sum(accidentes) AS accidentes,
    100.0 * sum(fallecidos) / sum(accidentes) AS fallecidos_por_100_accidentes
FROM mother.vial_horario
WHERE anio >= (SELECT max(anio) - 2 FROM mother.vial_horario)
GROUP BY dia_semana
ORDER BY dia_semana
```

```sql horas_pico
SELECT tipo_dia, arg_max(hora, fallecidos_dia) AS hora
FROM ${horas}
GROUP BY tipo_dia
```

```sql dia_max
SELECT arg_max(dia_semana, fallecidos_por_100_accidentes) AS dia, max(fallecidos_por_100_accidentes) AS letalidad,
    arg_min(dia_semana, fallecidos_por_100_accidentes) AS dia_min, min(fallecidos_por_100_accidentes) AS letalidad_min
FROM ${dias}
```

Nun día de luns a xoves, a hora con máis falecidos é a das {horas_pico.find(d => d.tipo_dia === 'laborable')?.hora}:00; nun sábado ou domingo, a das {horas_pico.find(d => d.tipo_dia === 'finde')?.hora}:00. Os accidentes do {DIA_ART[dia_max[0]?.dia]} son os máis graves ({formatNumber(dia_max[0]?.letalidad, 1)} falecidos por cada 100) e os do {DIA_ART[dia_max[0]?.dia_min]}, os que menos ({formatNumber(dia_max[0]?.letalidad_min, 1)}).

<BarChart
    data={etiquetar(horas, 'tipo_dia_texto', (d) => TIPO_DIA[d.tipo_dia])}
    x=hora
    y=fallecidos_dia
    series=tipo_dia_texto
    type=grouped
    xFmt="0"
    yFmt=num2
    seriesOrder={[TIPO_DIA.laborable, TIPO_DIA.viernes, TIPO_DIA.finde]}
    colorPalette={['#a3a3a3', '#f97316', '#dc2626']}
    title="Falecidos por hora do accidente: media dun día de cada tipo ({horas[0]?.desde}-{horas[0]?.hasta})"
/>

<BarChart
    data={etiquetar(dias, 'dia_texto', (d) => DIA[d.dia_semana])}
    x=dia_texto
    y=fallecidos_por_100_accidentes
    sort=false
    yFmt=num2
    fillColor="#7f1d1d"
    title="Falecidos por cada 100 accidentes, segundo o día da semana ({horas[0]?.desde}-{horas[0]?.hasta})"
/>

<p class="text-xs text-gray-500">Microdatos de accidentes con vítimas da DGT, suma dos tres últimos anos publicados. Media dun día: falecidos desa hora entre o número aproximado de días dese tipo (52,18 semanas ao ano). Hora 0 = das 0:00 ás 0:59.</p>

## Alcohol e drogas

```sql toxicologia
SELECT * FROM mother.vial_toxicologia ORDER BY anio
```

```sql toxicologia_largo
SELECT anio, 'alcohol' AS sustancia, alcohol_pct AS porcentaje FROM mother.vial_toxicologia
UNION ALL
SELECT anio, 'drogas', drogas_pct FROM mother.vial_toxicologia
UNION ALL
SELECT anio, 'psicofarmacos', psicofarmacos_pct FROM mother.vial_toxicologia
ORDER BY anio
```

Dos {formatNumber(toxicologia[toxicologia.length - 1]?.conductores_analizados, 0)} condutores falecidos que analizou o Instituto Nacional de Toxicoloxía en {toxicologia[toxicologia.length - 1]?.anio}, o {formatNumber(toxicologia[toxicologia.length - 1]?.positivos_pct, 1)} % tomara alcohol, drogas ou psicofármacos: o {formatNumber(toxicologia[toxicologia.length - 1]?.alcohol_pct, 1)} % alcohol, o {formatNumber(toxicologia[toxicologia.length - 1]?.drogas_pct, 1)} % drogas e o {formatNumber(toxicologia[toxicologia.length - 1]?.psicofarmacos_pct, 1)} % psicofármacos.

<LineChart
    data={toxicologia}
    x=anio
    y=positivos_pct
    xFmt="0"
    yFmt=num1
    colorPalette={['#7c3aed']}
    title="Condutores falecidos con alcohol, drogas ou psicofármacos no sangue (% dos analizados)"
/>

<BarChart
    data={etiquetar(toxicologia_largo, 'sustancia_texto', (d) => SUSTANCIA[d.sustancia])}
    x=anio
    y=porcentaje
    series=sustancia_texto
    type=grouped
    xFmt="0"
    yFmt=num1
    seriesOrder={[SUSTANCIA.alcohol, SUSTANCIA.drogas, SUSTANCIA.psicofarmacos]}
    colorPalette={['#dc2626', '#7c3aed', '#2563eb']}
    title="Condutores falecidos positivos a cada substancia (% dos analizados)"
/>

<p class="text-xs text-gray-500">Memorias «Hallazgos toxicológicos en víctimas mortales de accidentes de tráfico» do Instituto Nacional de Toxicoloxía e Ciencias Forenses. Un condutor con alcohol e cocaína conta nas dúas barras. Ata 2021 contábase o alcohol desde 0,3 g/l no sangue; desde 2022, desde 0,1 g/l, así que o salto de 2022 é en parte polo cambio de criterio. Non se analizan todos os condutores falecidos: Cataluña e o País Vasco teñen os seus propios servizos. De 2016 a 2019 a porcentaxe sobre o total calcúlase a partir do que publica a memoria. A DGT non publica en táboas descargables o uso do cinto ou o casco nin a velocidade dos falecidos.</p>

## Por comunidade e provincia

```sql provincias_mapa
SELECT cod AS cod_prov, nombre AS provincia, anio, fallecidos, fallecidos_por_millon_hab,
    fallecidos_por_millon_hab_3_anios, heridos_hospitalizados_por_100k_hab
FROM mother.vial_provincias
WHERE nivel = 'provincia' AND anio = (SELECT max(anio) FROM mother.vial_provincias)
```

```sql ccaa
SELECT cod AS cod_ccaa, nombre AS comunidad, anio, fallecidos, fallecidos_por_millon_hab,
    fallecidos_por_millon_hab_3_anios, heridos_hospitalizados_por_100k_hab
FROM mother.vial_provincias
WHERE nivel = 'ccaa' AND anio = (SELECT max(anio) FROM mother.vial_provincias)
ORDER BY fallecidos_por_millon_hab_3_anios DESC
```

<MapaEspana
    data={provincias_mapa}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="fallecidos_por_millon_hab_3_anios"
    valueFmt="num0"
    colorPalette={['#fef2f2', '#f87171', '#7f1d1d']}
    height={460}
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'fallecidos_por_millon_hab_3_anios', title: 'Falecidos por millón de hab. (3 anos)', fmt: 'num0'},
        {id: 'fallecidos_por_millon_hab', title: 'Por millón de hab. (último ano)', fmt: 'num0'},
        {id: 'fallecidos', title: 'Falecidos (último ano)', fmt: 'num0'},
        {id: 'heridos_hospitalizados_por_100k_hab', title: 'Feridos hospitalizados por 100.000 hab.', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Falecidos por millón de habitantes nos tres últimos anos ({provincias_mapa[0]?.anio - 2}-{provincias_mapa[0]?.anio}), segundo a provincia do accidente (non a de residencia). As provincias con moitas estradas e pouca poboación, e as de paso, saen máis altas: alí morre tamén xente doutras provincias.</p>

<BarChart
    data={ccaa}
    x=comunidad
    y=fallecidos_por_millon_hab_3_anios
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Falecidos por millón de habitantes por comunidade autónoma ({ccaa[0]?.anio - 2}-{ccaa[0]?.anio})"
/>

```sql ccaa_serie
SELECT anio, nombre AS comunidad, fallecidos_por_millon_hab_3_anios
FROM mother.vial_provincias
WHERE nivel = 'ccaa' AND fallecidos_por_millon_hab_3_anios IS NOT NULL AND cod NOT IN ('18', '19')
ORDER BY anio, comunidad
```

<LineChart
    data={ccaa_serie}
    x=anio
    y=fallecidos_por_millon_hab_3_anios
    series=comunidad
    xFmt="0"
    yFmt=num0
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Falecidos por millón de habitantes por comunidade (media de tres anos)"
/>

```sql provincias_tabla
SELECT provincia, fallecidos, fallecidos_por_millon_hab, fallecidos_por_millon_hab_3_anios, heridos_hospitalizados_por_100k_hab
FROM ${provincias_mapa}
ORDER BY fallecidos_por_millon_hab_3_anios DESC
```

<DataTable data={provincias_tabla} rows=10 search=true>
    <Column id=provincia title="Provincia" />
    <Column id=fallecidos title="Falecidos" fmt=num0 />
    <Column id=fallecidos_por_millon_hab title="Por millón de hab." fmt=num0 />
    <Column id=fallecidos_por_millon_hab_3_anios title="Por millón (3 anos)" fmt=num0 contentType=bar barColor="#fecaca" />
    <Column id=heridos_hospitalizados_por_100k_hab title="Hospitalizados por 100.000 hab." fmt=num0 />
</DataTable>

<p class="text-xs text-gray-500">Ceuta e Melilla, con poucos accidentes e pouca estrada, quedan fóra da serie de comunidades. Poboación: padrón do INE (desde 1996).</p>

## España en Europa

```sql comparativa_internacional
SELECT * FROM mother.internacional_ultimo
WHERE indicador_id = 'muertes_trafico'
```

{#if Array.from(comparativa_internacional ?? []).length > 0}

<Comparativa data={comparativa_internacional} decimales={1} />

{/if}

```sql europa_mapa
SELECT cod_pais, pais, anio, fallecidos_por_millon_hab AS valor
FROM mother.vial_europa
WHERE cod_pais <> 'EU27_2020' AND fallecidos_por_millon_hab IS NOT NULL
    AND anio = (SELECT max(anio) FROM mother.vial_europa WHERE cod_pais = 'ES' AND fallecidos_por_millon_hab IS NOT NULL)
```

<MapaMundo data={europa_mapa} vista="europa" decimales={0} unidad="falecidos por millón de hab." sentido="negativo" title="Falecidos en accidentes de tráfico por millón de habitantes, {europa_mapa[0]?.anio}" height={520} />

```sql europa_serie
SELECT anio, pais, fallecidos_por_millon_hab
FROM mother.vial_europa
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND fallecidos_por_millon_hab IS NOT NULL
ORDER BY anio, pais
```

<LineChart
    data={europa_serie}
    x=anio
    y=fallecidos_por_millon_hab
    series=pais
    xFmt="0"
    yFmt=num0
    title="Falecidos por millón de habitantes desde 2000"
/>

```sql objetivo
SELECT cod_pais, pais, anio, fallecidos, objetivo_2030, variacion_desde_2019_pct
FROM mother.vial_europa
WHERE anio = (SELECT max(anio) FROM mother.vial_europa WHERE cod_pais = 'ES' AND fallecidos IS NOT NULL)
    AND variacion_desde_2019_pct IS NOT NULL
    AND cod_pais IN ('EU27_2020','AT','BE','BG','CY','CZ','DE','DK','EE','GR','ES','FI','FR','HR','HU','IE','IT','LT','LU','LV','MT','NL','PL','PT','RO','SE','SI','SK')
ORDER BY variacion_desde_2019_pct
```

```sql objetivo_es
SELECT * FROM ${objetivo} WHERE cod_pais = 'ES'
```

A Unión Europea propúxose reducir á metade os mortos na estrada entre 2019 e 2030. En {objetivo_es[0]?.anio} España tivo {formatNumber(objetivo_es[0]?.fallecidos, 0)} falecidos segundo Eurostat, un {formatNumber(Math.abs(objetivo_es[0]?.variacion_desde_2019_pct), 1)} % {objetivo_es[0]?.variacion_desde_2019_pct > 0 ? 'máis' : 'menos'} ca en 2019; o obxectivo para 2030 é {formatNumber(objetivo_es[0]?.objetivo_2030, 0)}. No conxunto da UE-27 a variación foi do {formatNumber(objetivo.find(d => d.cod_pais === 'EU27_2020')?.variacion_desde_2019_pct, 1)} %.

<BarChart
    data={objetivo}
    x=pais
    y=variacion_desde_2019_pct
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#2563eb"
    title="Variación dos falecidos desde 2019, en % (obxectivo para 2030: −50 %), {objetivo[0]?.anio}"
/>

```sql distancia
SELECT anio, pais, fallecidos_por_1000m_vehkm
FROM mother.vial_riesgo_distancia
WHERE cod_pais IN ('ES', 'DE', 'FR', 'GB', 'SE', 'US') AND anio >= 2000
ORDER BY anio, pais
```

<LineChart
    data={distancia}
    x=anio
    y=fallecidos_por_1000m_vehkm
    series=pais
    xFmt="0"
    yFmt=num1
    title="Falecidos por 1.000 millóns de vehículos-km: España, outros países e Estados Unidos"
/>

<p class="text-xs text-gray-500">Eurostat (sdg_11_40, a partir da base de datos CARE da Comisión Europea) para os países europeos; OCDE / Foro Internacional do Transporte para o risco por km percorrido, que cada país estima á súa maneira. Italia e Portugal non publican vehículos-km na OCDE.</p>

---

## Fontes e notas

- **Falecidos, feridos e accidentes desde 1993: [DGT, series históricas do Anuario estatístico de accidentes](https://www.dgt.es/menusecundario/dgt-en-cifras/dgt-en-cifras-resultados/dgt-en-cifras-detalle/Series-historicas-de-accidentes-con-victimas-fallecidos-30-dias-heridos-hospitalizados-y-heridos-no-hospitalizados-2024/)** (por provincia, tipo de usuario, idade, sexo e zona; parque de vehículos). Falecidos a 30 días; ata 2010, estimados pola DGT con factores correctores. Os datos de Cataluña e o País Vasco achéganos os seus servizos de tráfico.
- **Tipo de vía, día e hora: [DGT, microdatos de accidentes con vítimas](https://www.dgt.es/menusecundario/dgt-en-cifras/dgt-en-cifras-resultados/dgt-en-cifras-detalle/Ficheros-de-microdatos-de-accidentes-con-victimas-2024/)** (unha fila por accidente, desde 2016), agregados por SpainFacts.
- **Falecidos de 1970 a 1992 e risco por km: [OCDE / Foro Internacional do Transporte](https://data-explorer.oecd.org/)** (Annual road fatalities e Transport safety indicators).
- **Alcohol e drogas: [Instituto Nacional de Toxicoloxía e Ciencias Forenses](https://www.mjusticia.gob.es/es/institucional/organismos/instituto-nacional/documentacion/memorias)**, memorias anuais «Hallazgos toxicológicos en víctimas mortales de accidentes de tráfico».
- **Europa: [Eurostat](https://ec.europa.eu/eurostat/databrowser/view/sdg_11_40/default/table)** (sdg_11_40, tran_sf_roadus e road_tf_vehmov). Obxectivo de 2030: [Marco da UE de seguridade viaria 2021-2030](https://transport.ec.europa.eu/transport-themes/road-safety_es).
- **Poboación: padrón continuo do INE** (desde 1996) e Eurostat (antes).
- Elaboración propia: vidas aforradas fronte a 2003 e risco por km en moto e en turismo ([método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/vial.md)). As mortes por tráfico segundo os certificados de defunción do INE (residentes, sen prazo de 30 días) están en [Saúde](/gl/sociedad/salud).

<LastRefreshed prefix="Datos actualizados" />
