-- El Gobierno de Sánchez en cifras: valores por país y año de las tablas europeas que no están
-- en internacional_europa (seed sanchez_europa_fuentes), para comparar el cambio de España con
-- el de la UE-27. La consulta la genera la macro sanchez_extraer_europa.
--
-- Tablas de origen:
-- depends_on: {{ ref('condiciones_accidentes_paises') }}
-- depends_on: {{ ref('genero_brecha_salarial_paises') }}
-- depends_on: {{ ref('luz_pobreza_energetica') }}
-- depends_on: {{ ref('proteccion_eficacia') }}

{{ sanchez_extraer_europa(ref('sanchez_europa_fuentes')) }}
