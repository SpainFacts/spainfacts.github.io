---
title: "Konparatu lurraldeak"
description: "Konparatu gehienez lau erkidego edo probintzia. Probintziako langabezia aldakorra izan daiteke laginagatik. Errenta euro konstanteetan dago; erosketa-ahaleginak 90 m² eta soldata gordinak erabiltzen ditu."
i18n_origen: a21c2a05d119
---

<script>
 import ComparadorTerritorios from '../../../../../../src/lib/components/ComparadorTerritorios.svelte';
</script>

# Konparatu lurraldeak

Konparatu gehienez lau erkidego edo probintzia.

```sql datos
SELECT * FROM mother.comparador_territorios
```

<ComparadorTerritorios data={datos} />

Probintzietako langabezia-tasak laginaren tamainagatik alda daitezke. Errenta euro konstanteetan dago eta erosteko ahaleginak 90 m²-ko etxebizitza eta soldata gordinak erabiltzen ditu.
