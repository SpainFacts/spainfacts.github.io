-- Presupuesto de I+D+I de las comunidades autónomas aprobado frente al ejecutado (Ministerio de
-- Ciencia, SICTI, con los presupuestos de cada comunidad), 2017 en adelante, sin fondos MRR. Mismas
-- columnas que ciencia_presupuesto_estado más los euros por habitante de la comunidad (padrón INE).
-- Sin Ceuta ni Melilla (no figuran en la estadística).
with p as (
    select * from {{ ref('stg_ciencia_presupuesto') }} where cod_ccaa <> '00'
),

pob as (
    select anio, cod, poblacion from {{ ref('poblacion_territorios') }}
    where nivel = 'ccaa' and sexo = 'Total'
)

select
    p.anio,
    p.cod_ccaa,
    t.nombre as ccaa,
    p.es_provisional,
    p.grupo,
    p.partida,
    p.tipo_partida,
    p.creditos_iniciales_meur,
    p.creditos_definitivos_meur,
    p.obligaciones_meur,
    p.creditos_iniciales_meur * d.factor as creditos_iniciales_meur_real,
    p.obligaciones_meur * d.factor as obligaciones_meur_real,
    (p.creditos_iniciales_meur - p.obligaciones_meur) * d.factor as sin_ejecutar_meur_real,
    100.0 * p.obligaciones_meur / nullif(p.creditos_definitivos_meur, 0) as ejecucion_pct,
    100.0 * p.obligaciones_meur / nullif(p.creditos_iniciales_meur, 0) as ejecucion_inicial_pct,
    1e6 * p.creditos_iniciales_meur * d.factor / pb.poblacion as creditos_iniciales_eur_hab_real,
    1e6 * p.obligaciones_meur * d.factor / pb.poblacion as obligaciones_eur_hab_real,
    d.anio_base
from p
join {{ ref('territorios') }} t on t.nivel = 'ccaa' and t.cod = p.cod_ccaa
left join {{ ref('deflactor') }} d on d.anio = p.anio
left join pob pb on pb.anio = p.anio and pb.cod = p.cod_ccaa
where p.grupo is not null and p.partida is not null
