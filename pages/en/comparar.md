---
title: "Compare areas"
description: "Compare up to four regions or provinces. Provincial unemployment estimates can be volatile due to sample size. Income uses constant euros; purchase effort uses a 90 m² home and gross wages."
i18n_origen: a21c2a05d119
---

<script>
 import ComparadorTerritorios from '../../../../../../src/lib/components/ComparadorTerritorios.svelte';
</script>

# Compare areas

Compare up to four regions or provinces.

```sql datos
SELECT * FROM mother.comparador_territorios
```

<ComparadorTerritorios data={datos} />

Provincial unemployment rates may vary due to sample size. Income is in constant euros and purchase affordability uses a 90 m² home and gross wages.
