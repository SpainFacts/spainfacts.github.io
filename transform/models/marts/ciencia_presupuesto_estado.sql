-- Elaboración propia: presupuesto de I+D+I del Estado aprobado frente al ejecutado (Ministerio de
-- Ciencia, SICTI, con datos de la IGAE), 2017 en adelante. El «Estado» incluye los organismos
-- autónomos y agencias (AEI, ISCIII, OPI...). Por grupo (total I+D+I, Política de gasto 46, otras
-- políticas, Fondos generales universitarios) y partida (total, operaciones no financieras y
-- financieras, capítulos).
--   ejecucion_pct          obligaciones reconocidas / créditos definitivos x 100
--   ejecucion_inicial_pct  obligaciones reconocidas / créditos iniciales (lo aprobado) x 100
--   sin_ejecutar_meur_real créditos iniciales - obligaciones, en euros constantes (lo aprobado que
--                          no llegó a gastarse; negativo si se gastó más de lo aprobado)
-- Euros constantes con el IPC del INE (deflactor, euros de anio_base); por habitante con el padrón.
with p as (
    select * from {{ ref('stg_ciencia_presupuesto') }} where cod_ccaa = '00'
),

pob as (
    select anio, poblacion from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and cod = '00' and sexo = 'Total'
)

select
    p.anio,
    p.es_provisional,
    p.grupo,
    p.partida,
    p.tipo_partida,
    p.creditos_iniciales_meur,
    p.creditos_definitivos_meur,
    p.obligaciones_meur,
    p.creditos_iniciales_meur * d.factor as creditos_iniciales_meur_real,
    p.creditos_definitivos_meur * d.factor as creditos_definitivos_meur_real,
    p.obligaciones_meur * d.factor as obligaciones_meur_real,
    (p.creditos_iniciales_meur - p.obligaciones_meur) * d.factor as sin_ejecutar_meur_real,
    100.0 * p.obligaciones_meur / nullif(p.creditos_definitivos_meur, 0) as ejecucion_pct,
    100.0 * p.obligaciones_meur / nullif(p.creditos_iniciales_meur, 0) as ejecucion_inicial_pct,
    1e6 * p.creditos_iniciales_meur * d.factor / pb.poblacion as creditos_iniciales_eur_hab_real,
    1e6 * p.obligaciones_meur * d.factor / pb.poblacion as obligaciones_eur_hab_real,
    d.anio_base
from p
left join {{ ref('deflactor') }} d on d.anio = p.anio
left join pob pb on pb.anio = p.anio
where p.grupo is not null and p.partida is not null
