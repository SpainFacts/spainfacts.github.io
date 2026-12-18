export const numero = (v, lang = 'es', digits = 1) => v == null || !Number.isFinite(Number(v)) ? '—' : new Intl.NumberFormat(lang, { maximumFractionDigits: digits }).format(Number(v));
export const fechaISO = v => v instanceof Date ? v.toISOString().slice(0, 10) : String(v ?? '').slice(0, 10);
export const normalizarGrupo = s => ({
    'Bebidas alcohólicas, tabaco y estupefacientes': 'Bebidas alcohólicas y tabaco',
    'Servicios de educación': 'Enseñanza'
}[s] ?? s);

export function cesta(gastos, precios) {
    const porGrupo = new Map(precios.map(p => [normalizarGrupo(p.grupo), p]));
    const filas = gastos.map(g => ({ ...g, precio: porGrupo.get(normalizarGrupo(g.categoria)) }));
    const total = filas.reduce((s, f) => s + (Number.isFinite(f.gasto) && f.gasto > 0 ? f.gasto : 0), 0);
    const cubierto = filas.reduce((s, f) => s + (Number.isFinite(f.precio?.var_anual) && f.gasto > 0 ? f.gasto : 0), 0);
    const completa = total > 0 && Math.abs(total - cubierto) < 0.000001 && filas.every(f => Number.isFinite(f.gasto) && f.gasto >= 0);
    const tasa = completa ? filas.reduce((s, f) => s + (f.gasto > 0 ? f.gasto / total * f.precio.var_anual : 0), 0) : null;
    return { filas, total, cobertura: total ? 100 * cubierto / total : 0, tasa, diferencia: tasa == null ? null : total * tasa / 100 };
}

export function periodoComun(filas, codigos) {
    if (!codigos.length) return null;
    const porPeriodo = new Map();
    for (const f of filas) if (codigos.includes(f.cod) && f.valor != null) {
        const p = fechaISO(f.periodo);
        if (!porPeriodo.has(p)) porPeriodo.set(p, new Set());
        porPeriodo.get(p).add(f.cod);
    }
    return [...porPeriodo].filter(([, c]) => c.size === codigos.length).map(([p]) => p).sort().at(-1) ?? null;
}

export function csv(filas) {
    if (!filas.length) return '';
    const keys = Object.keys(filas[0]);
    const cell = v => '"' + String(v ?? '').replace(/"/g, '""') + '"';
    return '\ufeff' + [keys.map(cell).join(','), ...filas.map(f => keys.map(k => cell(f[k])).join(','))].join('\r\n');
}

export function descargarCSV(filas, nombre) {
    const url = URL.createObjectURL(new Blob([csv(filas)], { type: 'text/csv;charset=utf-8' }));
    const a = document.createElement('a'); a.href = url; a.download = nombre + '.csv'; a.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
}

const textos = {
    es: ['Territorio','Categoría','Periodo','Valor','Fuente oficial','Descargar CSV y metadatos','Sin datos para esta selección','Proyección, no observación','Gasto mensual de referencia (€)','Inflación de tu cesta','Simulación con pesos fijos; no es el IPC oficial ni una predicción.','Comparar territorios','Indicador','Último periodo común','No hay un periodo común con datos para todos los territorios.','Añadir territorio','Quitar','Restablecer','Comunidad autónoma','Provincia','Municipio','Comparación sin puntuación global. Cada indicador utiliza su último periodo común.','Datos extraídos','Ver tabla','Copiar enlace','Enlace copiado'],
    en: ['Territory','Category','Period','Value','Official source','Download CSV and metadata','No data for this selection','Projection, not observation','Reference monthly spending (€)','Your basket inflation','Fixed-weight simulation; not official CPI or a forecast.','Compare territories','Indicator','Latest common period','No common period has data for all territories.','Add territory','Remove','Reset','Autonomous community','Province','Municipality','No overall score. Each indicator uses its latest common period.','Data retrieved','View table','Copy link','Link copied'],
    ca: ['Territori','Categoria','Període','Valor','Font oficial','Descarrega CSV i metadades','Sense dades per a aquesta selecció','Projecció, no observació','Despesa mensual de referència (€)','Inflació de la teva cistella','Simulació amb pesos fixos; no és l’IPC oficial ni una predicció.','Compara territoris','Indicador','Últim període comú','No hi ha un període comú amb dades per a tots els territoris.','Afegeix territori','Elimina','Restableix','Comunitat autònoma','Província','Municipi','Comparació sense puntuació global. Cada indicador utilitza el seu últim període comú.','Dades extretes','Mostra la taula','Copia l’enllaç','Enllaç copiat'],
    gl: ['Territorio','Categoría','Período','Valor','Fonte oficial','Descargar CSV e metadatos','Sen datos para esta selección','Proxección, non observación','Gasto mensual de referencia (€)','Inflación da túa cesta','Simulación con pesos fixos; non é o IPC oficial nin unha predición.','Comparar territorios','Indicador','Último período común','Non hai un período común con datos para todos os territorios.','Engadir territorio','Quitar','Restablecer','Comunidade autónoma','Provincia','Municipio','Comparación sen puntuación global. Cada indicador utiliza o seu último período común.','Datos extraídos','Ver táboa','Copiar ligazón','Ligazón copiada'],
    eu: ['Lurraldea','Kategoria','Aldia','Balioa','Iturri ofiziala','Deskargatu CSV eta metadatuak','Ez dago hautaketa honetarako daturik','Proiekzioa, ez behaketa','Hileko erreferentzia-gastua (€)','Zure saskiaren inflazioa','Pisu finkoko simulazioa; ez da KPI ofiziala, ezta iragarpena ere.','Konparatu lurraldeak','Adierazlea','Azken aldi komuna','Ez dago lurralde guztientzako datuak dituen aldi komunik.','Gehitu lurraldea','Kendu','Berrezarri','Autonomia-erkidegoa','Probintzia','Udalerria','Puntuazio orokorrik gabeko konparazioa. Adierazle bakoitzak azken aldi komuna erabiltzen du.','Datuak eskuratuta','Ikusi taula','Kopiatu esteka','Esteka kopiatuta']
};
export const vtexto = (lang, n) => (textos[lang] ?? textos.es)[n];
