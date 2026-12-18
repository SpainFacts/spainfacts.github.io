---
title: "Turismoa eta bizilagunen bizitza"
description: "Aztertu biztanleko hotel-gauak, errenta eta etxebizitza-ahalegina. Hotel-urte osoak soilik. Loturek ez dute kausalitatea frogatzen; gauak ez dira turismo guztia, ezta bisitari bakarrak ere."
i18n_origen: db454dbda021
---

<script>
 import ComparadorTerritorios from '../../../../../../../src/lib/components/ComparadorTerritorios.svelte';
</script>

# Turismoa eta bizilagunen bizitza

Aztertu biztanleko hotel-gauak, errenta eta etxebizitza-ahalegina. Hotel-urte osoak soilik. Loturek ez dute kausalitatea frogatzen; gauak ez dira turismo guztia, ezta bisitari bakarrak ere.

```sql datos
SELECT * FROM mother.comparador_territorios
```

<ComparadorTerritorios data={datos} solo="turismo,renta,vivienda" />
