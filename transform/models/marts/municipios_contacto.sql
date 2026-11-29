-- Contacto de cada ayuntamiento (una fila por municipio del padrón más reciente).
--   dir3, nif, correo   DIR3 (unidad raíz L01 + INE + dígito de control). El correo es el
--                       de contacto de la unidad en DIR3; nunca el de la BDGEL (nominativo).
--   direccion, codigo_postal, telefono   BDGEL (Hacienda). Teléfono solo si tiene 9 cifras.
--   web                 URL final de la portada si respondió (200); si no se pudo pedir la
--                       portada, la registrada (BDGEL o, si no, Wikidata), en https si el
--                       servidor respondió por https.
--   sede_electronica, portal_transparencia   enlaces encontrados en la portada de la web
--                       municipal el día de la comprobación (elaboración propia; no se
--                       adivinan subdominios ni se rodean robots.txt o retos anti-robots).
--   fecha_comprobacion  día en que se pidió la portada (null si no se pidió).
with municipios as (
    select cod_mun, municipio, cod_prov, cod_ccaa
    from {{ ref('poblacion_municipios') }}
    where sexo = 'Total'
    qualify anio = max(anio) over ()
),

-- Correo de DIR3: el primero si trae varios. Se descarta si parece nominativo: la parte
-- local tiene varias palabras (separadas por . _ -) y alguna no es institucional
-- (ayuntamiento, secretaría, registro, alcaldía... o parte del nombre del municipio):
-- «josemanuel.yanes.trabada@...», «aelciego.jramon@...». Los nominativos de una sola
-- palabra («pgarcia@...») no se pueden distinguir y se quedan.
dir3_bruto as (
    select
        d.cod_mun, d.dir3, d.nif,
        trim(string_split(regexp_replace(d.correo, '[;, ]+', ',', 'g'), ',')[1]) as correo,
        regexp_replace(lower(strip_accents(coalesce(p.municipio, ''))), '[^a-z]', '', 'g') as slug
    from {{ source('raw_corporaciones', 'corporaciones_dir3') }} d
    left join (
        select cod_mun, municipio from {{ ref('poblacion_municipios') }}
        where sexo = 'Total' qualify anio = max(anio) over ()
    ) p using (cod_mun)
    where d.estado = 'V'
    qualify row_number() over (partition by d.cod_mun order by d.dir3) = 1
),

dir3 as (
    select
        cod_mun, dir3, nif,
        case
            when not regexp_matches(correo, '^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$') then null
            when len(list_filter(
                    string_split(regexp_replace(split_part(correo, '@', 1), '[._-]+', ' ', 'g'), ' '),
                    x -> length(x) > 4
                        and not regexp_matches(x, '[0-9]')
                        and not regexp_matches(x, '^(ayto|ayunt|ajunt|aj|concell|conc|udal|secr|regist|alcal|alkat|idazk|info|admin|ofic|atenc|contact|notif|general|tesor|interv|(ag)?mun|sede|ciudad|corp|pleno|reg|oac|sac|correo|mail|email|orokor|caja|anunc|gesti|govern|gobier|turis|cultur|deport|urban|aedl|adl|juzg|polic|serv|negoc|catastr|padron|intern|web|ventan|unica)')
                        -- parte del nombre del municipio: comparte 5 letras seguidas con él,
                        -- empieza por 4 letras suyas o lo contiene
                        and len(list_filter(range(1, length(x) - 3), i -> contains(slug, substring(x, i, 5)))) = 0
                        and not contains(slug, left(x, 4))
                        and not (length(slug) >= 4 and contains(x, slug))
                 )) > 0
                and len(string_split(regexp_replace(split_part(correo, '@', 1), '[._-]+', ' ', 'g'), ' ')) >= 2
                then null
            else correo
        end as correo
    from dir3_bruto
),

bdgel as (
    select
        cod_mun,
        -- «Ejido (El)» -> «El Ejido», «Hospitalet de Llobregat (L')» -> «L'Hospitalet de Llobregat»
        case
            when regexp_matches(localidad, '^(.*) \((L''|D'')\)$')
                then regexp_extract(localidad, '\((.*)\)$', 1) || regexp_extract(localidad, '^(.*) \(', 1)
            when regexp_matches(localidad, '^(.*) \(([^)]+)\)$')
                then regexp_extract(localidad, '\(([^)]+)\)$', 1) || ' ' || regexp_extract(localidad, '^(.*) \(', 1)
            else localidad
        end as localidad,
        nullif(concat_ws(' ', tipo_via, via, numero), '') as calle,
        case when regexp_matches(codigo_postal, '^[0-9]{5}$') then codigo_postal end as codigo_postal,
        case when regexp_matches(regexp_replace(telefono, '[^0-9]', '', 'g'), '^[0-9]{9}$')
            then regexp_replace(telefono, '[^0-9]', '', 'g') end as telefono
    from {{ source('raw_corporaciones', 'corporaciones_bdgel') }}
    qualify row_number() over (partition by cod_mun order by telefono nulls last) = 1
),

webs as (
    select
        cod_mun,
        origen_web,
        estado_http,
        error,
        robots_permite,
        case
            when estado_http = 200 then rtrim(url_final, '/')
            when https then regexp_replace(web, '^http://', 'https://')
            else web
        end as web,
        estado_http = 200 and error is null as web_comprobada,
        -- en las plataformas de sedes compartidas (Gestiona, Sedipualba, eAdministració) el
        -- enlace suele ir a una página interior (tablón, /info.0): se deja la raíz de la sede
        case
            when regexp_matches(sede_enlazada, '^https?://[^/]+\.(sedelectronica\.es|sedipualba\.es|eadministracio\.cat)(/|$)')
                then regexp_extract(sede_enlazada, '^(https?://[^/]+)', 1)
            else sede_enlazada
        end as sede_enlazada,
        transparencia_enlazada,
        case when estado_http is not null then fecha_comprobacion end as fecha_comprobacion
    from {{ source('raw_corporaciones', 'corporaciones_webs') }}
)

select
    m.cod_mun,
    m.municipio,
    m.cod_prov,
    pr.nombre as provincia,
    m.cod_ccaa,
    cc.nombre as ccaa,
    d.dir3,
    d.nif,
    d.correo,
    case
        when b.calle is not null
            then b.calle || coalesce(', ' || concat_ws(' ', b.codigo_postal, b.localidad), '')
    end as direccion,
    b.codigo_postal,
    b.telefono,
    w.web,
    w.origen_web,
    coalesce(w.web_comprobada, false) as web_comprobada,
    w.sede_enlazada as sede_electronica,
    w.transparencia_enlazada as portal_transparencia,
    w.fecha_comprobacion
from municipios m
left join dir3 d using (cod_mun)
left join bdgel b using (cod_mun)
left join webs w using (cod_mun)
left join {{ ref('territorios_provincias') }} pr on pr.cod_prov = m.cod_prov
left join {{ ref('territorios_ccaa') }} cc on cc.cod_ccaa = m.cod_ccaa
