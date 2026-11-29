---
title: Seguretat viària
description: "Morts i ferits en accidents de trànsit a Espanya des de 1970: per habitant, per vehicle i per quilòmetre recorregut; qui mor (vianants, motoristes, ciclistes, conductors), en quines vies i a quines hores, alcohol i drogues en els conductors morts, províncies i comunitats, i comparació amb Europa i l’objectiu de 2030."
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
    const TIPO_DIA = { laborable: 'De dilluns a dijous', viernes: 'Divendres', finde: 'Dissabte i diumenge' };
    const VEHICULO = { turismo: 'Turismes', moto: 'Motos i ciclomotors' };
    const SUSTANCIA = { alcohol: 'Alcohol', drogas: 'Drogues', psicofarmacos: 'Psicofàrmacs' };
    const COMPUTO = { '24 horas': 'En les primeres 24 hores', '30 días': 'En els 30 dies següents' };
    const USUARIO = {
        peaton: 'Vianants', bicicleta: 'Bicicletes', vmp: 'Patinets i altres VMP', ciclomotor: 'Ciclomotors',
        motocicleta: 'Motocicletes', turismo: 'Turismes', furgoneta: 'Furgonetes i camions lleugers',
        camion: 'Camions de més de 3.500 kg', autobus: 'Autobusos', otro: 'Altres'
    };
    const DIA = { 1: 'Dilluns', 2: 'Dimarts', 3: 'Dimecres', 4: 'Dijous', 5: 'Divendres', 6: 'Dissabte', 7: 'Diumenge' };
    const DIA_ART = { 1: 'dilluns', 2: 'dimarts', 3: 'dimecres', 4: 'dijous', 5: 'divendres', 6: 'dissabte', 7: 'diumenge' };
    const SERIE = {
        por_habitante: 'Per habitant', por_vehiculo: 'Per vehicle', por_km: 'Per km recorregut',
        fallecidos_esperados_tasa_2003: 'Amb la taxa de 2003', fallecidos: 'Registrats',
        interurbanas: 'Vies interurbanes', urbanas: 'Vies urbanes', hombres: 'Homes', mujeres: 'Dones',
        ES: 'Espanya', EU27_2020: 'UE-27'
    };
    const TIPO_VIA = {
        autopista: 'Autopistes i autovies', convencional: 'Carreteres convencionals',
        enlace: 'Rams d’enllaç i vies de servei', calle: 'Carrers', ciclista: 'Vies i senders ciclistes',
        otra: 'Altres (camins, recintes...)'
    };
    // Grupos de edad tal como salen del SQL: la clave es el texto del SQL
    const EDAD = {
        '0 a 14': '0 a 14', '15 a 24': '15 a 24', '25 a 34': '25 a 34', '35 a 44': '35 a 44', '45 a 54': '45 a 54',
        '55 a 64': '55 a 64', '65 y más': '65 i més', 'Menos de 15': 'Menys de 15', '15 a 17': '15 a 17',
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

# 🚦 Seguretat viària: accidents de trànsit

L’any {ultimo[0]?.anio} van morir {formatNumber(ultimo[0]?.fallecidos, 0)} persones a les carreteres i els carrers d’Espanya, comptant les que van morir en els 30 dies posteriors a l’accident: {formatNumber(ultimo[0]?.fallecidos_por_millon_hab, 0)} per cada milió d’habitants. L’any {ultimo[0]?.anio_max} en van ser {formatNumber(ultimo[0]?.fallecidos_max, 0)} comptant només les primeres 24 hores. Aquesta pàgina explica quants moren i quants acaben a l’hospital, qui són, on i quan passa, quin paper tenen l’alcohol i les drogues, i com està Espanya davant d’Europa.

<Grid cols=4>
    <KpiCard
        title="Morts en accidents de trànsit"
        value={ultimo[0]?.fallecidos_por_millon_hab}
        formattedValue="{formatNumber(ultimo[0]?.fallecidos_por_millon_hab, 1)} per milió d’hab."
        period="{formatNumber(ultimo[0]?.fallecidos, 0)} morts a 30 dies el {ultimo[0]?.anio} ({formatNumber(ultimo[0]?.variacion_pct, 1)} % respecte a l’any anterior)"
        direction="positive-down"
        source="DGT"
        sparklineData={serie_30d.map(d => ({...d, y: d.fallecidos_por_millon_hab}))}
    />
    <KpiCard
        title="Ferits hospitalitzats"
        value={ultimo[0]?.heridos_hospitalizados_por_100k_hab}
        formattedValue="{formatNumber(ultimo[0]?.heridos_hospitalizados_por_100k_hab, 1)} per 100.000 hab."
        period="{formatNumber(ultimo[0]?.heridos_hospitalizados, 0)} ferits ingressats més de 24 hores el {ultimo[0]?.anio}"
        direction="positive-down"
        source="DGT"
        sparklineData={serie_30d.map(d => ({...d, y: d.heridos_hospitalizados_por_100k_hab}))}
    />
    <KpiCard
        title="Davant de la UE"
        value={ue_ultimo[0]?.espana}
        formattedValue="{formatNumber(ue_ultimo[0]?.espana, 0)} davant de {formatNumber(ue_ultimo[0]?.ue, 0)}"
        period="morts per milió d’hab. a Espanya i a la UE-27 el {ue_ultimo[0]?.anio}; posició {ue_ultimo[0]?.puesto} de 27 (1 = menys morts)"
        direction="positive-down"
        source="Eurostat"
    />
    <KpiCard
        title="Vides estalviades respecte a 2003"
        value={ultimo[0]?.vidas_ahorradas_total}
        formattedValue={formatNumber(ultimo[0]?.vidas_ahorradas_total, 0)}
        period="morts de menys entre {ultimo[0]?.vidas_desde} i {ultimo[0]?.anio} que si el risc per habitant hagués seguit com el 2003 · elaboració pròpia"
        direction="positive-up"
        source="DGT i INE"
        sparklineData={espana.filter(d => d.vidas_ahorradas_2003 != null).map(d => ({...d, y: d.vidas_ahorradas_2003}))}
    />
</Grid>

## Quants moren cada any?

<LineChart
    data={espana}
    x=anio
    y=fallecidos_por_millon_hab
    xFmt="0"
    yFmt=num0
    colorPalette={['#dc2626']}
    title="Morts en accidents de trànsit per milió d’habitants des de 1970"
/>

<p class="text-xs text-gray-500">Fins al 1992 només es comptaven els morts en les primeres 24 hores (OCDE / Fòrum Internacional del Transport, amb dades de la DGT); des del 1993, els que moren en els 30 dies següents. La DGT estima que a 30 dies els morts dels anys 80 serien un 30 % més (el 1989, uns 9.344). Població: padró de l’INE des del 1996, Eurostat abans.</p>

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
    title="Morts (nombre total), segons el termini del còmput"
/>

Algunes dates de context, sense que es pugui atribuir la baixada a una sola: el permís de conduir per punts va entrar en vigor l’1 de juliol de 2006; la reforma del Codi Penal que va convertir en delicte conduir a més de 60 km/h per sobre del límit a la ciutat o 80 a la carretera, o amb més d’1,2 g/l d’alcohol a la sang, el 2 de desembre de 2007; el límit de 90 km/h a totes les carreteres convencionals, el 29 de gener de 2019; i el de 30 km/h als carrers d’un carril per sentit, l’11 de maig de 2021. El 2020 el confinament va reduir el trànsit.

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
    title="Ferits hospitalitzats per 100.000 habitants des de 1993"
/>

<p class="text-xs text-gray-500">Ferits hospitalitzats: ingressats més de 24 hores (fins al 2013, «ferits greus»). Els ferits lleus registrats han pujat en lloc de baixar ({formatNumber(ultimo[0]?.heridos_no_hospitalizados, 0)} el {ultimo[0]?.anio}), en part perquè es registren més que abans.</p>

## Per habitant, per vehicle i per quilòmetre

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

Els morts han baixat molt més de pressa del que creixien la població, els vehicles i els quilòmetres recorreguts. El {tasas_ultimo[0]?.anio} van morir {formatNumber(tasas_ultimo[0]?.fallecidos_por_100k_vehiculos, 1)} persones per cada 100.000 vehicles del parc i {formatNumber(tasas_ultimo[0]?.fallecidos_por_1000m_vehkm, 1)} per cada 1.000 milions de km recorreguts pels vehicles.

<LineChart
    data={alargar(tasas, ['por_habitante', 'por_vehiculo', 'por_km'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.por_habitante, SERIE.por_vehiculo, SERIE.por_km]}
    yFmt=num0
    xFmt="0"
    colorPalette={['#dc2626', '#2563eb', '#16a34a']}
    title="Risc de morir a la carretera: per habitant, per vehicle i per km recorregut (1995 = 100)"
/>

<p class="text-xs text-gray-500">Per habitant: padró de l’INE. Per vehicle: parc de la DGT. Per km: morts per 1.000 milions de vehicles-km segons l’OCDE / Fòrum Internacional del Transport, que fa servir els vehicles-km que estima el Ministeri de Transports.</p>

## Vides estalviades respecte a 2003

```sql vidas
SELECT anio, fallecidos, fallecidos_esperados_tasa_2003, vidas_ahorradas_2003
FROM mother.vial_espana
WHERE anio >= 2003
ORDER BY anio
```

Si cada any hagués mort la mateixa proporció d’habitants que el 2003, entre {ultimo[0]?.vidas_desde} i {ultimo[0]?.anio} haurien mort {formatNumber(ultimo[0]?.vidas_ahorradas_total, 0)} persones més de les que van morir. El {ultimo[0]?.anio}, amb la taxa de 2003, haurien mort {formatNumber(ultimo[0]?.fallecidos_esperados_tasa_2003, 0)} persones; en van morir {formatNumber(ultimo[0]?.fallecidos, 0)}.

<LineChart
    data={alargar(vidas, ['fallecidos_esperados_tasa_2003', 'fallecidos'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.fallecidos_esperados_tasa_2003, SERIE.fallecidos]}
    xFmt="0"
    yFmt=num0
    colorPalette={['#a3a3a3', '#dc2626']}
    title="Morts registrats i els que hi hauria hagut amb la taxa per habitant de 2003"
/>

<p class="text-xs text-gray-500">Elaboració pròpia a partir de la DGT i el padró de l’INE. No és un efecte causal de cap mesura: recull alhora cotxes més segurs, autovies, més controls, millor atenció sanitària, crisis econòmiques i la pandèmia. Mètode i limitacions a <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/vial.md">docs/elaboracion-propia/vial.md</a>.</p>

## Qui mor?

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

El {usuarios_ultimo[0]?.anio}, {formatNumber(vulnerables[vulnerables.length - 1]?.vulnerables, 0)} dels morts ({formatNumber(vulnerables[vulnerables.length - 1]?.vulnerables_pct, 0)} %) eren vianants, ciclistes, usuaris de patinet o motoristes: els que no tenen una carrosseria que els protegeixi. El 1993 eren el {formatNumber(vulnerables[0]?.vulnerables_pct, 0)} %.

<BarChart
    data={etiquetar(usuarios_ultimo, 'usuario_texto', (d) => USUARIO[d.usuario])}
    x=usuario_texto
    y=fallecidos
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Morts per tipus d’usuari, {usuarios_ultimo[0]?.anio}"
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
    title="Morts per tipus d’usuari des de 1993"
/>

<LineChart
    data={vulnerables}
    x=anio
    y=vulnerables_pct
    xFmt="0"
    yFmt=num0
    colorPalette={['#7c3aed']}
    title="Vianants, ciclistes, patinets i motoristes: % dels morts"
/>

<p class="text-xs text-gray-500">Conductors i passatgers de cada vehicle, i vianants. Els patinets elèctrics i altres vehicles de mobilitat personal (VMP) es compten a part des del 2020; abans anaven a «Altres».</p>

### En moto, per cada km recorregut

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

Per cada 1.000 milions de km recorreguts, el {riesgo_ultimo[0]?.anio} van morir {formatNumber(riesgo_ultimo[0]?.moto, 0)} persones que anaven en moto o ciclomotor i {formatNumber(riesgo_ultimo[0]?.turismo, 1)} que anaven en turisme: el risc per km en moto va ser {formatNumber(riesgo_ultimo[0]?.veces, 0)} vegades el del cotxe.

<LineChart
    data={etiquetar(riesgo, 'vehiculo_texto', (d) => VEHICULO[d.vehiculo])}
    x=anio
    y=fallecidos_por_1000m_vehkm
    series=vehiculo_texto
    xFmt="0"
    yFmt=num1
    colorPalette={['#2563eb', '#dc2626']}
    seriesOrder={[VEHICULO.turismo, VEHICULO.moto]}
    title="Morts per 1.000 milions de vehicles-km, en turisme i en moto"
/>

<p class="text-xs text-gray-500">Elaboració pròpia: conductors i passatgers morts (DGT) entre els vehicles-km recorreguts a Espanya per cada tipus de vehicle (Eurostat, road_tf_vehmov, estimació del Ministeri de Transports). Des del 2016: abans els km de les motos es calculaven d’una altra manera. No hi ha denominador oficial per a vianants, ciclistes ni patinets.</p>

### Per edat i per sexe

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

De cada 100 morts el {sexo[sexo.length - 1]?.anio}, {formatNumber(sexo[sexo.length - 1]?.hombres_pct, 0)} eren homes. Per edat, el grup amb més morts el {edad[0]?.anio} va ser el de {edadTexto(edad_max[0]?.grupo)} anys ({formatNumber(edad_max[0]?.fallecidos, 0)}); per habitant de cada edat, segons Eurostat, el de {edadTexto(edad_europa_max[0]?.edad)} anys ({formatNumber(edad_europa_max[0]?.fallecidos_por_millon_hab, 0)} per milió).

<BarChart
    data={etiquetar(edad, 'grupo_texto', (d) => edadTexto(d.grupo))}
    x=grupo_texto
    y=fallecidos
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Morts per grup d’edat, {edad[0]?.anio}"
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
    title="Morts per milió d’habitants de cada edat: Espanya i UE-27"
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
    title="Morts per sexe des de 1993"
/>

<p class="text-xs text-gray-500">Nombre de morts per edat i sexe: DGT. Taxa per edat: Eurostat (tran_sf_roadus), amb els seus propis grups d’edat.</p>

## On?

```sql zonas
SELECT anio, fallecidos_interurbanas AS interurbanas, fallecidos_urbanas AS urbanas,
    100.0 * fallecidos_urbanas / fallecidos AS urbanas_pct
FROM mother.vial_espana
WHERE fallecidos_urbanas IS NOT NULL
ORDER BY anio
```

La majoria de les morts es produeixen fora de les ciutats: el {zonas[zonas.length - 1]?.anio}, el {formatNumber(100 - zonas[zonas.length - 1]?.urbanas_pct, 0)} % dels morts va morir en vies interurbanes i el {formatNumber(zonas[zonas.length - 1]?.urbanas_pct, 0)} % en vies urbanes.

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
    title="Morts en vies interurbanes i urbanes des de 1993"
/>

```sql vias
SELECT tipo_via, tipo_via_orden, sum(accidentes) AS accidentes, sum(fallecidos) AS fallecidos,
    100.0 * sum(fallecidos) / sum(accidentes) AS fallecidos_por_100_accidentes, max(anio) AS anio
FROM mother.vial_tipo_via
WHERE anio = (SELECT max(anio) FROM mother.vial_tipo_via)
GROUP BY tipo_via, tipo_via_orden
ORDER BY tipo_via_orden
```

El {vias[0]?.anio}, a les carreteres convencionals van morir {formatNumber(vias.find(d => d.tipo_via === 'convencional')?.fallecidos, 0)} persones ({formatNumber(vias.find(d => d.tipo_via === 'convencional')?.fallecidos_por_100_accidentes, 1)} per cada 100 accidents amb víctimes); a autopistes i autovies, {formatNumber(vias.find(d => d.tipo_via === 'autopista')?.fallecidos, 0)} ({formatNumber(vias.find(d => d.tipo_via === 'autopista')?.fallecidos_por_100_accidentes, 1)} per cada 100), i als carrers, {formatNumber(vias.find(d => d.tipo_via === 'calle')?.fallecidos, 0)} ({formatNumber(vias.find(d => d.tipo_via === 'calle')?.fallecidos_por_100_accidentes, 1)} per cada 100).

<BarChart
    data={etiquetar(vias, 'tipo_via_texto', (d) => TIPO_VIA[d.tipo_via])}
    x=tipo_via_texto
    y=fallecidos
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Morts per tipus de via, {vias[0]?.anio}"
/>

<BarChart
    data={etiquetar(vias, 'tipo_via_texto', (d) => TIPO_VIA[d.tipo_via])}
    x=tipo_via_texto
    y=fallecidos_por_100_accidentes
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#7f1d1d"
    title="Morts per cada 100 accidents amb víctimes, segons el tipus de via, {vias[0]?.anio}"
/>

<p class="text-xs text-gray-500">Microdades d’accidents amb víctimes de la DGT. Carreteres convencionals: les d’un carril per sentit (o amb carril addicional), sense separació física entre sentits. No hi ha km recorreguts per tipus de via per a tota la xarxa, així que no es pot calcular el risc per km de cadascuna.</p>

## Quan?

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

En un dia de dilluns a dijous, l’hora amb més morts és la de les {horas_pico.find(d => d.tipo_dia === 'laborable')?.hora}:00; en un dissabte o diumenge, la de les {horas_pico.find(d => d.tipo_dia === 'finde')?.hora}:00. Els accidents del {DIA_ART[dia_max[0]?.dia]} són els més greus ({formatNumber(dia_max[0]?.letalidad, 1)} morts per cada 100) i els del {DIA_ART[dia_max[0]?.dia_min]}, els que menys ({formatNumber(dia_max[0]?.letalidad_min, 1)}).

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
    title="Morts per hora de l’accident: mitjana d’un dia de cada tipus ({horas[0]?.desde}-{horas[0]?.hasta})"
/>

<BarChart
    data={etiquetar(dias, 'dia_texto', (d) => DIA[d.dia_semana])}
    x=dia_texto
    y=fallecidos_por_100_accidentes
    sort=false
    yFmt=num2
    fillColor="#7f1d1d"
    title="Morts per cada 100 accidents, segons el dia de la setmana ({horas[0]?.desde}-{horas[0]?.hasta})"
/>

<p class="text-xs text-gray-500">Microdades d’accidents amb víctimes de la DGT, suma dels tres últims anys publicats. Mitjana d’un dia: morts d’aquella hora entre el nombre aproximat de dies d’aquell tipus (52,18 setmanes l’any). Hora 0 = de les 0:00 a les 0:59.</p>

## Alcohol i drogues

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

Dels {formatNumber(toxicologia[toxicologia.length - 1]?.conductores_analizados, 0)} conductors morts que va analitzar l’Institut Nacional de Toxicologia el {toxicologia[toxicologia.length - 1]?.anio}, el {formatNumber(toxicologia[toxicologia.length - 1]?.positivos_pct, 1)} % havia pres alcohol, drogues o psicofàrmacs: el {formatNumber(toxicologia[toxicologia.length - 1]?.alcohol_pct, 1)} % alcohol, el {formatNumber(toxicologia[toxicologia.length - 1]?.drogas_pct, 1)} % drogues i el {formatNumber(toxicologia[toxicologia.length - 1]?.psicofarmacos_pct, 1)} % psicofàrmacs.

<LineChart
    data={toxicologia}
    x=anio
    y=positivos_pct
    xFmt="0"
    yFmt=num1
    colorPalette={['#7c3aed']}
    title="Conductors morts amb alcohol, drogues o psicofàrmacs a la sang (% dels analitzats)"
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
    title="Conductors morts positius a cada substància (% dels analitzats)"
/>

<p class="text-xs text-gray-500">Memòries «Hallazgos toxicológicos en víctimas mortales de accidentes de tráfico» de l’Institut Nacional de Toxicologia i Ciències Forenses. Un conductor amb alcohol i cocaïna compta a les dues barres. Fins al 2021 es comptava l’alcohol des de 0,3 g/l a la sang; des del 2022, des de 0,1 g/l, així que el salt del 2022 és en part pel canvi de criteri. No s’analitzen tots els conductors morts: Catalunya i el País Basc tenen els seus propis serveis. Del 2016 al 2019 el percentatge sobre el total es calcula a partir del que publica la memòria. La DGT no publica en taules descarregables l’ús del cinturó o el casc ni la velocitat dels morts.</p>

## Per comunitat i província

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
        {id: 'fallecidos_por_millon_hab_3_anios', title: 'Morts per milió d’hab. (3 anys)', fmt: 'num0'},
        {id: 'fallecidos_por_millon_hab', title: 'Per milió d’hab. (últim any)', fmt: 'num0'},
        {id: 'fallecidos', title: 'Morts (últim any)', fmt: 'num0'},
        {id: 'heridos_hospitalizados_por_100k_hab', title: 'Ferits hospitalitzats per 100.000 hab.', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Morts per milió d’habitants en els tres últims anys ({provincias_mapa[0]?.anio - 2}-{provincias_mapa[0]?.anio}), segons la província de l’accident (no la de residència). Les províncies amb moltes carreteres i poca població, i les de pas, surten més altes: allà també hi mor gent d’altres províncies.</p>

<BarChart
    data={ccaa}
    x=comunidad
    y=fallecidos_por_millon_hab_3_anios
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Morts per milió d’habitants per comunitat autònoma ({ccaa[0]?.anio - 2}-{ccaa[0]?.anio})"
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
    title="Morts per milió d’habitants per comunitat (mitjana de tres anys)"
/>

```sql provincias_tabla
SELECT provincia, fallecidos, fallecidos_por_millon_hab, fallecidos_por_millon_hab_3_anios, heridos_hospitalizados_por_100k_hab
FROM ${provincias_mapa}
ORDER BY fallecidos_por_millon_hab_3_anios DESC
```

<DataTable data={provincias_tabla} rows=10 search=true>
    <Column id=provincia title="Província" />
    <Column id=fallecidos title="Morts" fmt=num0 />
    <Column id=fallecidos_por_millon_hab title="Per milió d’hab." fmt=num0 />
    <Column id=fallecidos_por_millon_hab_3_anios title="Per milió (3 anys)" fmt=num0 contentType=bar barColor="#fecaca" />
    <Column id=heridos_hospitalizados_por_100k_hab title="Hospitalitzats per 100.000 hab." fmt=num0 />
</DataTable>

<p class="text-xs text-gray-500">Ceuta i Melilla, amb pocs accidents i poca carretera, queden fora de la sèrie de comunitats. Població: padró de l’INE (des del 1996).</p>

## Espanya a Europa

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

<MapaMundo data={europa_mapa} vista="europa" decimales={0} unidad="morts per milió d’hab." sentido="negativo" title="Morts en accidents de trànsit per milió d’habitants, {europa_mapa[0]?.anio}" height={520} />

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
    title="Morts per milió d’habitants des de 2000"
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

La Unió Europea s’ha proposat reduir a la meitat els morts a la carretera entre 2019 i 2030. El {objetivo_es[0]?.anio} Espanya va tenir {formatNumber(objetivo_es[0]?.fallecidos, 0)} morts segons Eurostat, un {formatNumber(Math.abs(objetivo_es[0]?.variacion_desde_2019_pct), 1)} % {objetivo_es[0]?.variacion_desde_2019_pct > 0 ? 'més' : 'menys'} que el 2019; l’objectiu per al 2030 és {formatNumber(objetivo_es[0]?.objetivo_2030, 0)}. En el conjunt de la UE-27 la variació va ser del {formatNumber(objetivo.find(d => d.cod_pais === 'EU27_2020')?.variacion_desde_2019_pct, 1)} %.

<BarChart
    data={objetivo}
    x=pais
    y=variacion_desde_2019_pct
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#2563eb"
    title="Variació dels morts des de 2019, en % (objectiu per al 2030: −50 %), {objetivo[0]?.anio}"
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
    title="Morts per 1.000 milions de vehicles-km: Espanya, altres països i els Estats Units"
/>

<p class="text-xs text-gray-500">Eurostat (sdg_11_40, a partir de la base de dades CARE de la Comissió Europea) per als països europeus; OCDE / Fòrum Internacional del Transport per al risc per km recorregut, que cada país estima a la seva manera. Itàlia i Portugal no publiquen vehicles-km a l’OCDE.</p>

---

## Fonts i notes

- **Morts, ferits i accidents des de 1993: [DGT, sèries històriques de l’Anuari estadístic d’accidents](https://www.dgt.es/menusecundario/dgt-en-cifras/dgt-en-cifras-resultados/dgt-en-cifras-detalle/Series-historicas-de-accidentes-con-victimas-fallecidos-30-dias-heridos-hospitalizados-y-heridos-no-hospitalizados-2024/)** (per província, tipus d’usuari, edat, sexe i zona; parc de vehicles). Morts a 30 dies; fins al 2010, estimats per la DGT amb factors correctors. Les dades de Catalunya i el País Basc les aporten els seus serveis de trànsit.
- **Tipus de via, dia i hora: [DGT, microdades d’accidents amb víctimes](https://www.dgt.es/menusecundario/dgt-en-cifras/dgt-en-cifras-resultados/dgt-en-cifras-detalle/Ficheros-de-microdatos-de-accidentes-con-victimas-2024/)** (una fila per accident, des de 2016), agregades per SpainFacts.
- **Morts de 1970 a 1992 i risc per km: [OCDE / Fòrum Internacional del Transport](https://data-explorer.oecd.org/)** (Annual road fatalities i Transport safety indicators).
- **Alcohol i drogues: [Institut Nacional de Toxicologia i Ciències Forenses](https://www.mjusticia.gob.es/es/institucional/organismos/instituto-nacional/documentacion/memorias)**, memòries anuals «Hallazgos toxicológicos en víctimas mortales de accidentes de tráfico».
- **Europa: [Eurostat](https://ec.europa.eu/eurostat/databrowser/view/sdg_11_40/default/table)** (sdg_11_40, tran_sf_roadus i road_tf_vehmov). Objectiu de 2030: [Marc de la UE de seguretat viària 2021-2030](https://transport.ec.europa.eu/transport-themes/road-safety_es).
- **Població: padró continu de l’INE** (des del 1996) i Eurostat (abans).
- Elaboració pròpia: vides estalviades respecte a 2003 i risc per km en moto i en turisme ([mètode](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/vial.md)). Les morts per trànsit segons els certificats de defunció de l’INE (residents, sense termini de 30 dies) són a [Salut](/ca/sociedad/salud).

<LastRefreshed prefix="Dades actualitzades" />
