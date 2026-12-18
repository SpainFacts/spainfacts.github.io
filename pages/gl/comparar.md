---
title: "Compara territorios"
description: "Compara ata catro comunidades ou provincias. O paro provincial pode ser volátil pola mostra. A renda está en euros constantes; o esforzo usa 90 m² e salarios brutos."
i18n_origen: a21c2a05d119
---

<script>
 import ComparadorTerritorios from '../../../../../../src/lib/components/ComparadorTerritorios.svelte';
</script>

# Compara territorios

Compara ata catro comunidades ou provincias.

```sql datos
SELECT * FROM mother.comparador_territorios
```

<ComparadorTerritorios data={datos} />

As taxas de paro provinciais poden variar polo tamaño da mostra. A renda exprésase en euros constantes e o esforzo de compra usa unha vivenda de 90 m² e salarios brutos.
