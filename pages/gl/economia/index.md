---
i18n_origen: 21e2042a9bd3
title: Economía
description: "PIB por habitante, crecemento, comercio exterior, sectores, emprego, salarios, paro e inflación en España, descontada a inflación e en proporción á poboación."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import { formatNumber } from '../../../../../../src/lib/utils.js';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
</script>

```sql pib_hab
SELECT anio, real_eur AS valor, 100 * (real_eur / lag(real_eur) OVER (ORDER BY anio) - 1) AS crecimiento
FROM mother.economia_pib_per_capita
WHERE pais = 'ES'
ORDER BY anio
```

```sql pib_trim
SELECT trimestre, CAST(anio AS INTEGER) || '-T' || CAST(trim AS INTEGER) AS periodo, interanual, anio_base
FROM mother.economia_pib_trimestral
WHERE componente = 'B1GQ'
ORDER BY trimestre
```

```sql exportaciones
SELECT trimestre, CAST(anio AS INTEGER) || '-T' || CAST(trim AS INTEGER) AS periodo, pct_pib
FROM mother.economia_pib_trimestral
WHERE componente = 'P6'
ORDER BY trimestre
```

```sql salario
SELECT anio, salario_real, crecimiento_real
FROM mother.economia_salarios_anual
WHERE jornada = 'Todas' AND sector = 'Total'
ORDER BY anio
```

```sql empleo
SELECT anio, ocupados_1000_hab, ocupados_miles
FROM mother.economia_sectores
WHERE rama = 'TOTAL'
ORDER BY anio
```

```sql serie_paro
SELECT periodo, valor AS paro, strftime(periodo, '%Y') || '-T' || quarter(periodo) AS periodo_txt
FROM mother.metricas
WHERE metrica_id = 'tasa_paro'
ORDER BY periodo
```

```sql serie_ipc
SELECT periodo, valor AS ipc, strftime(periodo, '%Y-%m') AS periodo_txt
FROM mother.metricas
WHERE metrica_id = 'ipc_variacion_anual'
ORDER BY periodo
```

```sql sectores_crec
SELECT
    s.sector,
    100 * (s.vab_real_meur / b.vab_real_meur - 1) AS crecimiento,
    s.anio
FROM mother.economia_sectores s
JOIN mother.economia_sectores b ON b.rama = s.rama AND b.anio = 2019
WHERE s.anio = (SELECT max(anio) FROM mother.economia_sectores)
  AND s.rama <> 'TOTAL' AND NOT s.es_subrama
ORDER BY crecimiento DESC
```

# 📊 Economía

Como evoluciona a economía española. Seguindo o criterio de toda a web, o que depende do tamaño do país móstrase **por habitante** e o que se mide en euros, **descontada a inflación** (en euros de {pib_trim[0]?.anio_base}).

<Grid cols=3>
    <KpiCard
        title="PIB por habitante"
        value={pib_hab.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(pib_hab.slice(-1)[0]?.valor, 0)} €"
        period="en {pib_hab.slice(-1)[0]?.anio}, en euros de {pib_trim[0]?.anio_base}"
        change={pib_hab.slice(-1)[0]?.crecimiento?.toFixed(1)}
        changePeriod="real vs. ano anterior"
        direction="positive-up"
        source="Eurostat"
        sparklineData={pib_hab.map(d => ({...d, y: d.valor}))}
        href="/gl/economia/pib"
    />
    <KpiCard
        title="Crecemento do PIB"
        value={pib_trim.slice(-1)[0]?.interanual}
        formattedValue="{formatNumber(pib_trim.slice(-1)[0]?.interanual, 1)} %"
        period="interanual real, {pib_trim.slice(-1)[0]?.periodo}"
        source="Eurostat"
        sparklineData={pib_trim.slice(-24).map(d => ({...d, y: d.interanual}))}
        href="/gl/economia/pib"
    />
    <KpiCard
        title="Exportacións"
        value={exportaciones.slice(-1)[0]?.pct_pib}
        formattedValue="{formatNumber(exportaciones.slice(-1)[0]?.pct_pib, 1)} % do PIB"
        period="bens e servizos, {exportaciones.slice(-1)[0]?.periodo}"
        source="Eurostat"
        sparklineData={exportaciones.slice(-40).map(d => ({...d, y: d.pct_pib}))}
        href="/gl/economia/comercio-exterior"
    />
    <KpiCard
        title="Salario medio"
        value={salario.slice(-1)[0]?.salario_real}
        formattedValue="{formatNumber(salario.slice(-1)[0]?.salario_real, 0)} €/mes"
        period="bruto en {salario.slice(-1)[0]?.anio}, descontada a inflación"
        change={salario.slice(-1)[0]?.crecimiento_real?.toFixed(1)}
        changePeriod="real vs. ano anterior"
        direction="positive-up"
        source="INE / ETCL"
        sparklineData={salario.map(d => ({...d, y: d.salario_real}))}
        href="/gl/economia/salarios"
    />
    <KpiCard
        title="Taxa de paro"
        value={serie_paro.slice(-1)[0]?.paro}
        formattedValue="{formatNumber(serie_paro.slice(-1)[0]?.paro, 1)} %"
        period={serie_paro.slice(-1)[0]?.periodo_txt}
        change={serie_paro.length > 1 ? (serie_paro.slice(-1)[0]?.paro - serie_paro.slice(-2)[0]?.paro).toFixed(1) : null}
        changeUnit="pp"
        changePeriod="vs. trimestre anterior"
        direction="positive-down"
        source="INE / EPA"
        sparklineData={serie_paro.slice(-40).map(d => ({...d, y: d.paro}))}
        href="/gl/economia/paro"
    />
    <KpiCard
        title="Inflación"
        value={serie_ipc.slice(-1)[0]?.ipc}
        formattedValue="{formatNumber(serie_ipc.slice(-1)[0]?.ipc, 1)} %"
        period="IPC interanual, {serie_ipc.slice(-1)[0]?.periodo_txt}"
        change={serie_ipc.length > 1 ? (serie_ipc.slice(-1)[0]?.ipc - serie_ipc.slice(-2)[0]?.ipc).toFixed(1) : null}
        changeUnit="pp"
        changePeriod="vs. mes anterior"
        direction="positive-down"
        source="INE / IPC"
        sparklineData={serie_ipc.slice(-36).map(d => ({...d, y: d.ipc}))}
        href="/gl/economia/ipc"
    />
</Grid>

## PIB por habitante

O que produce a economía por cada habitante, en euros constantes. [Crecemento trimestral, demanda e comparación con Europa →](/gl/economia/pib)

<LineChart
    data={pib_hab}
    x=anio
    y=valor
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante (reais)"
    startingAtZero={false}
    title="PIB por habitante en euros de {pib_trim[0]?.anio_base}"
/>

## Sectores

Crecemento real do valor engadido de cada gran sector desde 2019. [Emprego, peso e produtividade por sector →](/gl/economia/sectores)

<BarChart
    data={sectores_crec}
    x=sector
    y=crecimiento
    swapXY=true
    yFmt='0.0"%"'
    title="Crecemento real do valor engadido entre 2019 e {sectores_crec[0]?.anio} (%)"
/>

## Emprego

Ocupados por cada 1.000 habitantes: sobe cando se crea emprego máis axiña do que medra a poboación. [Taxa de paro →](/gl/economia/paro)

<LineChart
    data={empleo}
    x=anio
    y=ocupados_1000_hab
    xFmt='0'
    yAxisTitle="Ocupados por 1.000 hab."
    startingAtZero={false}
    title="Ocupados por 1.000 habitantes"
/>

## Salarios

Salario medio mensual bruto descontada a inflación. [Crecemento, sectores e decís →](/gl/economia/salarios)

<LineChart
    data={salario}
    x=anio
    y=salario_real
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ ao mes (reais)"
    startingAtZero={false}
    title="Salario medio mensual en euros de {pib_trim[0]?.anio_base}"
/>

## Paro e inflación

<Grid cols=2>
<LineChart
    data={serie_paro}
    x=periodo
    y=paro
    yAxisTitle="% da poboación activa"
    title="Taxa de paro (EPA)"
    startingAtZero={false}
/>
<LineChart
    data={serie_ipc}
    x=periodo
    y=ipc
    yAxisTitle="% interanual"
    title="Inflación (IPC, variación anual)"
    startingAtZero={false}
/>
</Grid>

<Grid cols=3>
    <a href="/gl/economia/comercio-exterior" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🚢</span> Comercio exterior</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Exportacións, importacións e saldo exterior sobre o PIB</div>
    </a>
    <a href="/gl/economia/paro" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">👷</span> Paro</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Serie histórica da EPA</div>
    </a>
    <a href="/gl/economia/ipc" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🛒</span> Inflación</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Índice de prezos de consumo e prezo da enerxía</div>
    </a>
    <a href="/gl/economia/turismo" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🏖️</span> Turismo</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Turistas por habitante, o seu gasto real e en % do PIB, hoteis e vivendas turísticas</div>
    </a>
    <a href="/gl/economia/empresas" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🏢</span> Empresas, emprendemento e I+D</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Empresas por habitante e tamaño, sociedades creadas e disoltas, concursos, autónomos e gasto en I+D fronte a Europa</div>
    </a>
    <a href="/gl/economia/sector-primario" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🌾</span> Agricultura, gandaría e pesca</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">A horta de Europa: aceite, cítricos, froitas e hortalizas, porcino, viño e pesca, e o posto de España na UE</div>
    </a>
    <a href="/gl/economia/industria" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🏭</span> Industria</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Coches, azulexos, alimentación, tren e aeroxeradores: onde destaca España e canta industria ten fronte á UE</div>
    </a>
    <a href="/gl/economia/construccion" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🏗️</span> Construción</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">A burbulla de 2007, o derrubamento e a recuperación: emprego, obra pública licitada, vivendas visadas e cemento fronte á UE</div>
    </a>
    <a href="/gl/economia/afiliacion-y-contratos" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">📝</span> Afiliación, contratos e salario mínimo</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Afiliados á Seguridade Social por sector, territorio, idade e nacionalidade, contratos indefinidos e temporais antes e despois da reforma laboral, salario mínimo en euros constantes desde 1980, índice de Kaitz e ERTE</div>
    </a>
    <a href="/gl/economia/condiciones-de-trabajo" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🦺</span> Condicións de traballo</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Accidentes de traballo e mortes por 100.000 traballadores, enfermidades profesionais, horas, teletraballo, convenios fronte á inflación, sindicatos e folgas</div>
    </a>
    <a href="/gl/economia/productividad" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🧮</span> Produtividade e converxencia con Europa</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Por que España non alcanza a media da UE: produtividade por hora, horas, emprego, investimento, salarios, tamaño de empresa e comunidades</div>
    </a>
    <a href="/gl/economia/riqueza-de-los-hogares" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🏦</span> Riqueza, aforro e débeda dos fogares</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Riqueza neta dos fogares descontada a inflación, fenda entre mozos e maiores, que activos teñen as familias, concentración fronte á zona euro, aforro, débeda e tipos das hipotecas</div>
    </a>
    <a href="/gl/economia/coste-de-la-vida" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🧺</span> Custo da vida</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Canto subiron os produtos, canto custan en euros e en minutos de traballo, a inflación segundo os ingresos e se España é cara fronte a Europa</div>
    </a>
    <a href="/gl/economia/socios-e-inversion-extranjera" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🤝</span> Socios comerciais e investimento estranxeiro</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Con quen comercia España, que vende e compra, de onde vén a enerxía, dependencia da China, balanza de pagamentos e investimento estranxeiro</div>
    </a>
    <a href="/gl/economia/ciencia-e-innovacion" class="block rounded-xl border border-gray-200 dark:border-gray-800 p-4 hover:border-blue-400 no-underline">
        <div class="font-semibold"><span aria-hidden="true">🔬</span> Ciencia e innovación</div>
        <div class="text-sm text-gray-600 dark:text-gray-400">Quen paga a I+D, canto do orzamento de I+D+I se gasta de verdade, anos de atraso fronte a Europa, investigadores, patentes e empresas innovadoras</div>
    </a>
</Grid>

---

**Fontes:** Eurostat (contabilidade nacional: [namq_10_gdp](https://ec.europa.eu/eurostat/databrowser/view/namq_10_gdp/default/table), [nama_10_pc](https://ec.europa.eu/eurostat/databrowser/view/nama_10_pc/default/table), [nama_10_a10](https://ec.europa.eu/eurostat/databrowser/view/nama_10_a10/default/table)) e INE ([EPA](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176918), [IPC](https://www.ine.es/jaxiT3/Tabla.htm?t=76125), [Enquisa Trimestral de Custo Laboral](https://www.ine.es/jaxiT3/Tabla.htm?t=6038)).
