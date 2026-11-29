-- Vacunación contra la gripe de la población de 65 años o más por país (% vacunado en la
-- campaña), Eurostat hlth_ps_immu (datos administrativos de cada país; algunos países
-- dan datos de encuesta), 2000-.
select
    p.cod_pais,
    p.pais,
    cast(e.anio as integer) as anio,
    e.valor as vacunados_gripe_65_pct
from {{ source('raw_habitos', 'habitos_eurostat') }} e
join {{ ref('paises_iso') }} p on p.eurostat = e.geo
where e.dataset = 'hlth_ps_immu'
