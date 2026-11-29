-- Plazas MIR (Medicina) y de Medicina Familiar y Comunitaria (MFyC) por convocatoria
-- (seed primaria_mir_plazas, notas de prensa del Ministerio de Sanidad) frente a los
-- médicos que se jubilarán en los próximos diez años.
-- Elaboración propia (docs/elaboracion-propia/primaria.md):
--   medicos_55_64              médicos colegiados de 55 a 64 años en España, último año de
--                              la estadística del INE (mart primaria_colegiados)
--   plazas_mir_10_anios        plazas MIR de la convocatoria × 10 (diez promociones como esa)
--   cobertura_relevo_pct       plazas_mir_10_anios / medicos_55_64 × 100. 100 = diez
--                              promociones como la de ese año igualan a los médicos que se
--                              jubilarán en diez años. No descuenta abandonos ni a los médicos
--                              que emigran o vienen formados de fuera.
with col as (
    select anio, de_55_64 from {{ ref('primaria_colegiados') }}
    where nivel = 'pais'
    qualify row_number() over (order by anio desc) = 1
)

select
    m.anio_examen as anio,
    m.convocatoria,
    m.plazas_medicina,
    m.plazas_mfyc,
    100.0 * m.plazas_mfyc / m.plazas_medicina as mfyc_pct,
    c.anio as anio_colegiados,
    c.de_55_64 as medicos_55_64,
    10 * m.plazas_medicina as plazas_mir_10_anios,
    100.0 * 10 * m.plazas_medicina / c.de_55_64 as cobertura_relevo_pct,
    m.fuente_url
from {{ ref('primaria_mir_plazas') }} m
cross join col c
order by m.anio_examen
