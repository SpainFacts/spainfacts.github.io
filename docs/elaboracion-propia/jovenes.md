# Jóvenes: índice de brecha generacional, salario de entrada de cada generación y gasto público por edad

**Elaboración propia.** Ningún organismo publica en una sola cifra cuánto mejor (o peor) están los mayores que los jóvenes, ni el salario real con el que entra al mercado cada generación. SpainFacts los calcula con tablas oficiales de Eurostat y el INE para la página [Jóvenes: la brecha entre generaciones](/sociedad/jovenes).

Todo el cálculo es código abierto y se puede repetir: ingesta en `ingestion/jovenes.py`, modelos en `transform/models/marts/jovenes_*.sql`.

## 1. Salario real a los 25-29 años de cada generación

**Tabla:** `jovenes_salarios_edad`, columna `indice_real_2008`.

**Fuente:** INE, Encuesta anual de estructura salarial, tabla [28189](https://www.ine.es/jaxiT3/Tabla.htm?t=28189): ganancia media anual bruta por trabajador por sexo y grupo de edad quinquenal, total nacional, 2008 en adelante.

**Fórmula.** Para cada grupo de edad g y año t:

    salario_real(g, t) = ganancia_media(g, t) × factor_IPC(t)
    indice_real_2008(g, t) = 100 × salario_real(g, t) / salario_real(g, 2008)

donde `factor_IPC(t)` es el de `mother.deflactor` (IPC general del INE, media anual, euros del último año completo).

**Lectura de cohortes.** El grupo de 25 a 29 años de cada año lo forman personas distintas: en el año t, los nacidos hacia t − 27. Por eso la serie del grupo 25-29 compara el salario real con el que empieza su vida laboral cada generación, no la evolución del salario de una misma persona.

**Limitaciones.**
- Mide la ganancia de quienes trabajan (asalariados del régimen general, sin agricultura, empleo doméstico ni parte del sector público). No recoge a quien está en paro ni el número de meses trabajados más allá de lo que reduce la ganancia anual.
- La ganancia es anual: un joven con contrato de pocos meses o a tiempo parcial cuenta con lo que cobró ese año. Parte del cambio refleja más o menos jornada, no solo salario por hora.
- El INE marca algunas celdas como poco fiables (muestra pequeña; las da con signo negativo en la API): se guardan en valor absoluto con `baja_fiabilidad = true`. Afectan sobre todo a los menores de 20 años, que la página no usa.
- La Encuesta cuatrienal de estructura salarial tiene 2002 y 2006, pero la API del INE solo publica las ediciones de 2018 y 2022; la serie empieza en 2008.

## 2. Gasto público por persona de cada edad

**Tabla:** `jovenes_gasto_edad_ue`, columnas `gasto_mayores_eur_hab_real`, `gasto_jovenes_eur_hab_real` y `gasto_mayores_jovenes_ratio`.

**Fuentes:** Eurostat [gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table) (gasto total de las administraciones públicas, S13, por función COFOG, millones de euros) y [demo_pjangroup](https://ec.europa.eu/eurostat/databrowser/view/demo_pjangroup/default/table) (población a 1 de enero por grupos de edad).

**Fórmula.** Para cada país y año:

    gasto_mayores = GF1002 Vejez / población de 65 años o más
    gasto_jovenes = (GF09 Educación + GF1004 Familia e hijos + GF1006 Vivienda) / población menor de 30
    ratio = gasto_mayores / gasto_jovenes

En euros constantes con el IPCA de cada país (`mother.deflactor_paises`); el cociente no depende del deflactor.

**Exclusiones.** No entra la sanidad (GF07), que se reparte entre todas las edades y que COFOG no desglosa por edad; tampoco supervivientes (GF1003), que mezcla viudedad de todas las edades, ni desempleo (GF1005).

**Limitaciones.** Es una aproximación por funciones, no por perceptores: parte de la educación va a adultos (formación profesional, universidades a distancia), parte de familia y vivienda llega a hogares con miembros de cualquier edad y parte del gasto en vejez paga jubilaciones anticipadas de menores de 65 años. Sirve para comparar países y años, no como euros exactos por persona.

## 3. Índice de brecha generacional

**Tabla:** `jovenes_brecha_generacional` (formato largo: una fila por país, año y componente).

**Idea.** Para cada país de la UE y año, cada componente compara a los mayores de 65 años con los jóvenes y se expresa como **ventaja de los mayores**: un cociente en el que 1 es igualdad, más de 1 significa que los mayores están mejor y menos de 1, que lo están los jóvenes.

| Componente | Jóvenes | Fuente | Ventaja de los mayores |
|---|---|---|---|
| Renta mediana equivalente | 18-24 años | Eurostat ilc_di03 | renta 65+ / renta jóvenes |
| Riesgo de pobreza (60 % de la mediana) | 16-29 años | Eurostat ilc_li02 | pobreza jóvenes / pobreza 65+ |
| Sobrecarga del coste de la vivienda (> 40 % de la renta) | 15-29 años | Eurostat ilc_lvho07a | sobrecarga jóvenes / sobrecarga 65+ |
| Gasto público por persona | menores de 30 | apartado 2 | gasto por mayor / gasto por joven |
| Hogares propietarios (solo España, no entra en el índice) | 16-29 años (persona de referencia) | INE ECV, tabla 9994 | % propietarios 65+ / % jóvenes |

**Fórmula del índice.**

    índice = exp( media( ln(ventaja_i) ) )   para i en {renta, pobreza, sobrecarga, gasto}

es decir, la media geométrica de los cuatro componentes. Se usa la geométrica porque los componentes son cocientes: una ventaja de 2 y una desventaja de 0,5 se compensan (dan 1), y ningún componente pesa más por estar en otra escala. Todos pesan lo mismo. El índice solo se calcula si están los cuatro componentes ese año; por eso empieza en 2004 (primer año de EU-SILC en España) y termina en el último año de COFOG.

**Exclusiones y decisiones.**
- **Grupos de edad de los jóvenes distintos en cada componente.** Eurostat no publica un mismo corte en las cuatro tablas: la renta mediana solo tiene 16-24 y 18-24 (no 16-29); la pobreza sí tiene 16-29; la sobrecarga, 15-29. Se toma en cada una el grupo más parecido a «menores de 30». La columna `grupo_jovenes` lo dice en cada fila.
- **Propiedad de la vivienda fuera del índice.** Eurostat no publica la tenencia por edad comparable entre países, así que solo hay dato para España (INE) y meterlo rompería la comparación con la UE. La página lo enseña aparte.
- **Riqueza fuera del índice.** La Encuesta Financiera de las Familias (Banco de España) da la riqueza por edad cada tres años y solo para España; se trata en la página de riqueza.

**Limitaciones.**
- La pobreza y la sobrecarga son relativas a la renta de cada año: si bajan los sueldos y las pensiones se mantienen, los mayores «suben» sin ganar renta real. El componente de renta mediana en euros constantes ayuda a leerlo.
- Las encuestas de ingresos (EU-SILC) miden la renta del año anterior a la encuesta. Hay roturas de serie en algunos países que no se empalman.
- Un índice alto no dice que los mayores estén «demasiado bien»: también sube si los jóvenes empeoran. Hay que leerlo con sus componentes.
- La comparación entre países refleja también diferencias de cómo viven los jóvenes (con sus padres o solos), que afectan a su renta equivalente y a su pobreza.

## Fuentes y licencias

- Eurostat: reutilización libre citando la fuente (Decisión de la Comisión 2011/833/UE).
- INE: reutilización libre citando al INE como fuente.
