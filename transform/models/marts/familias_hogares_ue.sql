-- Reparto de los hogares por tipo, por país de la UE y año (Eurostat ilc_lvph02, EU-SILC,
-- 2003-). Los tipos se solapan (hay totales y desgloses): cada fila es el % de hogares de
-- ese tipo sobre el total de hogares del país. «Hijos dependientes»: menores de 18 años y
-- de 18 a 24 años inactivos que viven con al menos uno de sus padres.
with tipos as (
    select * from (values
        ('A1', 'Una persona sola', 1),
        ('A1_LT65', 'Una persona sola de menos de 65 años', 2),
        ('A1_GE65', 'Una persona sola de 65 años o más', 3),
        ('M1', 'Un hombre solo', 4),
        ('F1', 'Una mujer sola', 5),
        ('A1_DCH', 'Un adulto con hijos dependientes (monoparental)', 6),
        ('A2', 'Dos adultos sin hijos dependientes', 7),
        ('A2_2LT65', 'Dos adultos de menos de 65 años sin hijos dependientes', 8),
        ('A2_GE1_GE65', 'Dos adultos, al menos uno de 65 años o más, sin hijos dependientes', 9),
        ('A2_DCH1', 'Dos adultos con un hijo dependiente', 10),
        ('A2_DCH2', 'Dos adultos con dos hijos dependientes', 11),
        ('A2_DCH_GE3', 'Dos adultos con tres o más hijos dependientes', 12),
        ('A_GE3', 'Tres o más adultos sin hijos dependientes', 13),
        ('A_GE3_DCH', 'Tres o más adultos con hijos dependientes', 14),
        ('DCH', 'Hogares con hijos dependientes', 15),
        ('NDCH', 'Hogares sin hijos dependientes', 16)
    ) as t(tipo_hogar_cod, tipo_hogar, orden)
)

select
    e.cod_pais,
    e.pais,
    e.anio,
    t.tipo_hogar_cod,
    t.tipo_hogar,
    t.orden,
    e.valor as hogares_pct
from {{ ref('stg_familias_eurostat') }} e
join tipos t on t.tipo_hogar_cod = e.hhcomp
where e.dataset = 'ilc_lvph02'
order by e.cod_pais, e.anio, t.orden
