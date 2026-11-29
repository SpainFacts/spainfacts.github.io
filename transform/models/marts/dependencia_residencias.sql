-- Centros residenciales de servicios sociales por provincia, comunidad y España
-- (IMSERSO, Censo de centros residenciales 2025, agregado provincial).
-- Trampas:
--   - Las plazas y los centros por titularidad suman residencias de personas mayores y
--     de personas con discapacidad (el agregado no las separa); los residentes sí van
--     por tramo de edad: residentes_65 y residentes_80 solo cuentan mayores.
--   - plazas = permanentes + temporales; concertadas = plazas permanentes con
--     financiación pública en centros privados o públicos de gestión privada.
--   - Población de 65 y más del padrón INE (demografia_envejecimiento) del último año
--     disponible no posterior al del censo.
with lookup as (
    select lower(strip_accents(nombre_effis)) as clave, cod_prov from {{ ref('provincias_codigos') }}
    union
    select lower(strip_accents(nombre_ine)), cod_prov from {{ ref('ine_provincias_nombres') }}
    union
    select * from (values ('illes balears', '07'), ('las palmas', '35'), ('santa cruz de tenerife', '38')) v(clave, cod_prov)
),

prov as (
    select
        cast(c.anio as integer) as anio,
        l.cod_prov,
        tp.cod_ccaa,
        coalesce(c.tip_mayores, 0) as centros_mayores,
        coalesce(c.tip_discapacidad, 0) as centros_discapacidad,
        coalesce(c.tip_vivienda_mayores, 0) + coalesce(c.tip_vivienda_discapacidad, 0) as viviendas_residenciales,
        coalesce(c.ges_publica, 0) as centros_publicos,
        coalesce(c.ges_publica_gestion_privada_con_lucro, 0) + coalesce(c.ges_publica_gestion_privada_sin_lucro, 0) as centros_publicos_gestion_privada,
        coalesce(c.ges_privada_sin_lucro, 0) as centros_privados_sin_lucro,
        coalesce(c.ges_privada_con_lucro, 0) as centros_privados_con_lucro,
        coalesce(c.res_perm, 0) as plazas_permanentes,
        coalesce(c.res_perm_conc, 0) as plazas_concertadas,
        coalesce(c.res_temp, 0) as plazas_temporales,
        coalesce(c.res_perm_h, 0) + coalesce(c.res_perm_m, 0) as plazas_permanentes_ocupadas,
        coalesce(c.ed2_res_h_sv, 0) + coalesce(c.ed2_res_m_sv, 0) + coalesce(c.ed2_res_h_gi, 0) + coalesce(c.ed2_res_m_gi, 0)
            + coalesce(c.ed2_res_h_gii, 0) + coalesce(c.ed2_res_m_gii, 0) + coalesce(c.ed2_res_h_giii, 0) + coalesce(c.ed2_res_m_giii, 0)
            as residentes_65_79,
        coalesce(c.ed3_res_h_sv, 0) + coalesce(c.ed3_res_m_sv, 0) + coalesce(c.ed3_res_h_gi, 0) + coalesce(c.ed3_res_m_gi, 0)
            + coalesce(c.ed3_res_h_gii, 0) + coalesce(c.ed3_res_m_gii, 0) + coalesce(c.ed3_res_h_giii, 0) + coalesce(c.ed3_res_m_giii, 0)
            + coalesce(c.ed4_res_h_sv, 0) + coalesce(c.ed4_res_m_sv, 0) + coalesce(c.ed4_res_h_gi, 0) + coalesce(c.ed4_res_m_gi, 0)
            + coalesce(c.ed4_res_h_gii, 0) + coalesce(c.ed4_res_m_gii, 0) + coalesce(c.ed4_res_h_giii, 0) + coalesce(c.ed4_res_m_giii, 0)
            as residentes_80,
        coalesce(c.ed2_res_h_giii, 0) + coalesce(c.ed2_res_m_giii, 0) + coalesce(c.ed3_res_h_giii, 0) + coalesce(c.ed3_res_m_giii, 0)
            + coalesce(c.ed4_res_h_giii, 0) + coalesce(c.ed4_res_m_giii, 0) as residentes_65_grado_iii,
        coalesce(c.plan_h, 0) + coalesce(c.plan_m, 0) + coalesce(c.plan_subc_h, 0) + coalesce(c.plan_subc_m, 0) as personal
    from {{ source('raw_dependencia', 'dependencia_censo_residencias') }} c
    left join lookup l on l.clave = lower(strip_accents(c.provincia_fuente))
    left join {{ ref('territorios_provincias') }} tp on tp.cod_prov = l.cod_prov
),

niveles as (
    select anio, 'provincia' as nivel, cod_prov as cod,
        sum(centros_mayores) as centros_mayores, sum(centros_discapacidad) as centros_discapacidad,
        sum(viviendas_residenciales) as viviendas_residenciales, sum(centros_publicos) as centros_publicos,
        sum(centros_publicos_gestion_privada) as centros_publicos_gestion_privada,
        sum(centros_privados_sin_lucro) as centros_privados_sin_lucro, sum(centros_privados_con_lucro) as centros_privados_con_lucro,
        sum(plazas_permanentes) as plazas_permanentes, sum(plazas_concertadas) as plazas_concertadas,
        sum(plazas_temporales) as plazas_temporales, sum(plazas_permanentes_ocupadas) as plazas_permanentes_ocupadas,
        sum(residentes_65_79) as residentes_65_79, sum(residentes_80) as residentes_80,
        sum(residentes_65_grado_iii) as residentes_65_grado_iii, sum(personal) as personal
    from prov group by anio, cod_prov
    union all
    select anio, 'ccaa', cod_ccaa,
        sum(centros_mayores), sum(centros_discapacidad), sum(viviendas_residenciales), sum(centros_publicos),
        sum(centros_publicos_gestion_privada), sum(centros_privados_sin_lucro), sum(centros_privados_con_lucro),
        sum(plazas_permanentes), sum(plazas_concertadas), sum(plazas_temporales), sum(plazas_permanentes_ocupadas),
        sum(residentes_65_79), sum(residentes_80), sum(residentes_65_grado_iii), sum(personal)
    from prov group by anio, cod_ccaa
    union all
    select anio, 'pais', '00',
        sum(centros_mayores), sum(centros_discapacidad), sum(viviendas_residenciales), sum(centros_publicos),
        sum(centros_publicos_gestion_privada), sum(centros_privados_sin_lucro), sum(centros_privados_con_lucro),
        sum(plazas_permanentes), sum(plazas_concertadas), sum(plazas_temporales), sum(plazas_permanentes_ocupadas),
        sum(residentes_65_79), sum(residentes_80), sum(residentes_65_grado_iii), sum(personal)
    from prov group by anio
),

poblacion as (
    select nivel, cod, anio, mayores_65, mayores_80 from {{ ref('demografia_envejecimiento') }}
)

select
    n.anio,
    n.nivel,
    n.cod,
    t.nombre,
    cast(n.centros_mayores as integer) as centros_mayores,
    cast(n.centros_discapacidad as integer) as centros_discapacidad,
    cast(n.viviendas_residenciales as integer) as viviendas_residenciales,
    cast(n.centros_publicos as integer) as centros_publicos,
    cast(n.centros_publicos_gestion_privada as integer) as centros_publicos_gestion_privada,
    cast(n.centros_privados_sin_lucro as integer) as centros_privados_sin_lucro,
    cast(n.centros_privados_con_lucro as integer) as centros_privados_con_lucro,
    100.0 * n.centros_privados_con_lucro / nullif(n.centros_publicos + n.centros_publicos_gestion_privada
        + n.centros_privados_sin_lucro + n.centros_privados_con_lucro, 0) as centros_privados_con_lucro_pct,
    cast(n.plazas_permanentes + n.plazas_temporales as bigint) as plazas,
    cast(n.plazas_permanentes as bigint) as plazas_permanentes,
    cast(n.plazas_concertadas as bigint) as plazas_concertadas,
    100.0 * n.plazas_concertadas / nullif(n.plazas_permanentes, 0) as plazas_concertadas_pct,
    100.0 * n.plazas_permanentes_ocupadas / nullif(n.plazas_permanentes, 0) as ocupacion_pct,
    cast(n.residentes_65_79 + n.residentes_80 as bigint) as residentes_65,
    cast(n.residentes_80 as bigint) as residentes_80,
    100.0 * n.residentes_65_grado_iii / nullif(n.residentes_65_79 + n.residentes_80, 0) as residentes_65_grado_iii_pct,
    cast(n.personal as bigint) as personal,
    100.0 * n.personal / nullif(n.plazas_permanentes + n.plazas_temporales, 0) as personal_por_100_plazas,
    cast(p.mayores_65 as bigint) as poblacion_65,
    p.anio as anio_poblacion,
    100.0 * (n.plazas_permanentes + n.plazas_temporales) / nullif(p.mayores_65, 0) as plazas_por_100_mayores,
    100.0 * (n.residentes_65_79 + n.residentes_80) / nullif(p.mayores_65, 0) as residentes_65_por_100_mayores,
    100.0 * n.residentes_80 / nullif(p.mayores_80, 0) as residentes_80_por_100_mayores_80
from niveles n
join {{ ref('territorios') }} t on t.nivel = n.nivel and t.cod = n.cod
asof left join poblacion p on p.nivel = n.nivel and p.cod = n.cod and p.anio <= n.anio
order by n.nivel, n.cod
