---
title: "Zure bizi-kostua"
description: "Aztertu etxeko batez besteko gastua eta aldatu zure saskia. EPFk jabetzako etxebizitzen alokairu egotzia barne hartzen du; ordeztu zure aurrekontuarekin. Estimazioak urteko KPI tasak pisu finkoei aplikatzen dizkie: ez ditu eskualdeetako prezio-mailak konparatzen eta ez du etorkizuneko gastua iragartzen."
i18n_origen: face8086cfa1
---

<script>
 import CosteVida from '../../../../../../../src/lib/components/CosteVida.svelte';
</script>

# Zure bizi-kostua

Aztertu etxeko batez besteko gastua eta aldatu zure saskia. EPFk jabetzako etxebizitzen alokairu egotzia barne hartzen du; ordeztu zure aurrekontuarekin. Estimazioak urteko KPI tasak pisu finkoei aplikatzen dizkie: ez ditu eskualdeetako prezio-mailak konparatzen eta ez du etorkizuneko gastua iragartzen.

```sql datos
SELECT * FROM mother.vida_observaciones WHERE tema = 'epf'
```

```sql precios
SELECT * FROM mother.mercado_ipc_grupos WHERE NOT es_general AND mes = (SELECT max(mes) FROM mother.mercado_ipc_grupos WHERE NOT es_general)
```

<CosteVida data={datos} precios={precios} />
