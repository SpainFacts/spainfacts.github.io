---
title: "Compara territorios"
description: "Compara hasta cuatro comunidades o provincias. Las tasas de paro provinciales pueden ser volátiles por el tamaño de la muestra. La renta se expresa en euros constantes; el esfuerzo de compra usa un piso de 90 m² y salarios brutos."
---

<script>
 import ComparadorTerritorios from '../../../../../src/lib/components/ComparadorTerritorios.svelte';
</script>

# Compara territorios

Compara hasta cuatro comunidades o provincias.

```sql datos
SELECT * FROM mother.comparador_territorios
```

<ComparadorTerritorios data={datos} />

Las tasas de paro provinciales pueden variar por el tamaño de la muestra. La renta se expresa en euros constantes y el esfuerzo de compra usa una vivienda de 90 m² y salarios brutos.
