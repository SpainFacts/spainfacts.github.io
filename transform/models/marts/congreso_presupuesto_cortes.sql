-- Presupuesto de las Cortes Generales: sección 02 «Cortes Generales» del Presupuesto del Estado
-- (Congreso, Senado y demás órganos que dependen de las Cortes; la resolución de la IGAE no
-- desglosa por órgano).
-- Obligaciones reconocidas (gasto ejecutado) de la ejecución de diciembre publicada por la IGAE en
-- el BOE. Euros reales con mother.deflactor (euros del año base) y por habitante con la población
-- de España a 1 de enero (INE).
-- Faltan los años cuya resolución de diciembre no se localizó en el BOE (2017 y 2020).
select
    p.anio,
    p.credito_inicial_miles_eur / 1000.0 as credito_inicial_meur,
    p.obligaciones_miles_eur / 1000.0 as obligaciones_meur,
    p.obligaciones_miles_eur / 1000.0 * d.factor as obligaciones_meur_real,
    p.obligaciones_miles_eur * 1000.0 / pob.poblacion as obligaciones_eur_hab,
    p.obligaciones_miles_eur * 1000.0 * d.factor / pob.poblacion as obligaciones_eur_hab_real,
    d.anio_base,
    pob.poblacion,
    p.boe
from {{ source('raw_congreso', 'congreso_presupuesto_cortes') }} p
left join {{ ref('deflactor') }} d on d.anio = p.anio
left join {{ ref('poblacion_territorios') }} pob
    on pob.anio = p.anio and pob.nivel = 'pais' and pob.sexo = 'Total'
order by p.anio
