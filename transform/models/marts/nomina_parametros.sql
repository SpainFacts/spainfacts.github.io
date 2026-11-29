-- Parámetros del IRPF y de la Seguridad Social de la calculadora de la nómina, por año y
-- ámbito (00 = estatal), del seed nomina_irpf_parametros: mínimos personales y familiares,
-- reducción por rendimientos del trabajo, deducción de 2025 y bases de cotización.
select
    p.anio,
    p.cod_ccaa,
    t.nombre as ccaa,
    p.parametro,
    p.valor,
    p.unidad,
    p.referencia
from {{ ref('nomina_irpf_parametros') }} p
join {{ ref('territorios') }} t
  on t.cod = p.cod_ccaa and t.nivel = case when p.cod_ccaa = '00' then 'pais' else 'ccaa' end
