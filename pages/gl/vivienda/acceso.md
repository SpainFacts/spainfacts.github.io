---
title: "Canto che custaría unha vivenda?"
description: "Introduce ingresos e superficie para explorar o esforzo orientativo. Compra: valor taxado por m²; alugueiro: mediana da fonte, sen axustala á superficie. Importes correntes do ano amosado."
i18n_origen: 811eacd2eb31
---

<script>
 import AccesoVivienda from '../../../../../../../src/lib/components/AccesoVivienda.svelte';
</script>

# Canto che custaría unha vivenda?

Introduce os ingresos e a superficie para estimar o custo de compra e o peso do alugueiro.

```sql datos
SELECT * FROM mother.vivienda_esfuerzo WHERE nivel = 'ccaa'
```

<AccesoVivienda data={datos} />

O alugueiro usa a mediana dispoñible e non se axusta á superficie. A compra estímase co valor taxado por m². Os importes son euros do ano indicado.
