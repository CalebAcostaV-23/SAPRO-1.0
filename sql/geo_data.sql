BEGIN;

-- ============================================================
-- 1. AGREGAR ESTADOS FALTANTES
-- ============================================================
INSERT INTO Estado (edo_nombre, pai_id_pais) VALUES
  ('Ciudad de México', 1),
  ('Jalisco',          1),
  ('Nuevo León',       1),
  ('Sonora',           1);

-- ============================================================
-- 2. CORREGIR MUNICIPIOS EXISTENTES (mal asignados)
-- ============================================================
UPDATE Municipio m SET edo_id_estado = e.edo_id_estado
FROM Estado e WHERE e.edo_nombre = 'Sonora' AND m.mun_nombre IN ('Cajeme', 'Hermosillo');

UPDATE Municipio m SET edo_id_estado = e.edo_id_estado
FROM Estado e WHERE e.edo_nombre = 'Jalisco' AND m.mun_nombre = 'Guadalajara';

UPDATE Municipio m SET edo_id_estado = e.edo_id_estado
FROM Estado e WHERE e.edo_nombre = 'Ciudad de México' AND m.mun_nombre = 'Cuauhtémoc';

UPDATE Municipio m SET edo_id_estado = e.edo_id_estado
FROM Estado e WHERE e.edo_nombre = 'Baja California' AND m.mun_nombre = 'Tijuana';

-- ============================================================
-- 3. SEGUNDA CIUDAD PARA MUNICIPIOS EXISTENTES (solo tienen 1)
-- ============================================================
INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.ciudad, m.mun_id_municipio
FROM (VALUES
  ('Esperanza',     'Cajeme'),
  ('Villa de Seris','Hermosillo'),
  ('Analco',        'Guadalajara'),
  ('Doctores',      'Cuauhtémoc'),
  ('Otay',          'Tijuana')
) AS v(ciudad, mun_nombre)
JOIN Municipio m ON m.mun_nombre = v.mun_nombre;

-- ============================================================
-- 4. NUEVOS MUNICIPIOS Y CIUDADES POR ESTADO
-- ============================================================

-- AGUASCALIENTES
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Aguascalientes'),('Jesús María'),('Calvillo')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Aguascalientes';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Aguascalientes Centro','Aguascalientes'),('Ciudad Industrial','Aguascalientes'),
  ('Jesús María Centro','Jesús María'),('El Refugio','Jesús María'),
  ('Calvillo Centro','Calvillo'),('La Providencia','Calvillo')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Aguascalientes';

-- BAJA CALIFORNIA (Tijuana ya existe y fue corregida)
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Mexicali'),('Ensenada'),('Tecate')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Baja California';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Mexicali Centro','Mexicali'),('Valle de Mexicali','Mexicali'),
  ('Ensenada Centro','Ensenada'),('Puerto Ensenada','Ensenada'),
  ('Tecate Centro','Tecate'),('El Hongo','Tecate')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Baja California';

-- BAJA CALIFORNIA SUR
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('La Paz'),('Los Cabos'),('Comondú')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Baja California Sur';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('La Paz Centro','La Paz'),('El Centenario','La Paz'),
  ('Cabo San Lucas','Los Cabos'),('San José del Cabo','Los Cabos'),
  ('Ciudad Constitución','Comondú'),('Ciudad Insurgentes','Comondú')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Baja California Sur';

-- CAMPECHE
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Campeche'),('Ciudad del Carmen'),('Champotón')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Campeche';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Campeche Centro','Campeche'),('Lerma','Campeche'),
  ('Ciudad del Carmen Centro','Ciudad del Carmen'),('Isla Aguada','Ciudad del Carmen'),
  ('Champotón Centro','Champotón'),('Seybaplaya','Champotón')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Campeche';

-- CHIAPAS
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Tuxtla Gutiérrez'),('San Cristóbal de las Casas'),('Tapachula')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Chiapas';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Tuxtla Gutiérrez Centro','Tuxtla Gutiérrez'),('Terán','Tuxtla Gutiérrez'),
  ('San Cristóbal Centro','San Cristóbal de las Casas'),('Barrio de Guadalupe','San Cristóbal de las Casas'),
  ('Tapachula Centro','Tapachula'),('Tapachula Norte','Tapachula')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Chiapas';

-- CHIHUAHUA
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Chihuahua'),('Ciudad Juárez'),('Delicias')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Chihuahua';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Chihuahua Centro','Chihuahua'),('Nombre de Dios','Chihuahua'),
  ('Juárez Centro','Ciudad Juárez'),('El Barreal','Ciudad Juárez'),
  ('Delicias Centro','Delicias'),('Meoqui','Delicias')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Chihuahua';

-- COAHUILA
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Saltillo'),('Torreón'),('Monclova')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Coahuila';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Saltillo Centro','Saltillo'),('Villa de Santiago','Saltillo'),
  ('Torreón Centro','Torreón'),('La Rosita','Torreón'),
  ('Monclova Centro','Monclova'),('Frontera','Monclova')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Coahuila';

-- COLIMA
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Colima'),('Manzanillo'),('Tecomán')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Colima';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Colima Centro','Colima'),('Villa de Álvarez','Colima'),
  ('Manzanillo Centro','Manzanillo'),('Salagua','Manzanillo'),
  ('Tecomán Centro','Tecomán'),('Armería','Tecomán')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Colima';

-- DURANGO
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Durango'),('Gómez Palacio'),('Lerdo')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Durango';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Durango Centro','Durango'),('Súchil','Durango'),
  ('Gómez Palacio Centro','Gómez Palacio'),('Guadalupe Victoria','Gómez Palacio'),
  ('Lerdo Centro','Lerdo'),('Ciudad Lerdo Norte','Lerdo')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Durango';

-- GUANAJUATO
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('León'),('Guanajuato'),('Irapuato')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Guanajuato';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('León Centro','León'),('Silao','León'),
  ('Guanajuato Centro','Guanajuato'),('Marfil','Guanajuato'),
  ('Irapuato Centro','Irapuato'),('Salamanca','Irapuato')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Guanajuato';

-- GUERRERO
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Acapulco'),('Chilpancingo'),('Zihuatanejo-Ixtapa')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Guerrero';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Acapulco Centro','Acapulco'),('La Diamante','Acapulco'),
  ('Chilpancingo Centro','Chilpancingo'),('Petaquillas','Chilpancingo'),
  ('Zihuatanejo Centro','Zihuatanejo-Ixtapa'),('Ixtapa','Zihuatanejo-Ixtapa')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Guerrero';

-- HIDALGO
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Pachuca'),('Tulancingo'),('Tizayuca')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Hidalgo';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Pachuca Centro','Pachuca'),('Real del Monte','Pachuca'),
  ('Tulancingo Centro','Tulancingo'),('Cuautepec de Hinojosa','Tulancingo'),
  ('Tizayuca Centro','Tizayuca'),('Tolcayuca','Tizayuca')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Hidalgo';

-- ESTADO DE MÉXICO
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Ecatepec'),('Nezahualcóyotl'),('Toluca')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'México';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Ecatepec Centro','Ecatepec'),('Ciudad Azteca','Ecatepec'),
  ('Neza Centro','Nezahualcóyotl'),('Ciudad Jardín','Nezahualcóyotl'),
  ('Toluca Centro','Toluca'),('Metepec','Toluca')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='México';

-- MICHOACÁN
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Morelia'),('Uruapan'),('Lázaro Cárdenas')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Michoacán';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Morelia Centro','Morelia'),('Tarímbaro','Morelia'),
  ('Uruapan Centro','Uruapan'),('Tingambato','Uruapan'),
  ('Lázaro Cárdenas Centro','Lázaro Cárdenas'),('Nueva Italia','Lázaro Cárdenas')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Michoacán';

-- MORELOS
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Cuernavaca'),('Jiutepec'),('Cuautla')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Morelos';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Cuernavaca Centro','Cuernavaca'),('Temixco','Cuernavaca'),
  ('Jiutepec Centro','Jiutepec'),('Tres de Mayo','Jiutepec'),
  ('Cuautla Centro','Cuautla'),('Tlaltizapán','Cuautla')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Morelos';

-- NAYARIT
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Tepic'),('Bahía de Banderas'),('Santiago Ixcuintla')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Nayarit';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Tepic Centro','Tepic'),('Ciudad Industrial Tepic','Tepic'),
  ('Nuevo Vallarta','Bahía de Banderas'),('Bucerías','Bahía de Banderas'),
  ('Santiago Ixcuintla Centro','Santiago Ixcuintla'),('El Conde','Santiago Ixcuintla')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Nayarit';

-- OAXACA
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Oaxaca de Juárez'),('Salina Cruz'),('Juchitán de Zaragoza')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Oaxaca';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Oaxaca Centro','Oaxaca de Juárez'),('Santa Cruz Xoxocotlán','Oaxaca de Juárez'),
  ('Salina Cruz Centro','Salina Cruz'),('Estación Salina Cruz','Salina Cruz'),
  ('Juchitán Centro','Juchitán de Zaragoza'),('El Espinal','Juchitán de Zaragoza')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Oaxaca';

-- PUEBLA
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Puebla'),('Tehuacán'),('San Andrés Cholula')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Puebla';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Puebla Centro','Puebla'),('Angelópolis','Puebla'),
  ('Tehuacán Centro','Tehuacán'),('Ajalpan','Tehuacán'),
  ('Santa Isabel Cholula','San Andrés Cholula'),('San Bernardino Tlaxcalancingo','San Andrés Cholula')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Puebla';

-- QUERÉTARO
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Querétaro'),('San Juan del Río'),('El Marqués')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Querétaro';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Querétaro Centro','Querétaro'),('Juriquilla','Querétaro'),
  ('San Juan del Río Centro','San Juan del Río'),('Tequisquiapan','San Juan del Río'),
  ('El Marqués Centro','El Marqués'),('Amazcala','El Marqués')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Querétaro';

-- QUINTANA ROO
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Benito Juárez'),('Solidaridad'),('Cozumel')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Quintana Roo';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Cancún Centro','Benito Juárez'),('Puerto Cancún','Benito Juárez'),
  ('Playa del Carmen Centro','Solidaridad'),('Playacar','Solidaridad'),
  ('Cozumel Centro','Cozumel'),('San Miguel Cozumel','Cozumel')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Quintana Roo';

-- SAN LUIS POTOSÍ
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('San Luis Potosí'),('Ciudad Valles'),('Matehuala')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'San Luis Potosí';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('SLP Centro','San Luis Potosí'),('Soledad de Graciano Sánchez','San Luis Potosí'),
  ('Ciudad Valles Centro','Ciudad Valles'),('Ébano','Ciudad Valles'),
  ('Matehuala Centro','Matehuala'),('Villa de Zaragoza','Matehuala')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='San Luis Potosí';

-- SINALOA
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Culiacán'),('Mazatlán'),('Ahome')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Sinaloa';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Culiacán Centro','Culiacán'),('Navolato','Culiacán'),
  ('Mazatlán Centro','Mazatlán'),('El Rosario','Mazatlán'),
  ('Los Mochis','Ahome'),('El Fuerte','Ahome')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Sinaloa';

-- TABASCO
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Centro'),('Cárdenas'),('Paraíso')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Tabasco';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Villahermosa Centro','Centro'),('Tamulté de las Barrancas','Centro'),
  ('Cárdenas Centro','Cárdenas'),('Heroica Cárdenas','Cárdenas'),
  ('Paraíso Centro','Paraíso'),('Barra de Paraíso','Paraíso')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Tabasco';

-- TAMAULIPAS
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Reynosa'),('Matamoros'),('Tampico')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Tamaulipas';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Reynosa Centro','Reynosa'),('Río Bravo','Reynosa'),
  ('Matamoros Centro','Matamoros'),('Valle Hermoso','Matamoros'),
  ('Tampico Centro','Tampico'),('Ciudad Madero','Tampico')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Tamaulipas';

-- TLAXCALA
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Tlaxcala'),('Apizaco'),('Huamantla')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Tlaxcala';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Tlaxcala Centro','Tlaxcala'),('Zacatelco','Tlaxcala'),
  ('Apizaco Centro','Apizaco'),('Tetla de la Solidaridad','Apizaco'),
  ('Huamantla Centro','Huamantla'),('Ixtenco','Huamantla')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Tlaxcala';

-- VERACRUZ
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Veracruz'),('Xalapa'),('Coatzacoalcos')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Veracruz';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Veracruz Centro','Veracruz'),('Boca del Río','Veracruz'),
  ('Xalapa Centro','Xalapa'),('Banderilla','Xalapa'),
  ('Coatzacoalcos Centro','Coatzacoalcos'),('Minatitlán','Coatzacoalcos')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Veracruz';

-- YUCATÁN
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Mérida'),('Valladolid'),('Tizimín')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Yucatán';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Mérida Centro','Mérida'),('Dzibilchaltún','Mérida'),
  ('Valladolid Centro','Valladolid'),('Tinum','Valladolid'),
  ('Tizimín Centro','Tizimín'),('Sucilá','Tizimín')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Yucatán';

-- ZACATECAS
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Zacatecas'),('Fresnillo'),('Guadalupe')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Zacatecas';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Zacatecas Centro','Zacatecas'),('Guadalupe Zac','Zacatecas'),
  ('Fresnillo Centro','Fresnillo'),('Nieves','Fresnillo'),
  ('Guadalupe Centro','Guadalupe'),('Trancoso','Guadalupe')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Zacatecas';

-- CIUDAD DE MÉXICO (Cuauhtémoc ya existe y fue corregido)
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Iztapalapa'),('Miguel Hidalgo'),('Gustavo A. Madero')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Ciudad de México';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Iztapalapa Centro','Iztapalapa'),('Santa Martha Acatitla','Iztapalapa'),
  ('Polanco','Miguel Hidalgo'),('Lomas de Chapultepec','Miguel Hidalgo'),
  ('Lindavista','Gustavo A. Madero'),('La Villa','Gustavo A. Madero')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Ciudad de México';

-- JALISCO (Guadalajara ya existe y fue corregida)
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Zapopan'),('San Pedro Tlaquepaque')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Jalisco';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Zapopan Centro','Zapopan'),('Andares','Zapopan'),
  ('Tlaquepaque Centro','San Pedro Tlaquepaque'),('San Gaspar','San Pedro Tlaquepaque')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Jalisco';

-- NUEVO LEÓN
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Monterrey'),('San Nicolás de los Garza'),('Guadalupe')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Nuevo León';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Monterrey Centro','Monterrey'),('Cumbres','Monterrey'),
  ('San Nicolás Centro','San Nicolás de los Garza'),('Ciudad Universitaria NL','San Nicolás de los Garza'),
  ('Guadalupe Centro NL','Guadalupe'),('Mitras','Guadalupe')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Nuevo León';

-- SONORA (Cajeme y Hermosillo ya existen y fueron corregidos)
INSERT INTO Municipio (mun_nombre, edo_id_estado)
SELECT v.n, e.edo_id_estado FROM (VALUES ('Nogales')) v(n)
CROSS JOIN Estado e WHERE e.edo_nombre = 'Sonora';

INSERT INTO Ciudad (cdi_nombre, mun_id_municipio)
SELECT v.c, m.mun_id_municipio FROM (VALUES
  ('Nogales Centro','Nogales'),('Heroica Nogales Norte','Nogales')
) v(c,mn) JOIN Municipio m ON m.mun_nombre=v.mn
JOIN Estado e ON m.edo_id_estado=e.edo_id_estado AND e.edo_nombre='Sonora';

COMMIT;
