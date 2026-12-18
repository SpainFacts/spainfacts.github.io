import unittest
from ingestion.vida import normalizar

class VidaTest(unittest.TestCase):
    def serie(self,nombre,valor=2,factor='1E3'):
        return {'COD':'EFPA1','Nombre':nombre,'Unidad':{'Nombre':'Personas'},'Escala':{'Factor':factor},'Data':[{'Valor':valor,'Fecha':1767222000000,'NombrePeriodo':'2026T1','Anyo':2026,'TipoDato':{'Nombre':'Definitivo'}}]}

    def test_sentido_y_escala_de_transicion(self):
        row=list(normalizar('66257',[self.serie('Total Nacional. Ambos sexos. Ocupados (trimestre actual). Parados (trimestre anterior). De 16 y mas años (trimestre actual). Personas. ')]))[0]
        self.assertEqual(row['categoria'],'Parados → Ocupados')
        self.assertEqual(row['valor'],2000)
        self.assertEqual(row['periodo'],'2026-01-01')

    def test_no_confunde_totales_con_transiciones(self):
        self.assertEqual(list(normalizar('66257',[self.serie('Total Nacional. Ambos sexos. Total (trimestre actual). Parados (trimestre anterior). De 16 y mas años (trimestre actual). Personas. ')])),[])

    def test_rechaza_cambio_de_dimensiones(self):
        with self.assertRaises(ValueError):
            list(normalizar('54562',[self.serie('Dimensión nueva. Desconocida. Otra. ')]))

if __name__=='__main__':unittest.main()
