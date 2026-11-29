-- IRPF por territorio y año (AEAT, fila TOT de DistribucionesIRPF.xlsx e índices de
-- desigualdad y progresividad): declaraciones con cuota, rendimientos, cuota resultante de
-- la autoliquidación, cuota por habitante y por declarante en euros constantes. España y
-- comunidades de RÉGIMEN COMÚN: País Vasco y Navarra tienen su propio IRPF foral y no están.
-- La fila de España es la suma del régimen común, y su cuota por habitante se calcula con la
-- población de España sin País Vasco ni Navarra para que sea comparable con las comunidades.
with d as (
    select * from {{ ref('stg_impuestos_deciles') }} where cuantil = 'TOT'
),

idx as (
    select * from {{ ref('stg_impuestos_indices') }}
),

pob as (
    select anio, cod, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total' and nivel = 'ccaa'
),

pob_comun as (
    -- España sin País Vasco (16) ni Navarra (15): población del territorio de régimen común
    select anio, '00' as cod, sum(poblacion) as poblacion
    from pob
    where cod not in ('15', '16')
    group by anio
),

defl as (
    select anio, factor, anio_base from {{ ref('deflactor') }}
)

select
    d.anio,
    d.nivel,
    d.cod,
    d.nombre,
    cast(d.declarantes as bigint) as declarantes,
    d.rendimientos_eur / 1e6 as rendimientos_meur,
    d.rendimientos_eur / 1e6 * f.factor as rendimientos_meur_real,
    d.cuota_eur / 1e6 as cuota_meur,
    d.cuota_eur / 1e6 * f.factor as cuota_meur_real,
    100 * d.cuota_eur / nullif(d.rendimientos_eur, 0) as tipo_medio_pct,
    d.rendimientos_eur / nullif(d.declarantes, 0) * f.factor as rend_medio_eur_real,
    d.cuota_eur / nullif(d.declarantes, 0) * f.factor as cuota_media_eur_real,
    coalesce(p.poblacion, pc.poblacion) as poblacion,
    d.cuota_eur / nullif(coalesce(p.poblacion, pc.poblacion), 0) * f.factor as cuota_eur_hab_real,
    d.rendimientos_eur / nullif(coalesce(p.poblacion, pc.poblacion), 0) * f.factor as rendimientos_eur_hab_real,
    100 * d.declarantes / nullif(coalesce(p.poblacion, pc.poblacion), 0) as declarantes_por_100_hab,
    i.indice_gini,
    i.indice_concentracion,
    i.indice_kakwani,
    i.indice_palma,
    i.s80_s20,
    f.anio_base
from d
left join pob p on d.cod <> '00' and p.anio = d.anio and p.cod = d.cod
left join pob_comun pc on d.cod = '00' and pc.anio = d.anio
left join idx i on i.anio = d.anio and i.cod = d.cod
left join defl f on f.anio = d.anio
