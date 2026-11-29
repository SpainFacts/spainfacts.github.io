---
title: Seguridad vial
description: "Muertos y heridos en accidentes de tráfico en España desde 1970: por habitante, por vehículo y por kilómetro recorrido; quién muere (peatones, motoristas, ciclistas, conductores), en qué vías y a qué horas, alcohol y drogas en los conductores fallecidos, provincias y comunidades, y comparación con Europa y el objetivo de 2030."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import MapaMundo from '../../../../../../src/lib/components/MapaMundo.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import Comparativa from '../../../../../../src/lib/components/Comparativa.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';

    // Etiquetas visibles: aquí y no en el SQL, que es idéntico en todas las traducciones
    const TIPO_DIA = { laborable: 'De lunes a jueves', viernes: 'Viernes', finde: 'Sábado y domingo' };
    const VEHICULO = { turismo: 'Turismos', moto: 'Motos y ciclomotores' };
    const SUSTANCIA = { alcohol: 'Alcohol', drogas: 'Drogas', psicofarmacos: 'Psicofármacos' };
    const COMPUTO = { '24 horas': 'En las primeras 24 horas', '30 días': 'En los 30 días siguientes' };
    const USUARIO = {
        peaton: 'Peatones', bicicleta: 'Bicicletas', vmp: 'Patinetes y otros VMP', ciclomotor: 'Ciclomotores',
        motocicleta: 'Motocicletas', turismo: 'Turismos', furgoneta: 'Furgonetas y camiones ligeros',
        camion: 'Camiones de más de 3.500 kg', autobus: 'Autobuses', otro: 'Otros'
    };
    const DIA = { 1: 'Lunes', 2: 'Martes', 3: 'Miércoles', 4: 'Jueves', 5: 'Viernes', 6: 'Sábado', 7: 'Domingo' };
    const DIA_ART = { 1: 'lunes', 2: 'martes', 3: 'miércoles', 4: 'jueves', 5: 'viernes', 6: 'sábado', 7: 'domingo' };
    const SERIE = {
        por_habitante: 'Por habitante', por_vehiculo: 'Por vehículo', por_km: 'Por km recorrido',
        fallecidos_esperados_tasa_2003: 'Con la tasa de 2003', fallecidos: 'Registrados',
        interurbanas: 'Vías interurbanas', urbanas: 'Vías urbanas', hombres: 'Hombres', mujeres: 'Mujeres',
        ES: 'España', EU27_2020: 'UE-27'
    };
    const TIPO_VIA = {
        autopista: 'Autopistas y autovías', convencional: 'Carreteras convencionales',
        enlace: 'Ramales de enlace y vías de servicio', calle: 'Calles', ciclista: 'Vías y sendas ciclistas',
        otra: 'Otras (caminos, recintos...)'
    };
    // Grupos de edad tal como salen del SQL: la clave es el texto del SQL
    const EDAD = {
        '0 a 14': '0 a 14', '15 a 24': '15 a 24', '25 a 34': '25 a 34', '35 a 44': '35 a 44', '45 a 54': '45 a 54',
        '55 a 64': '55 a 64', '65 y más': '65 y más', 'Menos de 15': 'Menos de 15', '15 a 17': '15 a 17',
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

# 🚦 Seguridad vial: accidentes de tráfico

En {ultimo[0]?.anio} murieron {formatNumber(ultimo[0]?.fallecidos, 0)} personas en las carreteras y calles de España, contando a quienes fallecieron en los 30 días siguientes al accidente: {formatNumber(ultimo[0]?.fallecidos_por_millon_hab, 0)} por cada millón de habitantes. En {ultimo[0]?.anio_max} fueron {formatNumber(ultimo[0]?.fallecidos_max, 0)} contando solo las primeras 24 horas. Esta página cuenta cuántos mueren y cuántos acaban en el hospital, quiénes son, dónde y cuándo ocurre, qué papel tienen el alcohol y las drogas, y cómo está España frente a Europa.

<Grid cols=4>
    <KpiCard
        title="Fallecidos en accidentes de tráfico"
        value={ultimo[0]?.fallecidos_por_millon_hab}
        formattedValue="{formatNumber(ultimo[0]?.fallecidos_por_millon_hab, 1)} por millón de hab."
        period="{formatNumber(ultimo[0]?.fallecidos, 0)} fallecidos a 30 días en {ultimo[0]?.anio} ({formatNumber(ultimo[0]?.variacion_pct, 1)} % frente al año anterior)"
        direction="positive-down"
        source="DGT"
        sparklineData={serie_30d.map(d => ({...d, y: d.fallecidos_por_millon_hab}))}
    />
    <KpiCard
        title="Heridos hospitalizados"
        value={ultimo[0]?.heridos_hospitalizados_por_100k_hab}
        formattedValue="{formatNumber(ultimo[0]?.heridos_hospitalizados_por_100k_hab, 1)} por 100.000 hab."
        period="{formatNumber(ultimo[0]?.heridos_hospitalizados, 0)} heridos ingresados más de 24 horas en {ultimo[0]?.anio}"
        direction="positive-down"
        source="DGT"
        sparklineData={serie_30d.map(d => ({...d, y: d.heridos_hospitalizados_por_100k_hab}))}
    />
    <KpiCard
        title="Frente a la UE"
        value={ue_ultimo[0]?.espana}
        formattedValue="{formatNumber(ue_ultimo[0]?.espana, 0)} frente a {formatNumber(ue_ultimo[0]?.ue, 0)}"
        period="fallecidos por millón de hab. en España y en la UE-27 en {ue_ultimo[0]?.anio}; puesto {ue_ultimo[0]?.puesto} de 27 (1 = menos muertes)"
        direction="positive-down"
        source="Eurostat"
    />
    <KpiCard
        title="Vidas ahorradas frente a 2003"
        value={ultimo[0]?.vidas_ahorradas_total}
        formattedValue={formatNumber(ultimo[0]?.vidas_ahorradas_total, 0)}
        period="fallecidos de menos entre {ultimo[0]?.vidas_desde} y {ultimo[0]?.anio} si el riesgo por habitante hubiera seguido como en 2003 · elaboración propia"
        direction="positive-up"
        source="DGT e INE"
        sparklineData={espana.filter(d => d.vidas_ahorradas_2003 != null).map(d => ({...d, y: d.vidas_ahorradas_2003}))}
    />
</Grid>

## ¿Cuántos mueren cada año?

<LineChart
    data={espana}
    x=anio
    y=fallecidos_por_millon_hab
    xFmt="0"
    yFmt=num0
    colorPalette={['#dc2626']}
    title="Fallecidos en accidentes de tráfico por millón de habitantes desde 1970"
/>

<p class="text-xs text-gray-500">Hasta 1992 solo se contaban los muertos en las primeras 24 horas (OCDE / Foro Internacional del Transporte, con datos de la DGT); desde 1993, los que mueren en los 30 días siguientes. La DGT estima que a 30 días los muertos de los años 80 serían un 30 % más (en 1989, unos 9.344). Población: padrón del INE desde 1996, Eurostat antes.</p>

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
    title="Fallecidos (número total), según el plazo del cómputo"
/>

Algunas fechas de contexto, sin que se pueda atribuir a una sola de ellas la bajada: el permiso de conducir por puntos entró en vigor el 1 de julio de 2006; la reforma del Código Penal que convirtió en delito conducir a más de 60 km/h por encima del límite en ciudad u 80 en carretera, o con más de 1,2 g/l de alcohol en sangre, el 2 de diciembre de 2007; el límite de 90 km/h en todas las carreteras convencionales, el 29 de enero de 2019; y el de 30 km/h en las calles de un carril por sentido, el 11 de mayo de 2021. En 2020 el confinamiento redujo el tráfico.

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
    title="Heridos hospitalizados por 100.000 habitantes desde 1993"
/>

<p class="text-xs text-gray-500">Heridos hospitalizados: ingresados más de 24 horas (hasta 2013, «heridos graves»). Los heridos leves registrados han subido en lugar de bajar ({formatNumber(ultimo[0]?.heridos_no_hospitalizados, 0)} en {ultimo[0]?.anio}), en parte porque se registran más que antes.</p>

## Por habitante, por vehículo y por kilómetro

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

Los muertos han bajado mucho más deprisa de lo que crecían la población, los vehículos y los kilómetros recorridos. En {tasas_ultimo[0]?.anio} murieron {formatNumber(tasas_ultimo[0]?.fallecidos_por_100k_vehiculos, 1)} personas por cada 100.000 vehículos del parque y {formatNumber(tasas_ultimo[0]?.fallecidos_por_1000m_vehkm, 1)} por cada 1.000 millones de km recorridos por los vehículos.

<LineChart
    data={alargar(tasas, ['por_habitante', 'por_vehiculo', 'por_km'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.por_habitante, SERIE.por_vehiculo, SERIE.por_km]}
    yFmt=num0
    xFmt="0"
    colorPalette={['#dc2626', '#2563eb', '#16a34a']}
    title="Riesgo de morir en la carretera: por habitante, por vehículo y por km recorrido (1995 = 100)"
/>

<p class="text-xs text-gray-500">Por habitante: padrón del INE. Por vehículo: parque de la DGT. Por km: fallecidos por 1.000 millones de vehículos-km según la OCDE / Foro Internacional del Transporte, que usa los vehículos-km que estima el Ministerio de Transportes.</p>

## Vidas ahorradas frente a 2003

```sql vidas
SELECT anio, fallecidos, fallecidos_esperados_tasa_2003, vidas_ahorradas_2003
FROM mother.vial_espana
WHERE anio >= 2003
ORDER BY anio
```

Si cada año hubiera muerto la misma proporción de habitantes que en 2003, entre {ultimo[0]?.vidas_desde} y {ultimo[0]?.anio} habrían fallecido {formatNumber(ultimo[0]?.vidas_ahorradas_total, 0)} personas más de las que murieron. En {ultimo[0]?.anio}, con la tasa de 2003, habrían muerto {formatNumber(ultimo[0]?.fallecidos_esperados_tasa_2003, 0)} personas; murieron {formatNumber(ultimo[0]?.fallecidos, 0)}.

<LineChart
    data={alargar(vidas, ['fallecidos_esperados_tasa_2003', 'fallecidos'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.fallecidos_esperados_tasa_2003, SERIE.fallecidos]}
    xFmt="0"
    yFmt=num0
    colorPalette={['#a3a3a3', '#dc2626']}
    title="Fallecidos registrados y los que habría habido con la tasa por habitante de 2003"
/>

<p class="text-xs text-gray-500">Elaboración propia a partir de la DGT y el padrón del INE. No es un efecto causal de ninguna medida: recoge a la vez coches más seguros, autovías, más controles, mejor atención sanitaria, crisis económicas y la pandemia. Método y limitaciones en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/vial.md">docs/elaboracion-propia/vial.md</a>.</p>

## ¿Quién muere?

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

En {usuarios_ultimo[0]?.anio}, {formatNumber(vulnerables[vulnerables.length - 1]?.vulnerables, 0)} de los fallecidos ({formatNumber(vulnerables[vulnerables.length - 1]?.vulnerables_pct, 0)} %) eran peatones, ciclistas, usuarios de patinete o motoristas: los que no tienen una carrocería que los proteja. En 1993 eran el {formatNumber(vulnerables[0]?.vulnerables_pct, 0)} %.

<BarChart
    data={etiquetar(usuarios_ultimo, 'usuario_texto', (d) => USUARIO[d.usuario])}
    x=usuario_texto
    y=fallecidos
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Fallecidos por tipo de usuario, {usuarios_ultimo[0]?.anio}"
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
    title="Fallecidos por tipo de usuario desde 1993"
/>

<LineChart
    data={vulnerables}
    x=anio
    y=vulnerables_pct
    xFmt="0"
    yFmt=num0
    colorPalette={['#7c3aed']}
    title="Peatones, ciclistas, patinetes y motoristas: % de los fallecidos"
/>

<p class="text-xs text-gray-500">Conductores y pasajeros de cada vehículo, y peatones. Los patinetes eléctricos y otros vehículos de movilidad personal (VMP) se cuentan aparte desde 2020; antes iban en «Otros».</p>

### En moto, por cada km recorrido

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

Por cada 1.000 millones de km recorridos, en {riesgo_ultimo[0]?.anio} murieron {formatNumber(riesgo_ultimo[0]?.moto, 0)} personas que iban en moto o ciclomotor y {formatNumber(riesgo_ultimo[0]?.turismo, 1)} que iban en turismo: el riesgo por km en moto fue {formatNumber(riesgo_ultimo[0]?.veces, 0)} veces el del coche.

<LineChart
    data={etiquetar(riesgo, 'vehiculo_texto', (d) => VEHICULO[d.vehiculo])}
    x=anio
    y=fallecidos_por_1000m_vehkm
    series=vehiculo_texto
    xFmt="0"
    yFmt=num1
    colorPalette={['#2563eb', '#dc2626']}
    seriesOrder={[VEHICULO.turismo, VEHICULO.moto]}
    title="Fallecidos por 1.000 millones de vehículos-km, en turismo y en moto"
/>

<p class="text-xs text-gray-500">Elaboración propia: conductores y pasajeros fallecidos (DGT) entre los vehículos-km recorridos en España por cada tipo de vehículo (Eurostat, road_tf_vehmov, estimación del Ministerio de Transportes). Desde 2016: antes los km de las motos se calculaban de otra forma. No hay denominador oficial para peatones, ciclistas ni patinetes.</p>

### Por edad y por sexo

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

De cada 100 fallecidos en {sexo[sexo.length - 1]?.anio}, {formatNumber(sexo[sexo.length - 1]?.hombres_pct, 0)} eran hombres. Por edad, el grupo con más muertos en {edad[0]?.anio} fue el de {edadTexto(edad_max[0]?.grupo)} años ({formatNumber(edad_max[0]?.fallecidos, 0)}); por habitante de cada edad, según Eurostat, el de {edadTexto(edad_europa_max[0]?.edad)} años ({formatNumber(edad_europa_max[0]?.fallecidos_por_millon_hab, 0)} por millón).

<BarChart
    data={etiquetar(edad, 'grupo_texto', (d) => edadTexto(d.grupo))}
    x=grupo_texto
    y=fallecidos
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Fallecidos por grupo de edad, {edad[0]?.anio}"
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
    title="Fallecidos por millón de habitantes de cada edad: España y UE-27"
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
    title="Fallecidos por sexo desde 1993"
/>

<p class="text-xs text-gray-500">Número de fallecidos por edad y sexo: DGT. Tasa por edad: Eurostat (tran_sf_roadus), con sus propios grupos de edad.</p>

## ¿Dónde?

```sql zonas
SELECT anio, fallecidos_interurbanas AS interurbanas, fallecidos_urbanas AS urbanas,
    100.0 * fallecidos_urbanas / fallecidos AS urbanas_pct
FROM mother.vial_espana
WHERE fallecidos_urbanas IS NOT NULL
ORDER BY anio
```

La mayoría de las muertes ocurren fuera de las ciudades: en {zonas[zonas.length - 1]?.anio}, el {formatNumber(100 - zonas[zonas.length - 1]?.urbanas_pct, 0)} % de los fallecidos murió en vías interurbanas y el {formatNumber(zonas[zonas.length - 1]?.urbanas_pct, 0)} % en vías urbanas.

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
    title="Fallecidos en vías interurbanas y urbanas desde 1993"
/>

```sql vias
SELECT tipo_via, tipo_via_orden, sum(accidentes) AS accidentes, sum(fallecidos) AS fallecidos,
    100.0 * sum(fallecidos) / sum(accidentes) AS fallecidos_por_100_accidentes, max(anio) AS anio
FROM mother.vial_tipo_via
WHERE anio = (SELECT max(anio) FROM mother.vial_tipo_via)
GROUP BY tipo_via, tipo_via_orden
ORDER BY tipo_via_orden
```

En {vias[0]?.anio}, en las carreteras convencionales murieron {formatNumber(vias.find(d => d.tipo_via === 'convencional')?.fallecidos, 0)} personas ({formatNumber(vias.find(d => d.tipo_via === 'convencional')?.fallecidos_por_100_accidentes, 1)} por cada 100 accidentes con víctimas); en autopistas y autovías, {formatNumber(vias.find(d => d.tipo_via === 'autopista')?.fallecidos, 0)} ({formatNumber(vias.find(d => d.tipo_via === 'autopista')?.fallecidos_por_100_accidentes, 1)} por cada 100), y en las calles, {formatNumber(vias.find(d => d.tipo_via === 'calle')?.fallecidos, 0)} ({formatNumber(vias.find(d => d.tipo_via === 'calle')?.fallecidos_por_100_accidentes, 1)} por cada 100).

<BarChart
    data={etiquetar(vias, 'tipo_via_texto', (d) => TIPO_VIA[d.tipo_via])}
    x=tipo_via_texto
    y=fallecidos
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Fallecidos por tipo de vía, {vias[0]?.anio}"
/>

<BarChart
    data={etiquetar(vias, 'tipo_via_texto', (d) => TIPO_VIA[d.tipo_via])}
    x=tipo_via_texto
    y=fallecidos_por_100_accidentes
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#7f1d1d"
    title="Fallecidos por cada 100 accidentes con víctimas, según el tipo de vía, {vias[0]?.anio}"
/>

<p class="text-xs text-gray-500">Microdatos de accidentes con víctimas de la DGT. Carreteras convencionales: las de un carril por sentido (o con carril adicional), sin separación física entre sentidos. No hay km recorridos por tipo de vía para toda la red, así que no se puede calcular el riesgo por km de cada una.</p>

## ¿Cuándo?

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

En un día de lunes a jueves, la hora con más fallecidos es la de las {horas_pico.find(d => d.tipo_dia === 'laborable')?.hora}:00; en un sábado o domingo, la de las {horas_pico.find(d => d.tipo_dia === 'finde')?.hora}:00. Los accidentes del {DIA_ART[dia_max[0]?.dia]} son los más graves ({formatNumber(dia_max[0]?.letalidad, 1)} fallecidos por cada 100) y los del {DIA_ART[dia_max[0]?.dia_min]}, los que menos ({formatNumber(dia_max[0]?.letalidad_min, 1)}).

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
    title="Fallecidos por hora del accidente: media de un día de cada tipo ({horas[0]?.desde}-{horas[0]?.hasta})"
/>

<BarChart
    data={etiquetar(dias, 'dia_texto', (d) => DIA[d.dia_semana])}
    x=dia_texto
    y=fallecidos_por_100_accidentes
    sort=false
    yFmt=num2
    fillColor="#7f1d1d"
    title="Fallecidos por cada 100 accidentes, según el día de la semana ({horas[0]?.desde}-{horas[0]?.hasta})"
/>

<p class="text-xs text-gray-500">Microdatos de accidentes con víctimas de la DGT, suma de los tres últimos años publicados. Media de un día: fallecidos de esa hora entre el número aproximado de días de ese tipo (52,18 semanas al año). Hora 0 = de las 0:00 a las 0:59.</p>

## Alcohol y drogas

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

De los {formatNumber(toxicologia[toxicologia.length - 1]?.conductores_analizados, 0)} conductores fallecidos que analizó el Instituto Nacional de Toxicología en {toxicologia[toxicologia.length - 1]?.anio}, el {formatNumber(toxicologia[toxicologia.length - 1]?.positivos_pct, 1)} % había tomado alcohol, drogas o psicofármacos: el {formatNumber(toxicologia[toxicologia.length - 1]?.alcohol_pct, 1)} % alcohol, el {formatNumber(toxicologia[toxicologia.length - 1]?.drogas_pct, 1)} % drogas y el {formatNumber(toxicologia[toxicologia.length - 1]?.psicofarmacos_pct, 1)} % psicofármacos.

<LineChart
    data={toxicologia}
    x=anio
    y=positivos_pct
    xFmt="0"
    yFmt=num1
    colorPalette={['#7c3aed']}
    title="Conductores fallecidos con alcohol, drogas o psicofármacos en sangre (% de los analizados)"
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
    title="Conductores fallecidos positivos a cada sustancia (% de los analizados)"
/>

<p class="text-xs text-gray-500">Memorias «Hallazgos toxicológicos en víctimas mortales de accidentes de tráfico» del Instituto Nacional de Toxicología y Ciencias Forenses. Un conductor con alcohol y cocaína cuenta en las dos barras. Hasta 2021 se contaba el alcohol desde 0,3 g/l en sangre; desde 2022, desde 0,1 g/l, así que el salto de 2022 es en parte del cambio de criterio. No se analizan todos los conductores fallecidos: Cataluña y el País Vasco tienen sus propios servicios. De 2016 a 2019 el porcentaje sobre el total se calcula a partir de lo que publica la memoria. La DGT no publica en tablas descargables el uso del cinturón o el casco ni la velocidad de los fallecidos.</p>

## Por comunidad y provincia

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
        {id: 'fallecidos_por_millon_hab_3_anios', title: 'Fallecidos por millón de hab. (3 años)', fmt: 'num0'},
        {id: 'fallecidos_por_millon_hab', title: 'Por millón de hab. (último año)', fmt: 'num0'},
        {id: 'fallecidos', title: 'Fallecidos (último año)', fmt: 'num0'},
        {id: 'heridos_hospitalizados_por_100k_hab', title: 'Heridos hospitalizados por 100.000 hab.', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Fallecidos por millón de habitantes en los tres últimos años ({provincias_mapa[0]?.anio - 2}-{provincias_mapa[0]?.anio}), según la provincia del accidente (no la de residencia). Las provincias con muchas carreteras y poca población, y las de paso, salen más altas: ahí muere también gente de otras provincias.</p>

<BarChart
    data={ccaa}
    x=comunidad
    y=fallecidos_por_millon_hab_3_anios
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Fallecidos por millón de habitantes por comunidad autónoma ({ccaa[0]?.anio - 2}-{ccaa[0]?.anio})"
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
    title="Fallecidos por millón de habitantes por comunidad (media de tres años)"
/>

```sql provincias_tabla
SELECT provincia, fallecidos, fallecidos_por_millon_hab, fallecidos_por_millon_hab_3_anios, heridos_hospitalizados_por_100k_hab
FROM ${provincias_mapa}
ORDER BY fallecidos_por_millon_hab_3_anios DESC
```

<DataTable data={provincias_tabla} rows=10 search=true>
    <Column id=provincia title="Provincia" />
    <Column id=fallecidos title="Fallecidos" fmt=num0 />
    <Column id=fallecidos_por_millon_hab title="Por millón de hab." fmt=num0 />
    <Column id=fallecidos_por_millon_hab_3_anios title="Por millón (3 años)" fmt=num0 contentType=bar barColor="#fecaca" />
    <Column id=heridos_hospitalizados_por_100k_hab title="Hospitalizados por 100.000 hab." fmt=num0 />
</DataTable>

<p class="text-xs text-gray-500">Ceuta y Melilla, con pocos accidentes y poca carretera, salen de la serie de comunidades. Población: padrón del INE (desde 1996).</p>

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

<MapaMundo data={europa_mapa} vista="europa" decimales={0} unidad="fallecidos por millón de hab." sentido="negativo" title="Fallecidos en accidentes de tráfico por millón de habitantes, {europa_mapa[0]?.anio}" height={520} />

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
    title="Fallecidos por millón de habitantes desde 2000"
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

La Unión Europea se ha propuesto reducir a la mitad los muertos en carretera entre 2019 y 2030. En {objetivo_es[0]?.anio} España tuvo {formatNumber(objetivo_es[0]?.fallecidos, 0)} fallecidos según Eurostat, un {formatNumber(Math.abs(objetivo_es[0]?.variacion_desde_2019_pct), 1)} % {objetivo_es[0]?.variacion_desde_2019_pct > 0 ? 'más' : 'menos'} que en 2019; el objetivo para 2030 es {formatNumber(objetivo_es[0]?.objetivo_2030, 0)}. En el conjunto de la UE-27 la variación fue del {formatNumber(objetivo.find(d => d.cod_pais === 'EU27_2020')?.variacion_desde_2019_pct, 1)} %.

<BarChart
    data={objetivo}
    x=pais
    y=variacion_desde_2019_pct
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#2563eb"
    title="Variación de los fallecidos desde 2019, en % (objetivo para 2030: −50 %), {objetivo[0]?.anio}"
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
    title="Fallecidos por 1.000 millones de vehículos-km: España, otros países y Estados Unidos"
/>

<p class="text-xs text-gray-500">Eurostat (sdg_11_40, a partir de la base de datos CARE de la Comisión Europea) para los países europeos; OCDE / Foro Internacional del Transporte para el riesgo por km recorrido, que cada país estima a su manera. Italia y Portugal no publican vehículos-km en la OCDE.</p>

---

## Fuentes y notas

- **Fallecidos, heridos y accidentes desde 1993: [DGT, series históricas del Anuario estadístico de accidentes](https://www.dgt.es/menusecundario/dgt-en-cifras/dgt-en-cifras-resultados/dgt-en-cifras-detalle/Series-historicas-de-accidentes-con-victimas-fallecidos-30-dias-heridos-hospitalizados-y-heridos-no-hospitalizados-2024/)** (por provincia, tipo de usuario, edad, sexo y zona; parque de vehículos). Fallecidos a 30 días; hasta 2010, estimados por la DGT con factores correctores. Los datos de Cataluña y el País Vasco los aportan sus servicios de tráfico.
- **Tipo de vía, día y hora: [DGT, microdatos de accidentes con víctimas](https://www.dgt.es/menusecundario/dgt-en-cifras/dgt-en-cifras-resultados/dgt-en-cifras-detalle/Ficheros-de-microdatos-de-accidentes-con-victimas-2024/)** (una fila por accidente, desde 2016), agregados por SpainFacts.
- **Fallecidos de 1970 a 1992 y riesgo por km: [OCDE / Foro Internacional del Transporte](https://data-explorer.oecd.org/)** (Annual road fatalities y Transport safety indicators).
- **Alcohol y drogas: [Instituto Nacional de Toxicología y Ciencias Forenses](https://www.mjusticia.gob.es/es/institucional/organismos/instituto-nacional/documentacion/memorias)**, memorias anuales «Hallazgos toxicológicos en víctimas mortales de accidentes de tráfico».
- **Europa: [Eurostat](https://ec.europa.eu/eurostat/databrowser/view/sdg_11_40/default/table)** (sdg_11_40, tran_sf_roadus y road_tf_vehmov). Objetivo de 2030: [Marco de la UE de seguridad vial 2021-2030](https://transport.ec.europa.eu/transport-themes/road-safety_es).
- **Población: padrón continuo del INE** (desde 1996) y Eurostat (antes).
- Elaboración propia: vidas ahorradas frente a 2003 y riesgo por km en moto y en turismo ([método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/vial.md)). Las muertes por tráfico según los certificados de defunción del INE (residentes, sin plazo de 30 días) están en [Salud](/sociedad/salud).

<LastRefreshed prefix="Datos actualizados" />
