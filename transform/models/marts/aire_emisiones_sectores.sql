-- Emisiones de contaminantes atmosféricos de España por sector y año (Eurostat
-- env_air_emis, inventario que el MITECO reporta al Convenio de Ginebra (LRTAP) y a la
-- Directiva de techos nacionales), en toneladas y kg por habitante.
-- Sectores (códigos NFR):
--   Electricidad y refino = 1A1; Industria = 1A2 + 1B + 2 (salvo 2D3 y 2G);
--   Disolventes y productos = 2D3 + 2G; Transporte por carretera = 1A3B;
--   Otro transporte = 1A3A1_1 + 1A3A2_1 (aterrizajes y despegues) + 1A3C + 1A3D2 + 1A3E;
--   Residencial y comercial = 1A4A + 1A4B; Agricultura y ganadería = 3 + 1A4C;
--   Residuos = 5; Otros = 1A5 + 6A.
-- Fuera, como en el total nacional: crucero de la aviación, navegación internacional,
-- 6B y fuentes naturales (11). La suma de sectores cuadra con el total nacional
-- (NFR_TOT_NAT) con diferencias de redondeo.
with base as (
    select anio, contaminante, nfr, toneladas
    from {{ source('raw_aire', 'aire_emisiones_sectores') }}
    where nfr not like 'NFR_TOT%'
      and nfr not in ('NFR1A3A1_2', 'NFR1A3A2_2', 'NFR1A3D1_1', 'NFR1A3D1_2', 'NFR6B', 'NFR11A', 'NFR11B', 'NFR11C')
      and toneladas is not null
),

sect as (
    select
        anio, contaminante,
        case
            when nfr like 'NFR1A1%' then 'Electricidad y refino'
            when nfr like 'NFR2D3%' or nfr = 'NFR2G' then 'Disolventes y productos'
            when nfr like 'NFR1A2%' or nfr like 'NFR1B%' or nfr like 'NFR2%' then 'Industria'
            when nfr like 'NFR1A3B%' then 'Transporte por carretera'
            when nfr like 'NFR1A3%' then 'Otro transporte'
            when nfr like 'NFR1A4A%' or nfr like 'NFR1A4B%' then 'Residencial y comercial'
            when nfr like 'NFR1A4C%' or nfr like 'NFR3%' then 'Agricultura y ganadería'
            when nfr like 'NFR5%' then 'Residuos'
            else 'Otros'
        end as sector,
        toneladas
    from base
),

pob as (
    select anio, poblacion from {{ ref('poblacion_paises') }} where cod_pais = 'ES'
)

select
    s.anio,
    s.contaminante as cod_contaminante,
    case s.contaminante
        when 'NOX' then 'Óxidos de nitrógeno (NOx)'
        when 'PM2_5' then 'Partículas finas (PM2,5)'
        when 'SOX' then 'Óxidos de azufre (SOx)'
        when 'NH3' then 'Amoniaco (NH3)'
        when 'NMVOC' then 'Compuestos orgánicos volátiles no metánicos (COVNM)'
    end as contaminante,
    s.sector,
    sum(s.toneladas) as toneladas,
    round(1000.0 * sum(s.toneladas) / any_value(p.poblacion), 3) as kg_hab,
    round(100.0 * sum(s.toneladas) / sum(sum(s.toneladas)) over (partition by s.anio, s.contaminante), 1) as cuota_pct
from sect s
left join pob p using (anio)
group by s.anio, s.contaminante, s.sector
