# Brecha generacional de riqueza y años de renta por edad

**Elaboración propia.** El Banco de España publica, en cada oleada de la Encuesta Financiera de las Familias (EFF), la riqueza neta y la renta de los hogares por edad del cabeza de familia, pero no las compara entre generaciones a lo largo del tiempo ni en euros constantes de un mismo año. SpainFacts calcula dos indicadores a partir de esos cuadros:

1. **Brecha generacional**: cuántas veces la riqueza neta de los hogares cuyo cabeza de familia tiene entre 65 y 74 años (el grupo más rico en casi todas las oleadas) multiplica la de los hogares cuyo cabeza de familia tiene menos de 35 años, oleada a oleada desde 2002.
2. **Años de renta**: cuántos años de renta bruta mediana equivale la riqueza neta mediana de cada grupo de edad.

Se publican en la tabla `riqueza_brecha_edad` (modelo `transform/models/marts/riqueza_brecha_edad.sql`) y se enseñan en [Riqueza, ahorro y deuda de los hogares](/economia/riqueza-de-los-hogares).

## Fuente

Cuadros 1.A (renta) y 1.B (riqueza neta) de los artículos de resultados de la EFF, en PDF:

| Oleadas | Artículo | Euros de |
|---|---|---|
| 2002, 2005 | [Separata EFF 2007](https://www.bde.es/f/webbde/SES/estadis/eff/Separata_EFF_2007.pdf) | 2005 |
| 2008, 2011, 2014 | [Boletín Económico, enero de 2017](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/2017/T1/fich/beaa1701-art2.pdf) | 2014 |
| 2011, 2014, 2017 | [Boletín Económico 4/2019](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/19/T4/descargar/Fich/be1904-art38.pdf) | 2017 |
| 2014, 2017, 2020 | [Boletín Económico 3/2022](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/22/T3/Fich/be2203-art21.pdf) | 2020 |
| 2020, 2022, 2024 | [Documento Ocasional 2610](https://www.bde.es/f/webbe/SES/Secciones/Publicaciones/PublicacionesSeriadas/DocumentosOcasionales/26/Fich/do2610.pdf) | 2024 |

Cada oleada se toma del artículo **más reciente** que la publica (recoge las revisiones del Banco de España). La herramienta interactiva de la EFF (app.bde.es/efs_www) rechaza las peticiones automáticas, así que no se usa.

## Fórmulas

Para cada oleada `t` y grupo de edad `g` (menor de 35, 35-44, 45-54, 55-64, 65-74, mayor de 74, y todos los hogares):

- Euros constantes: `X_real(t, g) = X(t, g) × 1.000 × factor(año del artículo)`, con `factor` del deflactor del IPC del INE (`ref('deflactor')`, euros del último año completo). Los cuadros vienen en miles de euros del año de la oleada más reciente del artículo.
- `anios_de_renta(t, g) = riqueza_neta_mediana(t, g) / renta_mediana(t, g)`
- `veces_menor_35(t, g) = riqueza_neta_mediana(t, g) / riqueza_neta_mediana(t, menor de 35)`
- `veces_menor_35_media(t, g)` = lo mismo con la riqueza neta media.

La «brecha generacional» de la página es `veces_menor_35` del grupo de 65 a 74 años.

## Exclusiones y límites

- **Cociente de medianas**, no mediana de los cocientes de cada hogar: la EFF no publica la distribución conjunta y los microdatos requieren solicitud. `anios_de_renta` compara el hogar mediano en riqueza con el hogar mediano en renta, que no tienen por qué ser el mismo hogar.
- **Mediana cerca de cero.** En 2014 y 2017 la riqueza neta mediana de los hogares menores de 35 años fue de unos 5.000-6.000 euros (de 2020): con un denominador tan pequeño el cociente se dispara (más de 30 veces). Por eso se publica también el cociente con la **media**, más estable, y la página enseña las dos.
- **Quién forma hogar.** Solo cuentan los jóvenes que encabezan su propio hogar. Su peso en el total cayó del 14 % de los hogares en 2002 a menos del 8 % en 2024: los que se emancipan son un grupo cada vez más seleccionado (más estudios, más renta), y los que siguen en casa de sus padres cuentan en el hogar de estos.
- **Momento de la medida.** La riqueza es la del momento de la entrevista (finales del año de la oleada y principios del siguiente); la renta es la bruta del año natural anterior.
- **Cabeza de familia.** Persona de referencia del hogar si es hombre, o su pareja si la persona de referencia es mujer y su pareja vive en el hogar (definición del Banco de España).
- **Comparabilidad.** El Banco de España ha mejorado el diseño muestral entre oleadas (sobremuestreo de hogares ricos con datos fiscales desde 2002, panel desde 2005); las cifras de 2002 son menos comparables. Los errores estándar de los cuadros no se cargan.
- **Inflación.** Se deflacta con el IPC general de España, no con un índice del precio de la vivienda: la riqueza real sube o baja también por el precio de los inmuebles.
