---
title: "Turismo y vida residente"
description: "Relaciona pernoctaciones hoteleras por habitante, renta y esfuerzo de vivienda. Solo se incluyen años hoteleros completos. La coincidencia entre indicadores no demuestra causalidad; las pernoctaciones no representan todo el turismo ni visitantes únicos."
---

<script>
 import ComparadorTerritorios from '../../../../../../src/lib/components/ComparadorTerritorios.svelte';
</script>

# Turismo y vida residente

Relaciona pernoctaciones hoteleras por habitante, renta y esfuerzo de vivienda. Solo se incluyen años hoteleros completos. La coincidencia entre indicadores no demuestra causalidad; las pernoctaciones no representan todo el turismo ni visitantes únicos.

```sql datos
SELECT * FROM mother.comparador_territorios
```

<ComparadorTerritorios data={datos} solo="turismo,renta,vivienda" />
