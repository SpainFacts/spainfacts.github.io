# Habitantes sin cobertura de banda ancha y brecha rural

**Elaboración propia.** El Ministerio para la Transformación Digital publica cada año la cobertura de banda ancha (fibra, cable, 30 y 100 Mbps, 1 Gbps, 4G y 5G) de cada municipio en % de viviendas, y el total de cada provincia y comunidad. No publica cuántas **personas** se quedan sin cobertura en cada territorio ni cómo cambia la cobertura con el **tamaño del municipio** año a año. SpainFacts lo calcula cruzando la cobertura municipal con el padrón del INE.

Código: `transform/models/staging/stg_digital_cobertura_mun.sql`, `transform/models/marts/digital_cobertura_tamano.sql`, `digital_sin_cobertura.sql` y `digital_cobertura_municipios.sql`. Página: `/sociedad/internet-y-banda-ancha`.

## Fuentes

- **Cobertura municipal**: Secretaría de Estado de Telecomunicaciones e Infraestructuras Digitales, «Base de datos histórica de cobertura de banda ancha fija y móvil» (libros 2013-2020 y 2021-2024, catalogados en datos.gob.es). Valor de cada municipio, tecnología y año entre 0 y 1.
- **Habitantes**: padrón municipal del INE a 1 de enero del mismo año (`mother.poblacion_municipios`, sexo Total). Si un municipio de la tabla de cobertura no está en el padrón de ese año (fusiones o altas), se usan los habitantes que trae el propio libro de cobertura.

## Fórmulas

Para cada municipio *m*, año *a* y tecnología *t*, con cobertura *c* (0-1) y habitantes *P*:

- Habitantes cubiertos = *P* × *c*; habitantes sin cobertura = *P* × (1 − *c*).
- **Territorio** (provincia, comunidad, España): suma de los municipios del territorio. `sin_cobertura_pct` = habitantes sin cobertura / habitantes × 100.
- **Tramo de tamaño** (menos de 1.000; 1.000-4.999; 5.000-19.999; 20.000-49.999; 50.000 o más habitantes, según el padrón de ese año): `cobertura_pct` = Σ *P*·*c* / Σ *P* × 100. Es una media ponderada por habitantes, no la media simple de los municipios.
- **Brecha rural** (la que enseña la página) = cobertura de los municipios de 50.000 habitantes o más − cobertura de los de menos de 1.000, en puntos porcentuales.

## Limitaciones

- **Viviendas frente a personas.** La cobertura oficial es el % de viviendas (desde 2021, viviendas catastradas de cada parcela). Aplicarla a los habitantes supone que la población se reparte dentro del municipio como las viviendas. En municipios con muchas segundas residencias la cobertura de las viviendas principales puede ser distinta.
- **Salto de método en 2021.** Hasta 2020 el ministerio calculaba por entidad singular de población; desde 2021 por parcela catastral. Desde 2022 las velocidades de 30 y 100 Mbps se miden «en condiciones de máxima demanda», lo que baja la cobertura de 30 Mbps entre 2021 y 2023 sin que se haya perdido red. La página marca el cambio y no compara las velocidades a través de él.
- **Meses.** 2013-2015 son datos de diciembre; desde 2016, de junio. En 2016 solo hay fibra, 4G y velocidades.
- **2025.** El informe de cobertura de 2025 (datos de junio de 2025) solo se ha publicado en PDF; la tabla municipal llega a junio de 2024.
- **Totales oficiales.** La suma propia de habitantes no coincide exactamente con el % oficial de España, que pondera por viviendas u hogares; por eso la página da el % oficial y, aparte, los habitantes (elaboración propia).
- **Cobertura no es contratación.** Que una vivienda tenga fibra disponible no quiere decir que la tenga contratada. La contratación está en las líneas de la CNMC y en la encuesta TIC.
