-- Índices de desigualdad y progresividad del IRPF (AEAT, DistribucionesIRPF.xlsx, hoja
-- índices) con el territorio en código INE (misma traducción de nombres que los deciles).
with base as (
    select
        cast(anio as integer) as anio,
        ambito,
        regexp_replace(lower(strip_accents(comunidad)), '[^a-z]', '', 'g') as clave,
        indice_gini, indice_concentracion, indice_kakwani, indice_palma, s80_s20
    from {{ source('raw_impuestos', 'impuestos_aeat_indices') }}
    where anio is not null
)

select * exclude (clave, ambito) from (
    select
        *,
        case
            when ambito = 'Nacional' then '00'
            when clave like 'andaluc%' then '01'
            when clave like 'aragon%' then '02'
            when clave like 'asturias%' then '03'
            when clave like 'balears%' then '04'
            when clave like 'canarias%' then '05'
            when clave like 'cantabria%' then '06'
            when clave like 'castillayleon%' then '07'
            when clave like 'castillalamancha%' then '08'
            when clave like 'catalu%' then '09'
            when clave like 'comunitatvalenciana%' then '10'
            when clave like 'extremadura%' then '11'
            when clave like 'galicia%' then '12'
            when clave like 'madrid%' then '13'
            when clave like 'murcia%' then '14'
            when clave like 'rioja%' then '17'
            when clave like 'ceuta%' then '18'
            when clave like 'melilla%' then '19'
        end as cod
    from base
)
where cod is not null
