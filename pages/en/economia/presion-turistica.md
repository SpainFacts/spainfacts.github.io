---
title: "Tourism and resident life"
description: "Explore hotel nights per resident, income and housing effort. Only complete hotel years are included. Associations do not establish causality; overnight stays do not represent all tourism or unique visitors."
i18n_origen: db454dbda021
---

<script>
 import ComparadorTerritorios from '../../../../../../../src/lib/components/ComparadorTerritorios.svelte';
</script>

# Tourism and resident life

Explore hotel nights per resident, income and housing effort. Only complete hotel years are included. Associations do not establish causality; overnight stays do not represent all tourism or unique visitors.

```sql datos
SELECT * FROM mother.comparador_territorios
```

<ComparadorTerritorios data={datos} solo="turismo,renta,vivienda" />
