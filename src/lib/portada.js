// Cada fila contiene castellano, inglés, catalán, gallego y euskera.
const idiomas = ['es', 'en', 'ca', 'gl', 'eu'];
const textos = {
  titulo: ['España, en datos.', 'Spain in data.', 'Espanya, en dades.', 'España, en datos.', 'Espainia datutan.'],
  lema: ['Entiende tu país. Descubre tu entorno.', 'Understand Spain. Explore your area.', 'Entén el teu país. Descobreix el teu entorn.', 'Entende o teu país. Descubre a túa contorna.', 'Ezagutu zure herrialdea eta ingurua.'],
  rigor: ['Fuentes oficiales · Metodología pública · Código abierto','Official sources · Public methodology · Open source','Fonts oficials · Metodologia pública · Codi obert','Fontes oficiais · Metodoloxía pública · Código aberto','Iturri ofizialak · Metodologia publikoa · Kode irekia'],
  municipio: ['Mi municipio','My municipality','El meu municipi','O meu concello','Nire udalerria'],
  comparar: ['Comparar territorios','Compare areas','Compara territoris','Comparar territorios','Konparatu lurraldeak'],
  coste: ['Coste de vida','Cost of living','Cost de la vida','Custo da vida','Bizi-kostua'],
  ranking: ['Clasificación autonómica','Regional ranking','Classificació autonòmica','Clasificación autonómica','Autonomia-erkidegoen sailkapena'],
  altos: ['Valores más altos','Highest values','Valors més alts','Valores máis altos','Balio handienak'],
  bajos: ['Valores más bajos','Lowest values','Valors més baixos','Valores máis baixos','Balio txikienak'],
  anios: ['años','years','anys','anos','urte'],
  mapas: ['Más mapas','More maps','Més mapes','Máis mapas','Mapa gehiago'],
  agua: ['Embalses','Reservoirs','Embassaments','Encoros','Urtegiak'],
  centrales: ['Centrales eléctricas','Power stations','Centrals elèctriques','Centrais eléctricas','Zentral elektrikoak'],
  suelo: ['Suelos agrarios','Agricultural soils','Sòls agraris','Solos agrarios','Nekazaritzako lurzoruak'],
  bolsillo: ['Mi bolsillo','My finances','La meva butxaca','O meu peto','Nire poltsikoa'],
  vivienda: ['¿Cuánto te costaría una vivienda?','What would a home cost you?','Quant et costaria un habitatge?','Canto che custaría unha vivenda?','Zenbat kostatuko litzaizuke etxebizitza bat?'],
  cesta: ['¿Cómo cambia el precio de tu cesta?','How are prices changing for your shopping basket?','Com canvia el preu del teu cistell?','Como cambia o prezo da túa cesta?','Nola aldatu da zure saskiaren prezioa?'],
  salarios: ['¿Han ganado poder adquisitivo los salarios?','Are wages keeping up with prices?','Els salaris han guanyat poder adquisitiu?','Gañaron poder adquisitivo os salarios?','Irabazi al dute erosteko ahalmena soldatek?'],
  decada: ['España hace 10 años','Spain 10 years ago','Espanya fa 10 anys','España hai 10 anos','Espainia duela 10 urte'],
  padron: ['Población · Padrón del INE','Population · INE register','Població · Padró de l’INE','Poboación · Padrón do INE','Biztanleria · INEren errolda'],
  poblacion: ['¿Dónde crece la población?','Where is the population growing?','On creix la població?','Onde medra a poboación?','Non ari da hazten biztanleria?'],
  economia: ['¿Cómo cambia la economía?','How is the economy changing?','Com canvia l’economia?','Como cambia a economía?','Nola ari da aldatzen ekonomia?'],
  cuentas: ['¿En qué se gasta el dinero público?','How is public money spent?','En què es gasten els diners públics?','En que se gastan os cartos públicos?','Zertan gastatzen da diru publikoa?'],
  energia: ['¿De dónde viene la electricidad?','Where does electricity come from?','D’on ve l’electricitat?','De onde vén a electricidade?','Nondik dator elektrizitatea?'],
  movilidad: ['¿Qué coches se compran?','Which cars do people buy?','Quins cotxes es compren?','Que coches se compran?','Zer auto erosten dira?'],
  sociedad: ['¿Dónde hay más desigualdad?','Where is inequality highest?','On hi ha més desigualtat?','Onde hai máis desigualdade?','Non da handiena desberdintasuna?'],
  turismo: ['¿Dónde hay más turistas por habitante?','Where are there most tourists per resident?','On hi ha més turistes per habitant?','Onde hai máis turistas por habitante?','Non dago turista gehien biztanleko?'],
  medios: ['¿Cómo se financian los medios?','How is the media funded?','Com es financen els mitjans?','Como se financian os medios?','Nola finantzatzen dira hedabideak?'],
  casas: ['¿Cuánto cuesta comprar o alquilar?','How much does it cost to buy or rent?','Quant costa comprar o llogar?','Canto custa mercar ou alugar?','Zenbat kostatzen da erostea edo alokatzea?'],
  cambios: ['Qué ha cambiado','What changed','Què ha canviat','Que cambiou','Zer aldatu da'],
  estado: ['Estado de los datos','Data status','Estat de les dades','Estado dos datos','Datuen egoera'],
  directo: ['Electricidad en directo','Live electricity','Electricitat en directe','Electricidade en directo','Elektrizitatea zuzenean'],
  fuentes: ['Fuentes y metodología','Sources and methodology','Fonts i metodologia','Fontes e metodoloxía','Iturriak eta metodologia'],
  transparencia: ['Transparencia','Transparency','Transparència','Transparencia','Gardentasuna']
};

export function textosPortada(lang) {
  const indice = idiomas.indexOf(lang);
  return Object.fromEntries(Object.entries(textos).map(([k, fila]) => [k, fila[indice] ?? fila[0]]));
}
