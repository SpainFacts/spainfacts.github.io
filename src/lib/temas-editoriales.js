// Preguntas de entrada a las series de cada tema. Las rutas se comparten entre idiomas.
export const temasEditoriales = {
    'cuentas-publicas': {
        rutas: ['cuentas-publicas/ingresos', 'cuentas-publicas/gastos'],
        textos: {
            es: { intro: 'Ingresos, gastos, déficit y deuda de las administraciones públicas españolas.', preguntas: ['¿De dónde viene el dinero público?', '¿En qué se gasta?'] },
            en: { intro: 'Revenue, spending, deficits and debt across Spain’s public administrations.', preguntas: ['Where does public revenue come from?', 'What is it spent on?'] },
            ca: { intro: 'Ingressos, despeses, dèficit i deute de les administracions públiques espanyoles.', preguntas: ['D’on venen els diners públics?', 'En què es gasten?'] },
            gl: { intro: 'Ingresos, gastos, déficit e débeda das administracións públicas españolas.', preguntas: ['De onde veñen os cartos públicos?', 'En que se gastan?'] },
            eu: { intro: 'Espainiako administrazio publikoen diru-sarrerak, gastuak, defizita eta zorra.', preguntas: ['Nondik dator diru publikoa?', 'Zertan gastatzen da?'] }
        }
    },
    demografia: {
        rutas: ['demografia/evolucion-poblacion', 'demografia/estructura-edades'],
        textos: {
            es: { intro: 'Cómo cambia la población de España, cómo envejece y dónde vive.', preguntas: ['¿Cuánto crece la población?', '¿Cómo cambia la estructura por edades?'] },
            en: { intro: 'How Spain’s population changes, ages and is distributed.', preguntas: ['How fast is the population growing?', 'How is the age structure changing?'] },
            ca: { intro: 'Com canvia la població d’Espanya, com envelleix i on viu.', preguntas: ['Quant creix la població?', 'Com canvia l’estructura per edats?'] },
            gl: { intro: 'Como cambia a poboación de España, como envellece e onde vive.', preguntas: ['Canto medra a poboación?', 'Como cambia a estrutura por idades?'] },
            eu: { intro: 'Espainiako biztanleria nola aldatzen eta zahartzen den eta non bizi den.', preguntas: ['Zenbat hazten da biztanleria?', 'Nola aldatzen da adinaren araberako egitura?'] }
        }
    },
    economia: {
        rutas: ['economia/pib', 'economia/salarios', 'economia/paro'],
        textos: {
            es: { intro: 'Producción, empleo, salarios y precios para seguir la economía española.', preguntas: ['¿Cómo evoluciona el PIB?', '¿Cuánto cambia el salario real?', '¿Cómo evoluciona el paro?'] },
            en: { intro: 'Production, employment, wages and prices in Spain’s economy.', preguntas: ['How is GDP changing?', 'How are real wages changing?', 'How is unemployment changing?'] },
            ca: { intro: 'Producció, ocupació, salaris i preus per seguir l’economia espanyola.', preguntas: ['Com evoluciona el PIB?', 'Com canvia el salari real?', 'Com evoluciona l’atur?'] },
            gl: { intro: 'Produción, emprego, salarios e prezos da economía española.', preguntas: ['Como evoluciona o PIB?', 'Como cambia o salario real?', 'Como evoluciona o paro?'] },
            eu: { intro: 'Espainiako ekonomiaren ekoizpena, enplegua, soldatak eta prezioak.', preguntas: ['Nola bilakatzen da BPGa?', 'Nola aldatzen da soldata erreala?', 'Nola bilakatzen da langabezia?'] }
        }
    },
    'energia-clima': {
        rutas: ['energia-clima/mix-electrico', 'energia-clima/emisiones'],
        textos: {
            es: { intro: 'Generación eléctrica, energía renovable y emisiones en España.', preguntas: ['¿Cómo se genera la electricidad?', '¿De dónde vienen las emisiones?'] },
            en: { intro: 'Electricity generation, renewable energy and emissions in Spain.', preguntas: ['How is electricity generated?', 'Where do emissions come from?'] },
            ca: { intro: 'Generació elèctrica, energia renovable i emissions a Espanya.', preguntas: ['Com es genera l’electricitat?', 'D’on venen les emissions?'] },
            gl: { intro: 'Xeración eléctrica, enerxía renovable e emisións en España.', preguntas: ['Como se xera a electricidade?', 'De onde veñen as emisións?'] },
            eu: { intro: 'Elektrizitatearen sorrera, energia berriztagarria eta isuriak Espainian.', preguntas: ['Nola sortzen da elektrizitatea?', 'Nondik datoz isuriak?'] }
        }
    },
    medios: {
        rutas: ['medios/dinero-publico', 'medios/confianza'],
        textos: {
            es: { intro: 'Financiación pública, confianza y pluralismo de los medios en España.', preguntas: ['¿Cuánto dinero público reciben los medios?', '¿Qué confianza generan?'] },
            en: { intro: 'Public funding, trust and media pluralism in Spain.', preguntas: ['How much public money do media receive?', 'How much are they trusted?'] },
            ca: { intro: 'Finançament públic, confiança i pluralisme dels mitjans a Espanya.', preguntas: ['Quants diners públics reben els mitjans?', 'Quina confiança generen?'] },
            gl: { intro: 'Financiamento público, confianza e pluralismo dos medios en España.', preguntas: ['Cantos cartos públicos reciben os medios?', 'Que confianza xeran?'] },
            eu: { intro: 'Finantzaketa publikoa, konfiantza eta hedabideen aniztasuna Espainian.', preguntas: ['Zenbat diru publiko jasotzen dute hedabideek?', 'Zenbateko konfiantza sortzen dute?'] }
        }
    },
    movilidad: {
        rutas: ['movilidad/coche-electrico', 'movilidad/transporte-publico'],
        textos: {
            es: { intro: 'Vehículos, transporte público e infraestructuras para entender cómo nos movemos.', preguntas: ['¿Cuánto avanza el coche eléctrico?', '¿Cuántas personas usan el transporte público?'] },
            en: { intro: 'Vehicles, public transport and infrastructure behind how Spain moves.', preguntas: ['How quickly are electric cars growing?', 'How many people use public transport?'] },
            ca: { intro: 'Vehicles, transport públic i infraestructures per entendre com ens movem.', preguntas: ['Com avança el cotxe elèctric?', 'Quantes persones utilitzen el transport públic?'] },
            gl: { intro: 'Vehículos, transporte público e infraestruturas para entender como nos movemos.', preguntas: ['Como avanza o coche eléctrico?', 'Cantas persoas usan o transporte público?'] },
            eu: { intro: 'Ibilgailuak, garraio publikoa eta azpiegiturak, nola mugitzen garen ulertzeko.', preguntas: ['Nola doa auto elektrikoaren hedapena?', 'Zenbat lagunek erabiltzen dute garraio publikoa?'] }
        }
    },
    sociedad: {
        rutas: ['sociedad/salud', 'sociedad/educacion', 'sociedad/desigualdad'],
        textos: {
            es: { intro: 'Salud, educación, desigualdad y otros indicadores de la sociedad española.', preguntas: ['¿Cómo evoluciona la sanidad?', '¿Cómo cambia la educación?', '¿Cuánta desigualdad hay?'] },
            en: { intro: 'Health, education, inequality and other indicators of Spanish society.', preguntas: ['How is healthcare changing?', 'How is education changing?', 'How much inequality is there?'] },
            ca: { intro: 'Salut, educació, desigualtat i altres indicadors de la societat espanyola.', preguntas: ['Com evoluciona la sanitat?', 'Com canvia l’educació?', 'Quanta desigualtat hi ha?'] },
            gl: { intro: 'Saúde, educación, desigualdade e outros indicadores da sociedade española.', preguntas: ['Como evoluciona a sanidade?', 'Como cambia a educación?', 'Canta desigualdade hai?'] },
            eu: { intro: 'Osasuna, hezkuntza, desberdintasuna eta Espainiako gizartearen beste adierazleak.', preguntas: ['Nola bilakatzen da osasun sistema?', 'Nola aldatzen da hezkuntza?', 'Zenbateko desberdintasuna dago?'] }
        }
    },
    territorios: {
        rutas: ['territorios/municipios', 'territorios/suelos'],
        textos: {
            es: { intro: 'Datos para explorar España por comunidad, provincia y municipio.', preguntas: ['¿Cómo es mi municipio?', '¿Cómo se distribuye el suelo?'] },
            en: { intro: 'Explore Spain by autonomous community, province and municipality.', preguntas: ['What is my municipality like?', 'How is land used?'] },
            ca: { intro: 'Dades per explorar Espanya per comunitat, província i municipi.', preguntas: ['Com és el meu municipi?', 'Com es distribueix el sòl?'] },
            gl: { intro: 'Datos para explorar España por comunidade, provincia e concello.', preguntas: ['Como é o meu concello?', 'Como se distribúe o solo?'] },
            eu: { intro: 'Espainia erkidegoz, probintziaz eta udalerriz aztertzeko datuak.', preguntas: ['Nolakoa da nire udalerria?', 'Nola banatzen da lurzorua?'] }
        }
    },
    transparencia: {
        rutas: ['transparencia/decretos-ley', 'transparencia/contratacion', 'transparencia/subvenciones'],
        textos: {
            es: { intro: 'Cómo rinden cuentas las instituciones y cómo toman decisiones sobre fondos públicos.', preguntas: ['¿Cuánto se legisla por decreto?', '¿Cómo se adjudican los contratos?', '¿Cómo se conceden las ayudas?'] },
            en: { intro: 'How institutions account for their decisions and public funds.', preguntas: ['How often does government legislate by decree?', 'How are contracts awarded?', 'How are grants allocated?'] },
            ca: { intro: 'Com reten comptes les institucions i com decideixen sobre els fons públics.', preguntas: ['Quant es legisla per decret?', 'Com s’adjudiquen els contractes?', 'Com es concedeixen els ajuts?'] },
            gl: { intro: 'Como renden contas as institucións e como deciden sobre os fondos públicos.', preguntas: ['Canto se lexisla por decreto?', 'Como se adxudican os contratos?', 'Como se conceden as axudas?'] },
            eu: { intro: 'Erakundeek nola ematen dituzten kontuak eta funts publikoei buruz nola erabakitzen duten.', preguntas: ['Zenbat legegintzatzen da dekretuz?', 'Nola esleitzen dira kontratuak?', 'Nola ematen dira laguntzak?'] }
        }
    },
    vivienda: {
        rutas: ['vivienda/acceso', 'vivienda/esfuerzo', 'vivienda/alquiler'],
        textos: {
            es: { intro: 'Precios, alquileres y esfuerzo salarial para acceder a una vivienda en España.', preguntas: ['¿Cuánto me costaría una vivienda?', '¿Cuántos años de sueldo cuesta comprar?', '¿Cómo cambia el alquiler?'] },
            en: { intro: 'Prices, rents and wage-based affordability in Spain’s housing market.', preguntas: ['What would a home cost me?', 'How many years of pay does buying take?', 'How are rents changing?'] },
            ca: { intro: 'Preus, lloguers i esforç salarial per accedir a un habitatge a Espanya.', preguntas: ['Quant em costaria un habitatge?', 'Quants anys de sou costa comprar?', 'Com canvia el lloguer?'] },
            gl: { intro: 'Prezos, alugueiros e esforzo salarial para acceder a unha vivenda en España.', preguntas: ['Canto me custaría unha vivenda?', 'Cantos anos de salario custa mercar?', 'Como cambia o alugueiro?'] },
            eu: { intro: 'Etxebizitzaren prezioak, alokairuak eta soldatarekin alderatutako ahalegina Espainian.', preguntas: ['Zenbat kostatuko litzaidake etxebizitza bat?', 'Zenbat urteko soldata behar da erosteko?', 'Nola aldatzen da alokairua?'] }
        }
    },
    analisis: {
        rutas: ['analisis/brecha-vivienda-salarios', 'analisis/revolucion-renovable'],
        textos: {
            es: { intro: 'Reportajes que cruzan datos públicos para responder preguntas concretas.', preguntas: ['¿Cuánto ha cambiado el esfuerzo de compra?', '¿Cómo desplazaron las renovables al carbón?'] },
            en: { intro: 'Data stories that combine public sources to answer specific questions.', preguntas: ['How has housing affordability changed?', 'How did renewables displace coal?'] },
            ca: { intro: 'Reportatges que creuen dades públiques per respondre preguntes concretes.', preguntas: ['Com ha canviat l’esforç de compra?', 'Com van desplaçar les renovables el carbó?'] },
            gl: { intro: 'Reportaxes que cruzan datos públicos para responder preguntas concretas.', preguntas: ['Como cambiou o esforzo de compra?', 'Como desprazaron as renovables o carbón?'] },
            eu: { intro: 'Datu publikoak gurutzatzen dituzten erreportajeak, galdera zehatzei erantzuteko.', preguntas: ['Nola aldatu da erosteko ahalegina?', 'Nola ordezkatu du energia berriztagarriak ikatza?'] }
        }
    }
};
