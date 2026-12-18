export const etiquetasNavegacion = {
    temas: { es: "Temas", en: "Topics", ca: "Temes", gl: "Temas", eu: "Gaiak" },
    comparar: { es: "Comparar", en: "Compare", ca: "Compara", gl: "Comparar", eu: "Konparatu" },
    herramientas: { es: "Herramientas", en: "Tools", ca: "Eines", gl: "Ferramentas", eu: "Tresnak" },
    apariencia: { es: "Cambiar apariencia", en: "Change appearance", ca: "Canvia l’aparença", gl: "Cambiar aparencia", eu: "Aldatu itxura" }
};

const nombresTemas = {
    personas: { es: "Personas y sociedad", en: "People and society", ca: "Persones i societat", gl: "Persoas e sociedade", eu: "Pertsonak eta gizartea" },
    bienestar: { es: "Economía y bienestar", en: "Economy and well-being", ca: "Economia i benestar", gl: "Economía e benestar", eu: "Ekonomia eta ongizatea" },
    recursos: { es: "País y recursos", en: "Country and resources", ca: "País i recursos", gl: "País e recursos", eu: "Herrialdea eta baliabideak" },
    poblacion: { es: "Población", en: "Population trends", ca: "Població", gl: "Poboación", eu: "Biztanleria" },
    educacion: { es: "Educación", en: "Education", ca: "Educació", gl: "Educación", eu: "Hezkuntza" },
    sanidad: { es: "Sanidad", en: "Health care", ca: "Sanitat", gl: "Sanidade", eu: "Osasuna" },
    empleo: { es: "Empleo y paro", en: "Employment and unemployment", ca: "Ocupació i atur", gl: "Emprego e paro", eu: "Enplegua eta langabezia" },
    salarios: { es: "Salarios", en: "Wages", ca: "Salaris", gl: "Salarios", eu: "Soldatak" },
    coste: { es: "Coste de vida", en: "Cost of living", ca: "Cost de vida", gl: "Custo de vida", eu: "Bizi-kostua" },
    turismo: { es: "Turismo", en: "Tourism", ca: "Turisme", gl: "Turismo", eu: "Turismoa" },
    agua: { es: "Agua y embalses", en: "Water and reservoirs", ca: "Aigua i embassaments", gl: "Auga e encoros", eu: "Ura eta urtegiak" },
    administraciones: { es: "Administraciones y transparencia", en: "Government and transparency", ca: "Administracions i transparència", gl: "Administracións e transparencia", eu: "Administrazioak eta gardentasuna" }
};

export const gruposTemas = [
    {
        titulo: nombresTemas.personas,
        enlaces: [
            { href: "/demografia/evolucion-poblacion", nombre: nombresTemas.poblacion },
            { href: "/demografia", clave: "menu.demografia" },
            { href: "/sociedad/educacion", nombre: nombresTemas.educacion },
            { href: "/sociedad/salud", nombre: nombresTemas.sanidad },
            { href: "/sociedad", clave: "menu.sociedad" },
            { href: "/medios", clave: "menu.medios" }
        ]
    },
    {
        titulo: nombresTemas.bienestar,
        enlaces: [
            { href: "/economia", clave: "menu.economia" },
            { href: "/economia/paro", nombre: nombresTemas.empleo },
            { href: "/economia/salarios", nombre: nombresTemas.salarios },
            { href: "/vivienda", clave: "menu.vivienda" },
            { href: "/vida/coste-de-vida", nombre: nombresTemas.coste },
            { href: "/economia/turismo", nombre: nombresTemas.turismo }
        ]
    },
    {
        titulo: nombresTemas.recursos,
        enlaces: [
            { href: "/energia-clima", clave: "menu.energia" },
            { href: "/movilidad", clave: "menu.movilidad" },
            { href: "/energia-clima/embalses", nombre: nombresTemas.agua },
            { href: "/cuentas-publicas", clave: "menu.cuentas" },
            { href: "/transparencia", nombre: nombresTemas.administraciones }
        ]
    }
];
