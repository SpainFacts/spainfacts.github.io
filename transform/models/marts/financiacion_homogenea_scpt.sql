-- Financiación regional a competencias homogéneas de las 17 comunidades,
-- incluidas las forales, según el SCPT (Ministerio de Hacienda), 2011, 2012 y
-- 2014 (de 2013 solo se publicó un gráfico). Euros per cápita:
--   ingresos homogeneizados (tributos cedidos o concertados con una escala
--   tributaria única) - cupo o aportación al Estado (País Vasco y Navarra)
--   - ajuste por competencias no homogéneas = financiación a igual esfuerzo
--   fiscal; + sobreesfuerzo fiscal (subidas o rebajas de impuestos propias) =
--   financiación observada.
-- Índices: media de las comunidades de régimen común sin Ceuta y Melilla = 100.
-- Criterio de caja y sin tasas afectas: no coincide exactamente con la
-- liquidación del sistema (financiacion_ccaa). España se quita.
select
    cast(h.anio as integer) as anio,
    h.cod_ccaa,
    t.nombre as ccaa,
    h.cod_ccaa in ('15', '16') as es_foral,
    h.ingresos_homogeneizados_eur_hab,
    h.cupo_aportacion_eur_hab,
    h.ajuste_competencias_eur_hab,
    h.financiacion_igual_esfuerzo_eur_hab,
    h.sobreesfuerzo_fiscal_eur_hab,
    h.financiacion_observada_eur_hab,
    h.cupo_aportacion_eur_hab * d.factor as cupo_aportacion_eur_hab_real,
    h.financiacion_igual_esfuerzo_eur_hab * d.factor as financiacion_igual_esfuerzo_eur_hab_real,
    h.financiacion_observada_eur_hab * d.factor as financiacion_observada_eur_hab_real,
    h.indice_hab_igual_esfuerzo,
    h.indice_hab_ajustado_igual_esfuerzo,
    h.indice_hab_observada,
    h.indice_hab_ajustado_observada,
    d.anio_base,
    h.cod_ccaa || '-' || h.anio as clave
from {{ source('raw_financiacion', 'financiacion_scpt_homogenea') }} as h
left join {{ ref('territorios') }} as t
    on t.nivel = 'ccaa' and t.cod = h.cod_ccaa
left join {{ ref('deflactor') }} as d
    on d.anio = cast(h.anio as integer)
where h.cod_ccaa <> '00'
