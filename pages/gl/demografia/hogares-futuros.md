---
title: "Os fogares de España en 2040"
description: "Proxeccións de fogares do INE 2026–2041 por tamaño e territorio. «1» significa unha persoa; «4 y más» agrupa catro ou máis. Son escenarios suxeitos a hipóteses, non observacións nin unha medida directa de demanda de vivenda ou coidados."
i18n_origen: 46ecfe1a27fd
---

<script>
 import ExploradorVida from '../../../../../../../src/lib/components/ExploradorVida.svelte';
</script>

# Os fogares de España en 2040

Proxeccións de fogares do INE 2026–2041 por tamaño e territorio. «1» significa unha persoa; «4 y más» agrupa catro ou máis. Son escenarios suxeitos a hipóteses, non observacións nin unha medida directa de demanda de vivenda ou coidados.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'hogares'
```

<ExploradorVida data={datos} tema="hogares" />
