-- España en cifras: posición de España entre los 27 países de la UE en los indicadores del
-- catálogo que tienen comparación europea (columna europa_id del seed cifras_catalogo).
--
-- Los valores europeos salen de internacional_europa (Eurostat) o, para los índices de
-- gobernanza (europa_id con prefijo 'ti:'), de transparencia_internacional. Pueden no coincidir
-- con la cifra nacional del catálogo (otra fuente, otra definición o el dato aún no revisado);
-- por eso se publica también valor_espana, el de la fuente europea.
--
-- Año: el último en el que hay dato de España y de al menos 20 de los 27 países.
-- Puesto: 1 = el mejor de la UE según el sentido del indicador ('negativo': el valor más
-- bajo; 'positivo': el más alto). En los neutros, 1 = el valor más alto (orden: 'de mayor a
-- menor'), sin que eso signifique mejor.
with catalogo as (
    select indicador_id, europa_id, sentido
    from {{ ref('cifras_catalogo') }}
    where europa_id is not null
),

valores as (
    select
        indicador_id as europa_id,
        cod_pais,
        es_ue and not es_agregado as es_miembro,
        anio,
        valor
    from {{ ref('internacional_europa') }}
    where valor is not null
    union all
    select
        'ti:' || indicador_id,
        cod_pais,
        es_ue and not es_agregado,
        anio,
        valor
    from {{ ref('transparencia_internacional') }}
    where valor is not null
),

textos as (
    select indicador_id as europa_id, nombre, unidad, fuente
    from {{ ref('internacional_indicadores') }}
    where ambito = 'europa'
    union all
    select 'ti:' || indicador_id, any_value(nombre), any_value(unidad), any_value(fuente)
    from {{ ref('transparencia_internacional') }}
    group by indicador_id
),

anio_comparable as (
    select c.indicador_id, v.anio
    from catalogo c
    join valores v on v.europa_id = c.europa_id
    where v.es_miembro
    group by c.indicador_id, v.anio
    having count(*) filter (where v.cod_pais = 'ES') = 1
       and count(*) >= 20
),

ultimo as (
    select indicador_id, max(anio) as anio from anio_comparable group by indicador_id
),

ranking as (
    select
        c.indicador_id,
        c.europa_id,
        c.sentido,
        v.anio,
        v.cod_pais,
        v.valor,
        rank() over (
            partition by c.indicador_id
            order by case when c.sentido = 'negativo' then v.valor else -v.valor end
        ) as puesto,
        count(*) over (partition by c.indicador_id) as n_paises
    from catalogo c
    join ultimo u using (indicador_id)
    join valores v on v.europa_id = c.europa_id and v.anio = u.anio and v.es_miembro
)

select
    r.indicador_id,
    r.europa_id,
    t.nombre as nombre_europa,
    t.unidad as unidad_europa,
    t.fuente as fuente_europa,
    r.anio,
    r.valor as valor_espana,
    r.puesto as puesto_ue,
    r.n_paises as n_paises_ue,
    case when r.sentido = 'negativo' then 'de menor a mayor' else 'de mayor a menor' end as orden_puesto,
    ue.valor as valor_ue27,
    de.valor as valor_alemania,
    fr.valor as valor_francia,
    it.valor as valor_italia,
    pt.valor as valor_portugal
from ranking r
left join textos t on t.europa_id = r.europa_id
left join valores ue on ue.europa_id = r.europa_id and ue.anio = r.anio and ue.cod_pais = 'EU27_2020'
left join ranking de on de.indicador_id = r.indicador_id and de.cod_pais = 'DE'
left join ranking fr on fr.indicador_id = r.indicador_id and fr.cod_pais = 'FR'
left join ranking it on it.indicador_id = r.indicador_id and it.cod_pais = 'IT'
left join ranking pt on pt.indicador_id = r.indicador_id and pt.cod_pais = 'PT'
where r.cod_pais = 'ES'
order by r.indicador_id
