---
title: "Zenbat kostatuko litzaizuke etxebizitza bat?"
description: "Sartu diru-sarrerak eta azalera ahalegina aztertzeko. Erosketa: tasatutako m²-ko balioa; alokairua: iturriaren mediana, azalerara egokitu gabe. Erakutsitako urteko zenbateko arruntak."
i18n_origen: 811eacd2eb31
---

<script>
 import AccesoVivienda from '../../../../../../../src/lib/components/AccesoVivienda.svelte';
</script>

# Zenbat kostatuko litzaizuke etxebizitza bat?

Sartu diru-sarrerak eta azalera erosketaren kostua eta alokairuaren zama kalkulatzeko.

```sql datos
SELECT * FROM mother.vivienda_esfuerzo WHERE nivel = 'ccaa'
```

<AccesoVivienda data={datos} />

Alokairuak eskuragarri dagoen mediana erabiltzen du, eta ez da azalerara egokitzen. Erosketa m²-ko tasazio-balioarekin kalkulatzen da. Zenbatekoak adierazitako urteko eurotan daude.
