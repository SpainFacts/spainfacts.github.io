-- Nombres cortos de los 13 grupos de gasto COICOP 2018 de la EPF (los mismos que los del
-- IPC base 2025) y su orden. «Índice general» es el total.
select * from (values
    ('Índice general', 'Total', 0),
    ('Alimentos y bebidas no alcohólicas', 'Alimentos y bebidas', 1),
    ('Bebidas alcohólicas, tabaco y estupefacientes', 'Alcohol y tabaco', 2),
    ('Vestido y calzado', 'Ropa y calzado', 3),
    ('Vivienda, agua, electricidad, gas y otros combustibles', 'Vivienda y energía', 4),
    ('Muebles, artículos del hogar y artículos para el mantenimiento corriente del hogar', 'Hogar', 5),
    ('Sanidad', 'Sanidad', 6),
    ('Transporte', 'Transporte', 7),
    ('Información y comunicaciones', 'Comunicaciones', 8),
    ('Actividades recreativas, deporte y cultura', 'Ocio y cultura', 9),
    ('Servicios de educación', 'Enseñanza', 10),
    ('Restaurantes y servicios de alojamiento', 'Restaurantes y hoteles', 11),
    ('Seguros y servicios financieros', 'Seguros y finanzas', 12),
    ('Cuidado personal, protección social, y bienes y servicios diversos', 'Otros bienes y servicios', 13)
) as t(grupo, grupo_corto, orden)
