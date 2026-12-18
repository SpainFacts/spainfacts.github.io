---
title: "Les llars d’Espanya el 2040"
description: "Projeccions de llars de l’INE 2026–2041 per mida i territori. «1» significa una persona; «4 y más» agrupa quatre o més. Són escenaris subjectes a hipòtesis, no observacions ni una mesura directa de demanda d’habitatge o cures."
i18n_origen: 46ecfe1a27fd
---

<script>
 import ExploradorVida from '../../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Les llars d’Espanya el 2040

Projeccions de llars de l’INE 2026–2041 per mida i territori. «1» significa una persona; «4 y más» agrupa quatre o més. Són escenaris subjectes a hipòtesis, no observacions ni una mesura directa de demanda d’habitatge o cures.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'hogares'
```

<ExploradorVida data={datos} tema="hogares" />
