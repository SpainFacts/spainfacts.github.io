-- Escalas del IRPF (base liquidable general) estatal y de las 15 comunidades de régimen
-- común, 2022-2025, del seed nomina_irpf_escalas (AEAT, Manual práctico de Renta). Una fila
-- por tramo con su base desde y hasta (NULL en el último) y el tipo. cod_ccaa 00 = escala
-- estatal. Las lee la calculadora de la nómina.
select
    e.anio,
    case when e.cod_ccaa = '00' then 'estatal' else 'autonomica' end as ambito,
    e.cod_ccaa,
    t.nombre as ccaa,
    e.tramo,
    e.base_desde_eur,
    lead(e.base_desde_eur) over (partition by e.anio, e.cod_ccaa order by e.tramo) as base_hasta_eur,
    e.tipo_pct,
    e.referencia
from {{ ref('nomina_irpf_escalas') }} e
join {{ ref('territorios') }} t
  on t.cod = e.cod_ccaa and t.nivel = case when e.cod_ccaa = '00' then 'pais' else 'ccaa' end
