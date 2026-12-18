---
title: "¿Cuánto te costaría una vivienda?"
description: "Introduce tus ingresos y la superficie para explorar el esfuerzo orientativo. Compra: valor tasado por m²; alquiler: mediana observada en la fuente, que no se ajusta a los m² introducidos. Son importes corrientes del año mostrado."
---

<script>
 import AccesoVivienda from '../../../../../../src/lib/components/AccesoVivienda.svelte';
</script>

# ¿Cuánto te costaría una vivienda?

Introduce tus ingresos y la superficie para estimar el coste de compra y el peso del alquiler.

```sql datos
SELECT * FROM mother.vivienda_esfuerzo WHERE nivel = 'ccaa'
```

<AccesoVivienda data={datos} />

El alquiler usa la mediana disponible y no se ajusta a la superficie. La compra se estima con el valor tasado por m². Los importes son euros del año indicado.
