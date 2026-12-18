---
title: "Turismo e vida residente"
description: "Explora noites de hotel por habitante, renda e esforzo de vivenda. Só anos hoteleiros completos. As asociacións non demostran causalidade; as noites non representan todo o turismo nin visitantes únicos."
i18n_origen: db454dbda021
---

<script>
 import ComparadorTerritorios from '../../../../../../../src/lib/components/ComparadorTerritorios.svelte';
</script>

# Turismo e vida residente

Explora noites de hotel por habitante, renda e esforzo de vivenda. Só anos hoteleiros completos. As asociacións non demostran causalidade; as noites non representan todo o turismo nin visitantes únicos.

```sql datos
SELECT * FROM mother.comparador_territorios
```

<ComparadorTerritorios data={datos} solo="turismo,renta,vivienda" />
