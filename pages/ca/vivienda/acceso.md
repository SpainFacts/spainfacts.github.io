---
title: "Quant et costaria un habitatge?"
description: "Introdueix ingressos i superfície per explorar l’esforç orientatiu. Compra: valor taxat per m²; lloguer: mediana de la font, sense ajustar-la a la superfície. Imports corrents de l’any mostrat."
i18n_origen: 811eacd2eb31
---

<script>
 import AccesoVivienda from '../../../../../../../src/lib/components/AccesoVivienda.svelte';
</script>

# Quant et costaria un habitatge?

Introdueix els ingressos i la superfície per estimar el cost de compra i el pes del lloguer.

```sql datos
SELECT * FROM mother.vivienda_esfuerzo WHERE nivel = 'ccaa'
```

<AccesoVivienda data={datos} />

El lloguer utilitza la mediana disponible i no s’ajusta a la superfície. La compra s’estima amb el valor taxat per m². Els imports són euros de l’any indicat.
