-- Fallecidos a 30 días y heridos hospitalizados por tipo de usuario de la vía (peatones y
-- conductores y pasajeros de cada vehículo), año y zona, desde 1993 (DGT). Los patinetes y otros
-- vehículos de movilidad personal (VMP) se cuentan aparte desde 2020; antes iban en «Otros».
with series as (
    select cast(anio as integer) as anio, zona, usuario, medida, valor
    from {{ source('raw_vial', 'vial_dgt_usuario') }}
),

-- Años que aún no están en las series del Anuario: fallecidos de los microdatos (cuadran con
-- las series en 2016-2024); los microdatos no dan heridos por tipo de usuario
micro as (
    select
        cast(anio as integer) as anio,
        zona,
        sum(fallecidos_peaton) as peatones,
        sum(fallecidos_bicicleta) as bicicletas,
        sum(fallecidos_vmp) as vmp,
        sum(fallecidos_ciclomotor) as ciclomotores,
        sum(fallecidos_motocicleta) as motocicletas,
        sum(fallecidos_turismo) as turismos,
        sum(fallecidos_furgoneta) + sum(fallecidos_camion_ligero) as furgonetas,
        sum(fallecidos_camion_pesado) as camiones,
        sum(fallecidos_autobus) as autobuses,
        sum(fallecidos_otro) + sum(fallecidos_sin_especificar) as otros
    from {{ source('raw_vial', 'vial_micro_tiempo') }}
    where anio > (select max(anio) from series) and zona in ('interurbanas', 'urbanas')
    group by 1, 2
),

micro_zonas as (
    select * from micro
    union all
    select anio, 'todas', sum(peatones), sum(bicicletas), sum(vmp), sum(ciclomotores), sum(motocicletas),
        sum(turismos), sum(furgonetas), sum(camiones), sum(autobuses), sum(otros)
    from micro
    group by anio
),

micro_largo as (
    unpivot micro_zonas
    on peatones as 'Peatones', bicicletas as 'Bicicletas', vmp as 'VMP', ciclomotores as 'Ciclomotores',
        motocicletas as 'Motocicletas', turismos as 'Turismos',
        furgonetas as 'Camiones hasta 3.500 kg y furgonetas', camiones as 'Camiones más de 3.500 kg',
        autobuses as 'Autobuses', otros as 'Otros'
    into name usuario value valor
),

r as (
    select * from series
    union all
    select anio, zona, usuario, 'fallecidos' as medida, valor from micro_largo
),

etiquetas as (
    select * from (values
        ('Peatones', 'peaton', 'Peatones', 1, true),
        ('Bicicletas', 'bicicleta', 'Bicicletas', 2, true),
        ('VMP', 'vmp', 'Patinetes y otros VMP', 3, true),
        ('Ciclomotores', 'ciclomotor', 'Ciclomotores', 4, true),
        ('Motocicletas', 'motocicleta', 'Motocicletas', 5, true),
        ('Turismos', 'turismo', 'Turismos', 6, false),
        ('Camiones hasta 3.500 kg y furgonetas', 'furgoneta', 'Furgonetas y camiones ligeros', 7, false),
        ('Camiones más de 3.500 kg', 'camion', 'Camiones de más de 3.500 kg', 8, false),
        ('Autobuses', 'autobus', 'Autobuses', 9, false),
        ('Otros', 'otro', 'Otros', 10, false)
    ) as t(usuario_dgt, usuario, usuario_nombre, usuario_orden, vulnerable)
)

select
    r.anio,
    r.zona,
    e.usuario,
    e.usuario_nombre,
    e.usuario_orden,
    e.vulnerable,
    max(case when r.medida = 'fallecidos' then r.valor end) as fallecidos,
    max(case when r.medida = 'heridos_hospitalizados' then r.valor end) as heridos_hospitalizados
from r
join etiquetas e on e.usuario_dgt = r.usuario
group by r.anio, r.zona, e.usuario, e.usuario_nombre, e.usuario_orden, e.vulnerable
order by r.anio, r.zona, e.usuario_orden
