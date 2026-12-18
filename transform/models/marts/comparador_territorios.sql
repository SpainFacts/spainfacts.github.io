-- Comparaciones por indicador y periodo. Códigos INE siempre acompañados del nivel.
with datos as (
    select p.nivel, p.cod, p.anio::varchar || '-01-01' as periodo,
        'poblacion' as indicador, p.poblacion::double as valor, 'habitantes' as unidad,
        'INE · ECP' as fuente, 'https://www.ine.es/jaxiT3/Tabla.htm?t=56945' as url_fuente,
        '/demografia' as pagina
    from {{ ref('poblacion_territorios') }} p where sexo = 'Total' and anio >= 2015
    union all
    select nivel, cod, anio::varchar || '-01-01', 'renta', renta_persona_real,
        '€/persona · ' || anio_base::varchar, 'INE · ADRH', 'https://www.ine.es/jaxiT3/Tabla.htm?t=53689', '/sociedad/desigualdad'
    from {{ ref('renta_territorios') }} where anio >= 2015
    union all
    select nivel, cod, strftime(trimestre, '%Y-%m-%d'), 'paro', tasa_paro,
        '%', 'INE · EPA', case when nivel = 'ccaa' then 'https://www.ine.es/jaxiT3/Tabla.htm?t=65334' else 'https://www.ine.es/jaxiT3/Tabla.htm?t=65349' end, '/economia/paro'
    from {{ ref('mercado_paro_territorios') }} where year(trimestre) >= 2015
    union all
    select nivel, cod, anio::varchar || '-01-01', 'vivienda', anios_salario,
        'años de salario · 90 m²', 'MIVAU / INE', 'https://www.ine.es/jaxiT3/Tabla.htm?t=6061', '/vivienda/esfuerzo'
    from {{ ref('vivienda_esfuerzo') }} where anio >= 2015
    union all
    select 'ccaa', cod_ccaa, anio::varchar || '-01-01', 'turismo', pernoct_hotel_1000hab / 1000,
        'noches de hotel/habitante', 'INE · EOH', 'https://www.ine.es/jaxiT3/Tabla.htm?t=2074', '/economia/turismo'
    from {{ ref('turismo_ccaa') }} where meses_hotel = 12 and anio >= 2015
)
select d.*, t.nombre from datos d
join {{ ref('territorios') }} t on t.nivel = d.nivel and t.cod = d.cod
where d.nivel in ('ccaa', 'provincia') and valor is not null
