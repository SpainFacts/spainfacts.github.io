---
title: "Compara territoris"
description: "Compara fins a quatre comunitats o províncies. L’atur provincial pot ser volàtil per la mostra. La renda és en euros constants; l’esforç usa 90 m² i salaris bruts."
i18n_origen: a21c2a05d119
---

<script>
 import ComparadorTerritorios from '../../../../../../src/lib/components/ComparadorTerritorios.svelte';
</script>

# Compara territoris

Compara fins a quatre comunitats o províncies.

```sql datos
SELECT * FROM mother.comparador_territorios
```

<ComparadorTerritorios data={datos} />

Les taxes d’atur provincials poden variar per la mida de la mostra. La renda s’expressa en euros constants i l’esforç de compra utilitza un habitatge de 90 m² i salaris bruts.
