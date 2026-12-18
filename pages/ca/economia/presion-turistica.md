---
title: "Turisme i vida resident"
description: "Explora nits d’hotel per habitant, renda i esforç d’habitatge. Només anys hotelers complets. Les associacions no demostren causalitat; les nits no representen tot el turisme ni visitants únics."
i18n_origen: db454dbda021
---

<script>
 import ComparadorTerritorios from '../../../../../../../src/lib/components/ComparadorTerritorios.svelte';
</script>

# Turisme i vida resident

Explora nits d’hotel per habitant, renda i esforç d’habitatge. Només anys hotelers complets. Les associacions no demostren causalitat; les nits no representen tot el turisme ni visitants únics.

```sql datos
SELECT * FROM mother.comparador_territorios
```

<ComparadorTerritorios data={datos} solo="turismo,renta,vivienda" />
