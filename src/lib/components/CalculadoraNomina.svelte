<script>
    // Calculadora de la nómina y los impuestos de un asalariado (elaboración propia).
    // Todo se calcula en el navegador con los parámetros legales que le pasa la página desde
    // mother.nomina_escalas, mother.nomina_parametros y mother.nomina_tipos_cotizacion; el
    // método está en docs/elaboracion-propia/nomina.md y debe dar lo mismo que la macro dbt
    // transform/macros/nomina_calculo.sql (que calcula las gráficas fijas de la página).
    //
    // Uso:
    //   <CalculadoraNomina escalas={nomina_escalas} parametros={nomina_parametros}
    //       cotizaciones={nomina_cotizaciones} gastos={gasto_funciones}
    //       distribucion={nomina_distribucion} hogares={nomina_hogares} consumo={nomina_consumo} />
    import { page } from '$app/stores';
    import { IDIOMAS, idiomaDeRuta } from '../i18n.js';

    /** filas de mother.nomina_escalas: anio, cod_ccaa, ccaa, tramo, base_desde_eur, tipo_pct */
    export let escalas = [];
    /** filas de mother.nomina_parametros: anio, cod_ccaa, parametro, valor */
    export let parametros = [];
    /** filas de mother.nomina_tipos_cotizacion: anio, concepto, contrato, tipo_*_pct, desde/hasta_x_base_maxima */
    export let cotizaciones = [];
    /** reparto del gasto público: anio, funcion_cofog, porcentaje_gasto_total */
    export let gastos = [];
    /** mother.nomina_salarios_distribucion de un año, Ambos sexos: cod, nombre, percentiles */
    export let distribucion = [];
    /** mother.nomina_gasto_hogares de un año: orden, ingreso_mensual_desde_eur, gasto_uc_eur */
    export let hogares = [];
    /** fila de mother.nomina_tipo_consumo de España: anio, tipo_implicito_pct */
    export let consumo = [];
    /** salario inicial */
    export let salarioInicial = 30000;

    $: lang = idiomaDeRuta($page.url.pathname);
    $: locale = IDIOMAS[lang]?.locale ?? 'es-ES';

    // ------------------------------------------------------------------ textos
    const TXT = {
        es: {
            titulo: 'Calcula tu nómina', salario: 'Salario bruto anual', ccaa: 'Comunidad de residencia', anio: 'Normativa del año',
            edad: 'Edad', menos65: 'Menos de 65', de65: 'De 65 a 74', mas75: '75 o más', hijos: 'Hijos', menores3: 'De ellos, menores de 3 años',
            compartidos: 'Los hijos se reparten con el otro progenitor (mínimo al 50 %)', contrato: 'Contrato', indefinido: 'Indefinido', temporal: 'Temporal',
            neto: 'Salario neto', netoMes12: 'al mes en 12 pagas', netoMes14: 'en 14 pagas', coste: 'Coste para la empresa', cotEmp: 'Cotizaciones de la empresa',
            cotTrab: 'Tus cotizaciones', irpf: 'IRPF', irpfEst: 'parte estatal', irpfAut: 'parte autonómica', dedSmi: 'deducción por rendimientos del trabajo',
            tipoEfectivo: 'Tipo efectivo (IRPF y cotizaciones sobre el bruto)', cuna: 'Cuña fiscal (impuestos y cotizaciones sobre el coste laboral)',
            marginal: 'De cada 100 € más que pague la empresa, te llegan', reparto: '¿Cómo se reparte lo que cuesta tu trabajo?',
            detalle: 'Detalle de las cotizaciones', concepto: 'Concepto', empresa: 'Empresa', trabajador: 'Trabajador',
            irpfDetalle: 'Cálculo del IRPF', rnPrevio: 'Rendimiento neto (bruto menos tus cotizaciones)', otrosGastos: 'Otros gastos deducibles',
            reduccion: 'Reducción por rendimientos del trabajo', baseLiq: 'Base liquidable', minimo: 'Mínimo personal y familiar (estatal / autonómico)',
            cuotaEst: 'Cuota estatal', cuotaAut: 'Cuota autonómica', cuotaLiq: 'IRPF a pagar',
            indirectos: 'IVA e impuestos especiales (aproximación)',
            indirectosTxt: 'Un hogar con ingresos netos de {tramo} gasta de media {gasto} al año por unidad de consumo (INE, EPF {anioEpf}); para tu hogar ({uc} unidades de consumo) serían unos {gastoHogar}. Con un tipo implícito de los impuestos sobre el consumo del {tipo} % ({anioCons}), pagarías unos {imp} al año en IVA e impuestos especiales.',
            aproximacion: 'Es una estimación gruesa: depende de lo que consumas, de si ahorras y de quién más vive en tu casa.',
            total: 'Todo lo que pagas, directa e indirectamente', totalTxt: 'Sumando las cotizaciones (las tuyas y las de la empresa), el IRPF y la estimación del IVA y los especiales:',
            destino: '¿A qué se destina?', destinoTxt: 'Si se reparte con la misma estructura que el gasto de todas las administraciones públicas en {anio} (Eurostat, COFOG):',
            posicion: '¿Dónde queda tu salario?', posicionTxt: 'Ganas más que aproximadamente el {p} % de los asalariados de {ambito} (INE, Encuesta Anual de Estructura Salarial {anio}).',
            posicionBaja: 'Ganas menos que el 10 % de los asalariados que menos cobran de {ambito} (INE, Encuesta Anual de Estructura Salarial {anio}).',
            posicionAlta: 'Ganas más que el 90 % de los asalariados de {ambito} (INE, Encuesta Anual de Estructura Salarial {anio}).',
            media: 'Salario medio', mediana: 'Salario mediano', tuyo: 'Tu salario', p10: 'Percentil 10', p90: 'Percentil 90',
            smiAviso: 'Por debajo del salario mínimo anual a jornada completa: se entiende jornada parcial (la base de cotización es el salario).',
            supuestos: 'Supuestos: declaración individual, solo rentas del trabajo de un pagador, sin discapacidad ni ascendientes a cargo, sin deducciones autonómicas ni planes de pensiones; accidentes de trabajo con la tarifa de oficinas (1 %). País Vasco y Navarra tienen IRPF foral y no se calculan. Es el impuesto anual que sale en la declaración, no la retención mensual de la nómina.',
            elaboracion: 'Elaboración propia con los parámetros del Manual práctico de Renta de la AEAT y las Órdenes de cotización (BOE).',
            anual: 'al año', mes: 'al mes', ninguno: 'Ninguno', personas: 'unidades de consumo'
        },
        en: {
            titulo: 'Work out your payslip', salario: 'Gross annual salary', ccaa: 'Region of residence', anio: 'Rules for year',
            edad: 'Age', menos65: 'Under 65', de65: '65 to 74', mas75: '75 or over', hijos: 'Children', menores3: 'Of whom, under 3',
            compartidos: 'Children shared with the other parent (50 % allowance)', contrato: 'Contract', indefinido: 'Permanent', temporal: 'Temporary',
            neto: 'Net salary', netoMes12: 'a month in 12 payments', netoMes14: 'in 14 payments', coste: 'Cost to the employer', cotEmp: 'Employer contributions',
            cotTrab: 'Your contributions', irpf: 'Income tax (IRPF)', irpfEst: 'central government part', irpfAut: 'regional part', dedSmi: 'earned income tax credit',
            tipoEfectivo: 'Effective rate (income tax and contributions over gross)', cuna: 'Tax wedge (taxes and contributions over labour cost)',
            marginal: 'Of every extra €100 your employer pays, you get', reparto: 'How is the cost of your job split?',
            detalle: 'Social security contributions in detail', concepto: 'Item', empresa: 'Employer', trabajador: 'Employee',
            irpfDetalle: 'Income tax calculation', rnPrevio: 'Net earnings (gross minus your contributions)', otrosGastos: 'Other deductible expenses',
            reduccion: 'Earned income reduction', baseLiq: 'Taxable base', minimo: 'Personal and family allowance (central / regional)',
            cuotaEst: 'Central government tax', cuotaAut: 'Regional tax', cuotaLiq: 'Income tax payable',
            indirectos: 'VAT and excise duties (estimate)',
            indirectosTxt: 'A household with net income of {tramo} spends on average {gasto} a year per consumption unit (INE, Household Budget Survey {anioEpf}); for your household ({uc} consumption units) that would be about {gastoHogar}. With an implicit tax rate on consumption of {tipo} % ({anioCons}), you would pay about {imp} a year in VAT and excise duties.',
            aproximacion: 'This is a rough estimate: it depends on what you buy, whether you save and who else lives in your home.',
            total: 'Everything you pay, directly and indirectly', totalTxt: 'Adding up contributions (yours and your employer\'s), income tax and the VAT and excise estimate:',
            destino: 'Where does it go?', destinoTxt: 'If it is split like the spending of all public administrations in {anio} (Eurostat, COFOG):',
            posicion: 'Where does your salary stand?', posicionTxt: 'You earn more than roughly {p} % of employees in {ambito} (INE, Annual Wage Structure Survey {anio}).',
            posicionBaja: 'You are among the lowest-paid 10 % of employees in {ambito} (INE, Annual Wage Structure Survey {anio}).',
            posicionAlta: 'You earn more than 90 % of employees in {ambito} (INE, Annual Wage Structure Survey {anio}).',
            media: 'Average salary', mediana: 'Median salary', tuyo: 'Your salary', p10: '10th percentile', p90: '90th percentile',
            smiAviso: 'Below the full-time annual minimum wage: part-time work is assumed (the contribution base is the salary).',
            supuestos: 'Assumptions: individual return, only employment income from one payer, no disability or dependent parents, no regional tax credits or pension plans; workplace accident rate for office work (1 %). The Basque Country and Navarre have their own income tax and are not covered. This is the annual tax in the return, not the monthly withholding.',
            elaboracion: 'Own calculation with the parameters of the Tax Agency (AEAT) Income Tax Manual and the contribution Orders (BOE).',
            anual: 'a year', mes: 'a month', ninguno: 'None', personas: 'consumption units'
        },
        ca: {
            titulo: 'Calcula la teva nòmina', salario: 'Salari brut anual', ccaa: 'Comunitat de residència', anio: 'Normativa de l\'any',
            edad: 'Edat', menos65: 'Menys de 65', de65: 'De 65 a 74', mas75: '75 o més', hijos: 'Fills', menores3: 'D\'ells, menors de 3 anys',
            compartidos: 'Els fills es reparteixen amb l\'altre progenitor (mínim al 50 %)', contrato: 'Contracte', indefinido: 'Indefinit', temporal: 'Temporal',
            neto: 'Salari net', netoMes12: 'al mes en 12 pagues', netoMes14: 'en 14 pagues', coste: 'Cost per a l\'empresa', cotEmp: 'Cotitzacions de l\'empresa',
            cotTrab: 'Les teves cotitzacions', irpf: 'IRPF', irpfEst: 'part estatal', irpfAut: 'part autonòmica', dedSmi: 'deducció per rendiments del treball',
            tipoEfectivo: 'Tipus efectiu (IRPF i cotitzacions sobre el brut)', cuna: 'Falca fiscal (impostos i cotitzacions sobre el cost laboral)',
            marginal: 'De cada 100 € més que pagui l\'empresa, et arriben', reparto: 'Com es reparteix el que costa la teva feina?',
            detalle: 'Detall de les cotitzacions', concepto: 'Concepte', empresa: 'Empresa', trabajador: 'Treballador',
            irpfDetalle: 'Càlcul de l\'IRPF', rnPrevio: 'Rendiment net (brut menys les teves cotitzacions)', otrosGastos: 'Altres despeses deduïbles',
            reduccion: 'Reducció per rendiments del treball', baseLiq: 'Base liquidable', minimo: 'Mínim personal i familiar (estatal / autonòmic)',
            cuotaEst: 'Quota estatal', cuotaAut: 'Quota autonòmica', cuotaLiq: 'IRPF a pagar',
            indirectos: 'IVA i impostos especials (aproximació)',
            indirectosTxt: 'Una llar amb ingressos nets de {tramo} gasta de mitjana {gasto} l\'any per unitat de consum (INE, EPF {anioEpf}); per a la teva llar ({uc} unitats de consum) serien uns {gastoHogar}. Amb un tipus implícit dels impostos sobre el consum del {tipo} % ({anioCons}), pagaries uns {imp} l\'any en IVA i impostos especials.',
            aproximacion: 'És una estimació grollera: depèn del que consumeixis, de si estalvies i de qui més viu a casa teva.',
            total: 'Tot el que pagues, directament i indirectament', totalTxt: 'Sumant les cotitzacions (les teves i les de l\'empresa), l\'IRPF i l\'estimació de l\'IVA i els especials:',
            destino: 'A què es destina?', destinoTxt: 'Si es reparteix amb la mateixa estructura que la despesa de totes les administracions públiques el {anio} (Eurostat, COFOG):',
            posicion: 'On queda el teu salari?', posicionTxt: 'Guanyes més que aproximadament el {p} % dels assalariats de {ambito} (INE, Enquesta Anual d\'Estructura Salarial {anio}).',
            posicionBaja: 'Ets entre el 10 % d\'assalariats que menys cobren de {ambito} (INE, Enquesta Anual d\'Estructura Salarial {anio}).',
            posicionAlta: 'Guanyes més que el 90 % dels assalariats de {ambito} (INE, Enquesta Anual d\'Estructura Salarial {anio}).',
            media: 'Salari mitjà', mediana: 'Salari medià', tuyo: 'El teu salari', p10: 'Percentil 10', p90: 'Percentil 90',
            smiAviso: 'Per sota del salari mínim anual a jornada completa: s\'entén jornada parcial (la base de cotització és el salari).',
            supuestos: 'Supòsits: declaració individual, només rendes del treball d\'un pagador, sense discapacitat ni ascendents a càrrec, sense deduccions autonòmiques ni plans de pensions; accidents de treball amb la tarifa d\'oficines (1 %). El País Basc i Navarra tenen IRPF foral i no es calculen. És l\'impost anual de la declaració, no la retenció mensual de la nòmina.',
            elaboracion: 'Elaboració pròpia amb els paràmetres del Manual pràctic de Renda de l\'AEAT i les Ordres de cotització (BOE).',
            anual: 'l\'any', mes: 'al mes', ninguno: 'Cap', personas: 'unitats de consum'
        },
        gl: {
            titulo: 'Calcula a túa nómina', salario: 'Salario bruto anual', ccaa: 'Comunidade de residencia', anio: 'Normativa do ano',
            edad: 'Idade', menos65: 'Menos de 65', de65: 'De 65 a 74', mas75: '75 ou máis', hijos: 'Fillos', menores3: 'Deles, menores de 3 anos',
            compartidos: 'Os fillos repártense co outro proxenitor (mínimo ao 50 %)', contrato: 'Contrato', indefinido: 'Indefinido', temporal: 'Temporal',
            neto: 'Salario neto', netoMes12: 'ao mes en 12 pagas', netoMes14: 'en 14 pagas', coste: 'Custo para a empresa', cotEmp: 'Cotizacións da empresa',
            cotTrab: 'As túas cotizacións', irpf: 'IRPF', irpfEst: 'parte estatal', irpfAut: 'parte autonómica', dedSmi: 'dedución por rendementos do traballo',
            tipoEfectivo: 'Tipo efectivo (IRPF e cotizacións sobre o bruto)', cuna: 'Cuña fiscal (impostos e cotizacións sobre o custo laboral)',
            marginal: 'De cada 100 € máis que pague a empresa, chéganche', reparto: 'Como se reparte o que custa o teu traballo?',
            detalle: 'Detalle das cotizacións', concepto: 'Concepto', empresa: 'Empresa', trabajador: 'Traballador',
            irpfDetalle: 'Cálculo do IRPF', rnPrevio: 'Rendemento neto (bruto menos as túas cotizacións)', otrosGastos: 'Outros gastos deducibles',
            reduccion: 'Redución por rendementos do traballo', baseLiq: 'Base liquidable', minimo: 'Mínimo persoal e familiar (estatal / autonómico)',
            cuotaEst: 'Cota estatal', cuotaAut: 'Cota autonómica', cuotaLiq: 'IRPF que pagar',
            indirectos: 'IVE e impostos especiais (aproximación)',
            indirectosTxt: 'Un fogar con ingresos netos de {tramo} gasta de media {gasto} ao ano por unidade de consumo (INE, EPF {anioEpf}); para o teu fogar ({uc} unidades de consumo) serían uns {gastoHogar}. Cun tipo implícito dos impostos sobre o consumo do {tipo} % ({anioCons}), pagarías uns {imp} ao ano en IVE e impostos especiais.',
            aproximacion: 'É unha estimación grosa: depende do que consumas, de se aforras e de quen máis vive na túa casa.',
            total: 'Todo o que pagas, directa e indirectamente', totalTxt: 'Sumando as cotizacións (as túas e as da empresa), o IRPF e a estimación do IVE e os especiais:',
            destino: 'A que se destina?', destinoTxt: 'Se se reparte coa mesma estrutura que o gasto de todas as administracións públicas en {anio} (Eurostat, COFOG):',
            posicion: 'Onde queda o teu salario?', posicionTxt: 'Gañas máis ca aproximadamente o {p} % dos asalariados de {ambito} (INE, Enquisa Anual de Estrutura Salarial {anio}).',
            posicionBaja: 'Estás entre o 10 % de asalariados que menos cobran de {ambito} (INE, Enquisa Anual de Estrutura Salarial {anio}).',
            posicionAlta: 'Gañas máis ca o 90 % dos asalariados de {ambito} (INE, Enquisa Anual de Estrutura Salarial {anio}).',
            media: 'Salario medio', mediana: 'Salario mediano', tuyo: 'O teu salario', p10: 'Percentil 10', p90: 'Percentil 90',
            smiAviso: 'Por baixo do salario mínimo anual a xornada completa: enténdese xornada parcial (a base de cotización é o salario).',
            supuestos: 'Supostos: declaración individual, só rendas do traballo dun pagador, sen discapacidade nin ascendentes a cargo, sen deducións autonómicas nin plans de pensións; accidentes de traballo coa tarifa de oficinas (1 %). O País Vasco e Navarra teñen IRPF foral e non se calculan. É o imposto anual da declaración, non a retención mensual da nómina.',
            elaboracion: 'Elaboración propia cos parámetros do Manual práctico de Renda da AEAT e as Ordes de cotización (BOE).',
            anual: 'ao ano', mes: 'ao mes', ninguno: 'Ningún', personas: 'unidades de consumo'
        },
        eu: {
            titulo: 'Kalkulatu zure nomina', salario: 'Urteko soldata gordina', ccaa: 'Bizilekuko erkidegoa', anio: 'Urteko araudia',
            edad: 'Adina', menos65: '65 baino gutxiago', de65: '65etik 74ra', mas75: '75 edo gehiago', hijos: 'Seme-alabak', menores3: 'Horietatik, 3 urtez azpikoak',
            compartidos: 'Seme-alabak beste gurasoarekin banatzen dira (gutxienekoa % 50ean)', contrato: 'Kontratua', indefinido: 'Mugagabea', temporal: 'Aldi baterakoa',
            neto: 'Soldata garbia', netoMes12: 'hilean 12 ordainketatan', netoMes14: '14 ordainketatan', coste: 'Enpresarentzako kostua', cotEmp: 'Enpresaren kotizazioak',
            cotTrab: 'Zure kotizazioak', irpf: 'PFEZ (IRPF)', irpfEst: 'estatuko zatia', irpfAut: 'erkidegoko zatia', dedSmi: 'lanaren etekinengatiko kenkaria',
            tipoEfectivo: 'Tasa efektiboa (PFEZ eta kotizazioak gordinaren gainean)', cuna: 'Zerga-ziria (zergak eta kotizazioak lan-kostuaren gainean)',
            marginal: 'Enpresak ordaintzen duen 100 € gehigarri bakoitzetik, zuri iristen zaizkizu', reparto: 'Nola banatzen da zure lanak kostatzen duena?',
            detalle: 'Kotizazioen xehetasuna', concepto: 'Kontzeptua', empresa: 'Enpresa', trabajador: 'Langilea',
            irpfDetalle: 'PFEZaren kalkulua', rnPrevio: 'Etekin garbia (gordina ken zure kotizazioak)', otrosGastos: 'Beste gastu kengarri batzuk',
            reduccion: 'Lanaren etekinengatiko murrizketa', baseLiq: 'Oinarri likidagarria', minimo: 'Gutxieneko pertsonala eta familiarra (estatukoa / erkidegokoa)',
            cuotaEst: 'Estatuko kuota', cuotaAut: 'Erkidegoko kuota', cuotaLiq: 'Ordaindu beharreko PFEZ',
            indirectos: 'BEZa eta zerga bereziak (hurbilketa)',
            indirectosTxt: '{tramo}ko diru-sarrera garbiak dituen etxe batek, batez beste, {gasto} gastatzen ditu urtean kontsumo-unitateko (INE, EPF {anioEpf}); zure etxerako ({uc} kontsumo-unitate) {gastoHogar} inguru izango lirateke. Kontsumoaren gaineko zergen tasa inplizitua % {tipo} izanik ({anioCons}), {imp} inguru ordainduko zenituzke urtean BEZetan eta zerga berezietan.',
            aproximacion: 'Kalkulu zakarra da: zer kontsumitzen duzun, aurrezten duzun eta etxean beste nor bizi den araberakoa da.',
            total: 'Ordaintzen duzun guztia, zuzenean eta zeharka', totalTxt: 'Kotizazioak (zureak eta enpresarenak), PFEZ eta BEZaren eta berezien kalkulua batuta:',
            destino: 'Zertara bideratzen da?', destinoTxt: 'Administrazio publiko guztien {anio}ko gastuaren egitura berarekin banatzen bada (Eurostat, COFOG):',
            posicion: 'Non dago zure soldata?', posicionTxt: '{ambito}ko soldatapekoen % {p} inguruk baino gehiago irabazten duzu (INE, Soldata Egituraren Urteko Inkesta {anio}).',
            posicionBaja: '{ambito}ko soldata txikienak dituzten soldatapekoen % 10aren artean zaude (INE, Soldata Egituraren Urteko Inkesta {anio}).',
            posicionAlta: '{ambito}ko soldatapekoen % 90ek baino gehiago irabazten duzu (INE, Soldata Egituraren Urteko Inkesta {anio}).',
            media: 'Batez besteko soldata', mediana: 'Soldata mediana', tuyo: 'Zure soldata', p10: '10. pertzentila', p90: '90. pertzentila',
            smiAviso: 'Lanaldi osoko urteko gutxieneko soldataren azpitik: lanaldi partziala dela ulertzen da (kotizazio-oinarria soldata da).',
            supuestos: 'Suposizioak: banakako aitorpena, ordaintzaile bakarraren lan-etekinak soilik, ezintasunik eta ardurapeko aurrekoik gabe, erkidegoko kenkaririk eta pentsio-planik gabe; lan-istripuak bulegoetako tarifarekin (% 1). Euskadik eta Nafarroak foru-PFEZa dute eta ez dira kalkulatzen. Aitorpeneko urteko zerga da, ez nominako hileko atxikipena.',
            elaboracion: 'Egileak egina, AEATren Errenta Eskuliburu praktikoaren eta kotizazio-aginduen (BOE) parametroekin.',
            anual: 'urtean', mes: 'hilean', ninguno: 'Bat ere ez', personas: 'kontsumo-unitate'
        }
    };
    // Nombres de las funciones de gasto (vienen en castellano de mother.cuentas_gastos)
    const FUNCIONES = {
        en: { 'Protección Social y Pensiones': 'Social protection and pensions', 'Sanidad Pública': 'Public health', 'Educación': 'Education',
            'Servicios Públicos Generales': 'General public services', 'Intereses de la Deuda': 'Interest on the debt', 'Asuntos Económicos y Transporte': 'Economic affairs and transport',
            'Orden Público y Seguridad': 'Public order and safety', 'Defensa': 'Defence', 'Vivienda y Medio Ambiente': 'Housing and environment', 'Cultura, Ocio y Religión': 'Culture, recreation and religion' },
        ca: { 'Protección Social y Pensiones': 'Protecció social i pensions', 'Sanidad Pública': 'Sanitat pública', 'Educación': 'Educació',
            'Servicios Públicos Generales': 'Serveis públics generals', 'Intereses de la Deuda': 'Interessos del deute', 'Asuntos Económicos y Transporte': 'Afers econòmics i transport',
            'Orden Público y Seguridad': 'Ordre públic i seguretat', 'Defensa': 'Defensa', 'Vivienda y Medio Ambiente': 'Habitatge i medi ambient', 'Cultura, Ocio y Religión': 'Cultura, lleure i religió' },
        gl: { 'Protección Social y Pensiones': 'Protección social e pensións', 'Sanidad Pública': 'Sanidade pública', 'Educación': 'Educación',
            'Servicios Públicos Generales': 'Servizos públicos xerais', 'Intereses de la Deuda': 'Xuros da débeda', 'Asuntos Económicos y Transporte': 'Asuntos económicos e transporte',
            'Orden Público y Seguridad': 'Orde pública e seguridade', 'Defensa': 'Defensa', 'Vivienda y Medio Ambiente': 'Vivenda e medio ambiente', 'Cultura, Ocio y Religión': 'Cultura, lecer e relixión' },
        eu: { 'Protección Social y Pensiones': 'Gizarte-babesa eta pentsioak', 'Sanidad Pública': 'Osasun publikoa', 'Educación': 'Hezkuntza',
            'Servicios Públicos Generales': 'Zerbitzu publiko orokorrak', 'Intereses de la Deuda': 'Zorraren interesak', 'Asuntos Económicos y Transporte': 'Gai ekonomikoak eta garraioa',
            'Orden Público y Seguridad': 'Ordena publikoa eta segurtasuna', 'Defensa': 'Defentsa', 'Vivienda y Medio Ambiente': 'Etxebizitza eta ingurumena', 'Cultura, Ocio y Religión': 'Kultura, aisia eta erlijioa' }
    };
    const CONCEPTOS = {
        es: { contingencias_comunes: 'Contingencias comunes', desempleo: 'Desempleo', fogasa: 'Fondo de Garantía Salarial', formacion_profesional: 'Formación profesional', at_ep: 'Accidentes de trabajo', mei: 'Mecanismo de equidad intergeneracional', solidaridad: 'Cotización de solidaridad' },
        en: { contingencias_comunes: 'Common contingencies', desempleo: 'Unemployment', fogasa: 'Wage Guarantee Fund', formacion_profesional: 'Vocational training', at_ep: 'Workplace accidents', mei: 'Intergenerational equity mechanism', solidaridad: 'Solidarity contribution' },
        ca: { contingencias_comunes: 'Contingències comunes', desempleo: 'Atur', fogasa: 'Fons de Garantia Salarial', formacion_profesional: 'Formació professional', at_ep: 'Accidents de treball', mei: 'Mecanisme d\'equitat intergeneracional', solidaridad: 'Cotització de solidaritat' },
        gl: { contingencias_comunes: 'Continxencias comúns', desempleo: 'Desemprego', fogasa: 'Fondo de Garantía Salarial', formacion_profesional: 'Formación profesional', at_ep: 'Accidentes de traballo', mei: 'Mecanismo de equidade interxeracional', solidaridad: 'Cotización de solidariedade' },
        eu: { contingencias_comunes: 'Continxentzia arruntak', desempleo: 'Langabezia', fogasa: 'Soldata Bermatzeko Funtsa', formacion_profesional: 'Lanbide-heziketa', at_ep: 'Lan-istripuak', mei: 'Belaunaldien arteko ekitate-mekanismoa', solidaridad: 'Elkartasun-kotizazioa' }
    };
    $: T = TXT[lang] ?? TXT.es;
    const tf = (s, vars) => s.replace(/\{(\w+)\}/g, (m, k) => (k in vars ? String(vars[k]) : m));
    $: nombreFuncion = (f) => FUNCIONES[lang]?.[f] ?? f;
    $: nombreConcepto = (c) => (CONCEPTOS[lang] ?? CONCEPTOS.es)[c] ?? c;
    $: eur = (v, dec = 0) => v == null || isNaN(v) ? '–' : Number(v).toLocaleString(locale, { maximumFractionDigits: dec, minimumFractionDigits: dec }) + ' €';
    $: pct = (v, dec = 1) => v == null || isNaN(v) ? '–' : Number(v).toLocaleString(locale, { maximumFractionDigits: dec, minimumFractionDigits: dec }) + ' %';

    // ------------------------------------------------------------------ estado
    let salario = salarioInicial;
    let ccaa = '';
    let anio = null;
    let edad = 'menos65';
    let hijos = 0;
    let menores3 = 0;
    let compartidos = true;
    let contrato = 'indefinido';

    $: E = Array.from(escalas ?? []);
    $: P = Array.from(parametros ?? []);
    $: C = Array.from(cotizaciones ?? []);
    $: anios = [...new Set(E.map((e) => Number(e.anio)))].sort((a, b) => b - a);
    $: if (anio == null && anios.length) anio = anios[0];
    $: comunidades = [...new Map(E.filter((e) => e.cod_ccaa !== '00').map((e) => [e.cod_ccaa, e.ccaa])).entries()]
        .map(([cod, nombre]) => ({ cod, nombre })).sort((a, b) => a.nombre.localeCompare(b.nombre, 'es'));
    $: if (!ccaa && comunidades.length) ccaa = comunidades[0].cod;
    $: if (menores3 > hijos) menores3 = hijos;

    // ------------------------------------------------------------------ cálculo
    function param(a, cod, nombre) {
        const f = P.find((p) => Number(p.anio) === a && p.cod_ccaa === cod && p.parametro === nombre);
        return f ? Number(f.valor) : null;
    }
    // parámetro de la comunidad o, si no lo tiene, el estatal
    const paramCcaa = (a, cod, nombre) => param(a, cod, nombre) ?? param(a, '00', nombre);

    function escala(a, cod, base) {
        const tramos = E.filter((e) => Number(e.anio) === a && e.cod_ccaa === cod).sort((x, y) => x.tramo - y.tramo);
        let cuota = 0;
        tramos.forEach((t, i) => {
            const desde = Number(t.base_desde_eur);
            const hasta = i + 1 < tramos.length ? Number(tramos[i + 1].base_desde_eur) : Infinity;
            cuota += Math.max(0, Math.min(base, hasta) - desde) * Number(t.tipo_pct) / 100;
        });
        return cuota;
    }

    function minimo(a, cod) {
        const g = (n) => paramCcaa(a, cod, n) ?? 0;
        let m = edad !== 'menos65' ? (param(a, cod, 'minimo_contribuyente_mayor65') ?? g('minimo_contribuyente')) : g('minimo_contribuyente');
        if (edad !== 'menos65') m += g('incremento_mayor65');
        if (edad === 'mas75') m += g('incremento_mayor75');
        let desc = 0;
        for (let i = 1; i <= hijos; i++) desc += g(`minimo_descendiente_${Math.min(i, 4)}`);
        desc += menores3 * g('incremento_descendiente_menor3');
        return m + (compartidos ? desc / 2 : desc);
    }

    function calcular(bruto, a, cod) {
        if (!a || !cod || !(bruto > 0)) return null;
        const baseMax = 12 * (param(a, '00', 'ss_base_maxima_mes') ?? 0);
        const base = Math.min(bruto, baseMax);
        const filas = [];
        let cotEmp = 0, cotTrab = 0;
        for (const c of C.filter((c) => Number(c.anio) === a)) {
            let importeBase;
            if (c.concepto === 'solidaridad') {
                const desde = Number(c.desde_x_base_maxima) * baseMax;
                const hasta = c.hasta_x_base_maxima == null ? Infinity : Number(c.hasta_x_base_maxima) * baseMax;
                importeBase = Math.max(0, Math.min(bruto, hasta) - desde);
            } else if (c.contrato === 'todos' || c.contrato === contrato) {
                importeBase = base;
            } else continue;
            const e = importeBase * Number(c.tipo_empresa_pct) / 100;
            const t = importeBase * Number(c.tipo_trabajador_pct) / 100;
            cotEmp += e; cotTrab += t;
            const previa = filas.find((f) => f.concepto === c.concepto);
            if (previa) { previa.empresa += e; previa.trabajador += t; }
            else filas.push({ concepto: c.concepto, empresa: e, trabajador: t, tipoEmp: Number(c.tipo_empresa_pct), tipoTrab: Number(c.tipo_trabajador_pct) });
        }
        // IRPF
        const rnPrevio = bruto - cotTrab;
        const limite = param(a, '00', 'red_trabajo_limite') ?? 0;
        let reduccion = 0;
        if (rnPrevio < limite) {
            const tramos = [];
            for (let i = 1; i <= 5; i++) {
                const d = param(a, '00', `red_trabajo_t${i}_desde`);
                if (d == null) break;
                tramos.push({ desde: d, importe: param(a, '00', `red_trabajo_t${i}_importe`), pendiente: param(a, '00', `red_trabajo_t${i}_pendiente`) });
            }
            const t = tramos.filter((x) => x.desde <= rnPrevio).sort((x, y) => y.desde - x.desde)[0];
            if (t) reduccion = Math.max(0, t.importe - t.pendiente * (rnPrevio - t.desde));
        }
        const otros = param(a, '00', 'otros_gastos_trabajo') ?? 0;
        const baseLiq = Math.max(0, rnPrevio - otros - reduccion);
        const minEst = minimo(a, '00');
        const minAut = minimo(a, cod);
        const cuotaEst = escala(a, '00', baseLiq) - escala(a, '00', Math.min(minEst, baseLiq));
        const cuotaAut = escala(a, cod, baseLiq) - escala(a, cod, Math.min(minAut, baseLiq));
        let ded = 0;
        const smi = param(a, '00', 'ded_smi_importe');
        if (smi != null) {
            const desde = param(a, '00', 'ded_smi_desde'), hasta = param(a, '00', 'ded_smi_hasta'), pend = param(a, '00', 'ded_smi_pendiente');
            ded = bruto >= hasta ? 0 : bruto < desde ? smi : smi - pend * (bruto - desde);
            ded = Math.min(ded, cuotaEst + cuotaAut);
        }
        const irpf = Math.max(0, cuotaEst + cuotaAut - ded);
        const neto = bruto - cotTrab - irpf;
        const coste = bruto + cotEmp;
        return { bruto, base, filas, cotEmp, cotTrab, rnPrevio, otros, reduccion, baseLiq, minEst, minAut, cuotaEst, cuotaAut, ded, irpf, neto, coste,
            smiAnual: 14 * ((param(a, '00', 'ss_base_minima_mes') ?? 0) * 12 / 14) };
    }

    $: r = (E.length, P.length, C.length, edad, hijos, menores3, compartidos, contrato, calcular(Number(salario), anio, ccaa));
    $: r2 = (r, calcular(Number(salario) + 100, anio, ccaa));
    // de cada 100 € más de coste laboral, cuánto llega en neto
    $: marginal = r && r2 ? 100 * (r2.neto - r.neto) / (r2.coste - r.coste) : null;

    // ------------------------------------------------------------------ indirectos (EPF)
    $: H = Array.from(hogares ?? []).filter((h) => Number(h.orden) > 0).sort((a, b) => a.orden - b.orden);
    $: consumoEs = Array.from(consumo ?? [])[0];
    $: uc = 1 + 0.3 * hijos;
    $: tramoEpf = r ? H.filter((h) => r.neto / 12 >= Number(h.ingreso_mensual_desde_eur)).slice(-1)[0] : null;
    $: gastoHogar = tramoEpf ? Math.min(Number(tramoEpf.gasto_uc_eur) * uc, r.neto) : null;
    $: indirectos = gastoHogar != null && consumoEs ? gastoHogar * Number(consumoEs.tipo_implicito_pct) / 100 : null;
    $: nombreTramo = (h) => h.ingreso_mensual_hasta_eur == null
        ? `≥ ${eur(h.ingreso_mensual_desde_eur)} ${T.mes}`
        : `${eur(h.ingreso_mensual_desde_eur)}–${eur(Number(h.ingreso_mensual_hasta_eur) - 1)} ${T.mes}`;

    // ------------------------------------------------------------------ total y destino
    $: total = r ? r.cotEmp + r.cotTrab + r.irpf + (indirectos ?? 0) : null;
    $: G = Array.from(gastos ?? []).filter((g) => g.porcentaje_gasto_total != null).sort((a, b) => b.porcentaje_gasto_total - a.porcentaje_gasto_total);
    $: sumaG = G.reduce((s, g) => s + Number(g.porcentaje_gasto_total), 0);
    $: anioGastos = G[0]?.anio;

    // ------------------------------------------------------------------ posición en la distribución
    $: D = Array.from(distribucion ?? []);
    function posicion(fila, s) {
        if (!fila) return null;
        const puntos = [[10, fila.percentil_10_eur], [25, fila.percentil_25_eur], [50, fila.mediana_eur], [75, fila.percentil_75_eur], [90, fila.percentil_90_eur]]
            .map(([p, v]) => [p, Number(v)]);
        if (s < puntos[0][1]) return { tipo: 'baja' };
        if (s >= puntos[4][1]) return { tipo: 'alta' };
        for (let i = 0; i < 4; i++) {
            const [p0, v0] = puntos[i], [p1, v1] = puntos[i + 1];
            if (s >= v0 && s < v1) return { tipo: 'medio', p: Math.round(p0 + (p1 - p0) * (s - v0) / (v1 - v0)) };
        }
        return null;
    }
    $: filaEs = D.find((d) => d.cod === '00');
    $: filaCcaa = D.find((d) => d.cod === ccaa);
    $: posEs = r ? posicion(filaEs, r.bruto) : null;
    $: posCcaa = r ? posicion(filaCcaa, r.bruto) : null;
    $: textoPos = (pos, fila) => !pos || !fila ? '' :
        tf(pos.tipo === 'baja' ? T.posicionBaja : pos.tipo === 'alta' ? T.posicionAlta : T.posicionTxt, { p: pos.p, ambito: fila.nombre, anio: fila.anio });
    // escala de la barra de distribución
    $: maxEscala = filaEs ? Math.max(Number(filaEs.percentil_90_eur) * 1.25, (r?.bruto ?? 0) * 1.05) : 1;
    $: x = (v) => Math.min(100, 100 * Number(v) / maxEscala);

    // segmentos de la barra del coste laboral
    $: segmentos = r ? [
        { k: T.neto, v: r.neto, c: 'var(--sf-topic-color, var(--sf-accent))' },
        { k: T.irpf, v: r.irpf, c: '#d97706' },
        { k: T.cotTrab, v: r.cotTrab, c: '#7c3aed' },
        { k: T.cotEmp, v: r.cotEmp, c: '#64748b' }
    ] : [];

    const caja = 'rounded-xl border border-[var(--sf-border)] bg-[var(--sf-bg-card)] p-4 shadow-xs sm:p-5';
    const campo = 'w-full rounded-lg border border-gray-300 dark:border-gray-700 bg-white dark:bg-gray-900 px-3 py-2 text-sm text-gray-900 dark:text-white';
    const etiqueta = 'mb-1 block text-xs font-bold uppercase tracking-wider text-gray-500 dark:text-gray-400';
</script>

<section class="not-prose my-6 space-y-4" aria-label={T.titulo}>
    <!-- Datos de entrada -->
    <div class="{caja} border-t-[3px] border-t-[var(--sf-topic-color,var(--sf-accent))]">
        <h3 class="mb-3 text-lg font-bold text-gray-900 dark:text-white">{T.titulo}</h3>
        <div class="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <label class="block sm:col-span-2">
                <span class={etiqueta}>{T.salario}</span>
                <div class="flex items-center gap-3">
                    <input type="number" min="1000" max="1000000" step="500" bind:value={salario} class="{campo} max-w-[10rem] tabular-nums" />
                    <input type="range" min="12000" max="200000" step="500" bind:value={salario} class="w-full accent-[var(--sf-accent)]" aria-label={T.salario} />
                </div>
            </label>
            <label class="block">
                <span class={etiqueta}>{T.ccaa}</span>
                <select class={campo} bind:value={ccaa}>
                    {#each comunidades as c (c.cod)}<option value={c.cod}>{c.nombre}</option>{/each}
                </select>
            </label>
            <label class="block">
                <span class={etiqueta}>{T.anio}</span>
                <select class={campo} bind:value={anio}>
                    {#each anios as a}<option value={a}>{a}</option>{/each}
                </select>
            </label>
            <label class="block">
                <span class={etiqueta}>{T.edad}</span>
                <select class={campo} bind:value={edad}>
                    <option value="menos65">{T.menos65}</option>
                    <option value="de65">{T.de65}</option>
                    <option value="mas75">{T.mas75}</option>
                </select>
            </label>
            <label class="block">
                <span class={etiqueta}>{T.contrato}</span>
                <select class={campo} bind:value={contrato}>
                    <option value="indefinido">{T.indefinido}</option>
                    <option value="temporal">{T.temporal}</option>
                </select>
            </label>
            <label class="block">
                <span class={etiqueta}>{T.hijos}</span>
                <select class={campo} bind:value={hijos}>
                    {#each [0, 1, 2, 3, 4] as n}<option value={n}>{n === 0 ? T.ninguno : n}</option>{/each}
                </select>
            </label>
            <label class="block">
                <span class={etiqueta}>{T.menores3}</span>
                <select class={campo} bind:value={menores3} disabled={hijos === 0}>
                    {#each Array.from({ length: hijos + 1 }, (_, i) => i) as n}<option value={n}>{n}</option>{/each}
                </select>
            </label>
            {#if hijos > 0}
                <label class="flex items-center gap-2 text-sm text-gray-700 dark:text-gray-300 sm:col-span-2 lg:col-span-4">
                    <input type="checkbox" bind:checked={compartidos} />
                    {T.compartidos}
                </label>
            {/if}
        </div>
    </div>

    {#if r}
        <!-- Resultado principal -->
        <div class="grid gap-4 sm:grid-cols-3">
            <div class={caja}>
                <p class={etiqueta}>{T.neto}</p>
                <p class="text-3xl font-extrabold tracking-tight text-gray-900 tabular-nums dark:text-white sm:text-4xl">{eur(r.neto)}</p>
                <p class="mt-1 text-sm text-gray-500 tabular-nums dark:text-gray-400">{eur(r.neto / 12)} {T.netoMes12} · {eur(r.neto / 14)} {T.netoMes14}</p>
            </div>
            <div class={caja}>
                <p class={etiqueta}>{T.tipoEfectivo}</p>
                <p class="text-3xl font-extrabold tracking-tight text-gray-900 tabular-nums dark:text-white sm:text-4xl">{pct(100 * (r.irpf + r.cotTrab) / r.bruto)}</p>
                <p class="mt-1 text-sm text-gray-500 tabular-nums dark:text-gray-400">{T.irpf}: {pct(100 * r.irpf / r.bruto)} · {T.cotTrab}: {pct(100 * r.cotTrab / r.bruto)}</p>
            </div>
            <div class={caja}>
                <p class={etiqueta}>{T.cuna}</p>
                <p class="text-3xl font-extrabold tracking-tight text-gray-900 tabular-nums dark:text-white sm:text-4xl">{pct(100 * (r.coste - r.neto) / r.coste)}</p>
                <p class="mt-1 text-sm text-gray-500 tabular-nums dark:text-gray-400">{T.coste}: {eur(r.coste)}{#if marginal != null} · {T.marginal} {eur(marginal)}{/if}</p>
            </div>
        </div>
        {#if r.bruto < r.smiAnual}
            <p class="text-xs text-amber-700 dark:text-amber-400">{T.smiAviso}</p>
        {/if}

        <!-- Reparto del coste laboral -->
        <div class={caja}>
            <h4 class="mb-3 font-semibold text-gray-900 dark:text-white">{T.reparto}</h4>
            <div class="flex h-8 w-full overflow-hidden rounded-md" role="img" aria-label={segmentos.map((s) => `${s.k}: ${eur(s.v)}`).join(', ')}>
                {#each segmentos as s}
                    <div style="width: {100 * s.v / r.coste}%; background-color: {s.c};" title="{s.k}: {eur(s.v)} ({pct(100 * s.v / r.coste)})"></div>
                {/each}
            </div>
            <ul class="mt-3 grid gap-x-4 gap-y-1 text-sm sm:grid-cols-2 lg:grid-cols-4">
                {#each segmentos as s}
                    <li class="flex items-center gap-2 tabular-nums text-gray-700 dark:text-gray-300">
                        <span class="inline-block h-3 w-3 shrink-0 rounded-sm" style="background-color: {s.c};"></span>
                        <span>{s.k}: <b>{eur(s.v)}</b> ({pct(100 * s.v / r.coste)})</span>
                    </li>
                {/each}
            </ul>

            <div class="mt-4 grid gap-4 lg:grid-cols-2">
                <div class="overflow-x-auto">
                    <p class="mb-1 text-sm font-semibold text-gray-700 dark:text-gray-300">{T.detalle}</p>
                    <table class="w-full text-sm tabular-nums">
                        <thead><tr class="border-b border-[var(--sf-border)] text-left text-xs text-gray-500"><th class="py-1">{T.concepto}</th><th class="py-1 text-right">{T.empresa}</th><th class="py-1 text-right">{T.trabajador}</th></tr></thead>
                        <tbody>
                            {#each r.filas as f}
                                <tr class="border-b border-[var(--sf-border)]">
                                    <td class="py-1 pr-2 text-gray-700 dark:text-gray-300">{nombreConcepto(f.concepto)}{#if f.concepto !== 'solidaridad'} <span class="text-xs text-gray-500">({pct(f.tipoEmp, 2)} / {pct(f.tipoTrab, 2)})</span>{/if}</td>
                                    <td class="py-1 text-right">{eur(f.empresa)}</td>
                                    <td class="py-1 text-right">{eur(f.trabajador)}</td>
                                </tr>
                            {/each}
                            <tr class="font-semibold"><td class="py-1">Total</td><td class="py-1 text-right">{eur(r.cotEmp)}</td><td class="py-1 text-right">{eur(r.cotTrab)}</td></tr>
                        </tbody>
                    </table>
                </div>
                <div>
                    <p class="mb-1 text-sm font-semibold text-gray-700 dark:text-gray-300">{T.irpfDetalle}</p>
                    <dl class="grid grid-cols-[1fr_auto] gap-x-3 gap-y-1 text-sm tabular-nums text-gray-700 dark:text-gray-300">
                        <dt>{T.rnPrevio}</dt><dd class="text-right">{eur(r.rnPrevio)}</dd>
                        <dt>− {T.otrosGastos}</dt><dd class="text-right">{eur(r.otros)}</dd>
                        <dt>− {T.reduccion}</dt><dd class="text-right">{eur(r.reduccion)}</dd>
                        <dt class="font-semibold">= {T.baseLiq}</dt><dd class="text-right font-semibold">{eur(r.baseLiq)}</dd>
                        <dt>{T.minimo}</dt><dd class="text-right">{eur(r.minEst)} / {eur(r.minAut)}</dd>
                        <dt>{T.cuotaEst}</dt><dd class="text-right">{eur(r.cuotaEst)}</dd>
                        <dt>{T.cuotaAut}</dt><dd class="text-right">{eur(r.cuotaAut)}</dd>
                        {#if r.ded > 0}<dt>− {T.dedSmi}</dt><dd class="text-right">{eur(r.ded)}</dd>{/if}
                        <dt class="font-semibold">= {T.cuotaLiq}</dt><dd class="text-right font-semibold">{eur(r.irpf)}</dd>
                    </dl>
                </div>
            </div>
        </div>

        <!-- Indirectos, total y destino -->
        <div class="grid gap-4 lg:grid-cols-2">
            <div class={caja}>
                <h4 class="mb-2 font-semibold text-gray-900 dark:text-white">{T.indirectos}</h4>
                {#if indirectos != null && tramoEpf}
                    <p class="text-sm text-gray-700 dark:text-gray-300">{tf(T.indirectosTxt, {
                        tramo: nombreTramo(tramoEpf), gasto: eur(tramoEpf.gasto_uc_eur), anioEpf: tramoEpf.anio,
                        uc: uc.toLocaleString(locale, { maximumFractionDigits: 1 }), gastoHogar: eur(gastoHogar),
                        tipo: Number(consumoEs.tipo_implicito_pct).toLocaleString(locale, { maximumFractionDigits: 1 }), anioCons: consumoEs.anio, imp: eur(indirectos) })}</p>
                    <p class="mt-2 text-xs text-gray-500 dark:text-gray-400">{T.aproximacion}</p>
                {/if}
                <h4 class="mb-2 mt-4 font-semibold text-gray-900 dark:text-white">{T.total}</h4>
                <p class="text-sm text-gray-700 dark:text-gray-300">{T.totalTxt}</p>
                <p class="mt-1 text-3xl font-extrabold tracking-tight text-gray-900 tabular-nums dark:text-white">{eur(total)} <span class="text-base font-medium text-gray-500">{T.anual}</span></p>
                <p class="text-sm text-gray-500 tabular-nums dark:text-gray-400">{pct(100 * total / r.coste)} / {T.coste.toLowerCase()} ({eur(r.coste)})</p>
            </div>
            <div class={caja}>
                <h4 class="mb-2 font-semibold text-gray-900 dark:text-white">{T.destino}</h4>
                <p class="mb-2 text-sm text-gray-700 dark:text-gray-300">{tf(T.destinoTxt, { anio: anioGastos })}</p>
                <ul class="space-y-1.5">
                    {#each G as g}
                        <li class="text-sm tabular-nums">
                            <div class="flex justify-between gap-2 text-gray-700 dark:text-gray-300"><span>{nombreFuncion(g.funcion_cofog)}</span><b>{eur(total * Number(g.porcentaje_gasto_total) / sumaG)}</b></div>
                            <div class="h-1.5 w-full rounded bg-[var(--sf-bg-subtle)]"><div class="h-1.5 rounded" style="width: {100 * Number(g.porcentaje_gasto_total) / Number(G[0].porcentaje_gasto_total)}%; background-color: var(--sf-topic-color, var(--sf-accent));"></div></div>
                        </li>
                    {/each}
                </ul>
            </div>
        </div>

        <!-- Posición en la distribución -->
        {#if filaEs}
            <div class={caja}>
                <h4 class="mb-2 font-semibold text-gray-900 dark:text-white">{T.posicion}</h4>
                <p class="text-sm text-gray-700 dark:text-gray-300">{textoPos(posEs, filaEs)}</p>
                {#if filaCcaa}<p class="text-sm text-gray-700 dark:text-gray-300">{textoPos(posCcaa, filaCcaa)}</p>{/if}
                <div class="relative mt-8 mb-10 h-3 w-full rounded bg-[var(--sf-bg-subtle)]" role="img" aria-label="{T.tuyo}: {eur(r.bruto)}; {T.mediana}: {eur(filaEs.mediana_eur)}; {T.media}: {eur(filaEs.salario_medio_eur)}">
                    <div class="absolute h-3 rounded bg-[var(--sf-accent-soft)]" style="left: {x(filaEs.percentil_10_eur)}%; width: {x(filaEs.percentil_90_eur) - x(filaEs.percentil_10_eur)}%;"></div>
                    {#each [[T.p10, filaEs.percentil_10_eur], [T.mediana, filaEs.mediana_eur], [T.media, filaEs.salario_medio_eur], [T.p90, filaEs.percentil_90_eur]] as [k, v], i}
                        <div class="absolute top-0 h-3 w-px bg-gray-500" style="left: {x(v)}%;"></div>
                        <span class="absolute whitespace-nowrap text-[10px] text-gray-500 tabular-nums {i % 2 ? '-top-5' : 'top-4'}" style="left: {x(v)}%; transform: translateX(-50%);">{k} {eur(v)}</span>
                    {/each}
                    <div class="absolute -top-1 h-5 w-1.5 -translate-x-1/2 rounded bg-[var(--sf-topic-color,var(--sf-accent))]" style="left: {x(r.bruto)}%;" title="{T.tuyo}: {eur(r.bruto)}"></div>
                </div>
                <p class="text-xs text-gray-500 dark:text-gray-400">{T.media}: {eur(filaEs.salario_medio_eur)} ({pct(100 * (r.bruto / filaEs.salario_medio_eur - 1), 0)}) · {T.mediana}: {eur(filaEs.mediana_eur)} ({pct(100 * (r.bruto / filaEs.mediana_eur - 1), 0)})</p>
            </div>
        {/if}

        <p class="text-xs text-gray-500 dark:text-gray-400">{T.supuestos} {T.elaboracion}</p>
    {/if}
</section>
