extends RefCounted
## The first eight issues retain their save slots. The cover, opponents and seals
## belong to the presentation. The rules and recorded commands stay intact.
const B = preload("res://src/combat/bout.gd")
const J = preload("res://src/playback/journal.gd")
const NAMES = ["De Guayaquil a Quito","Del Congreso a la Rosada","La Constituyente","El relevo presidencial",
	"El regreso de Perón",
	"Una nueva Constitución",
	"Dos giros en Bolivia",
	"Del sindicato a Brasilia",
	"De Río al Planalto",
	"El voto del sur",
	"Dos veces en La Moneda",
	"De Bogotá a la presidencia",
	"Dos mandatos seguidos",
	"De la Asamblea al gobierno",
	"El poder ejecutivo",
	"El cambio de gobierno",
	"El retorno colorado",
	"Congreso y ruptura",
	"El segundo intento",
	"El regreso a Paramaribo",
	"Dos cargos en Surinam",
	"Del Parlamento a la chacra",
	"De la ciudad al país",
	"El año constituyente",
	"La sucesión de 2013"
]
const PERIODS = [
	"ECUADOR   /   1984-1997",
	"ARGENTINA   /   2021-2023",
	"ECUADOR   /   2006-2017",
	"ECUADOR   /   2007-2021",
	"ARGENTINA   /   1943-1973",
	"BOLIVIA   /   1988-2009",
	"BOLIVIA   /   1938-1989",
	"BRASIL   /   1975-2022",
	"BRASIL   /   1977-2022",
	"CHILE   /   2011-2022",
	"CHILE   /   2000-2022",
	"COLOMBIA   /   2006-2022",
	"COLOMBIA   /   1984-2010",
	"GUYANA   /   2006-2024",
	"GUYANA   /   1965-1985",
	"PARAGUAY   /   1977-2012",
	"PARAGUAY   /   2001-2018",
	"PERÚ   /   1984-1995",
	"PERÚ   /   1978-2011",
	"SURINAM   /   1969-2012",
	"SURINAM   /   1978-2020",
	"URUGUAY   /   1985-2015",
	"URUGUAY   /   1979-2020",
	"VENEZUELA   /   1982-1999",
	"VENEZUELA   /   1998-2013"
]
const LEADS = [
	"La carrera de Abdalá Bucaram pasa por la Alcaldía de Guayaquil. Su presidencia termina en una crisis política.",
	"Javier Milei llega al Congreso por Buenos Aires. Dos años después disputa la presidencia con Sergio Massa.",
	"Rafael Correa gana la presidencia y propone una Asamblea Constituyente. El electorado decide en las urnas.",
	"Lenín Moreno pasa de la Vicepresidencia a una misión en la ONU. Vuelve a Ecuador como candidato presidencial.",
	"Perón gana dos elecciones. Un golpe de Estado interrumpe el segundo mandato. Pasan 18 años hasta el tercero.",
	"Una elección presidencial abre un proceso constituyente. Cuatro años después, otra votación decide el nuevo texto.",
	"Paz Estenssoro ocupa la presidencia en distintas décadas. Sus gobiernos de 1952 y 1985 toman rumbos económicos diferentes.",
	"Luiz Inácio Lula da Silva pasa del sindicato metalúrgico a la política nacional. Dos décadas separan sus victorias de 2002 y 2022.",
	"La carrera electoral de Jair Bolsonaro comienza en Río de Janeiro. Pasa de la cámara municipal al Congreso y a la presidencia.",
	"Gabriel Boric representa a Magallanes en la Cámara de Diputados antes de disputar la presidencia de Chile.",
	"Antes de sus dos mandatos presidenciales, Michelle Bachelet ocupa los ministerios de Salud y Defensa.",
	"El Senado y la Alcaldía de Bogotá son dos de las escalas de Gustavo Petro antes de ganar la presidencia.",
	"Álvaro Uribe pasa del gobierno de Antioquia a la presidencia. En 2006 vuelve a competir desde el cargo.",
	"Irfaan Ali llega a la Asamblea Nacional, dirige carteras ministeriales y asume la presidencia en 2020.",
	"La independencia, la república y una nueva presidencia ejecutiva marcan la carrera de Forbes Burnham.",
	"El exobispo Fernando Lugo encabeza una alianza que rompe una larga continuidad del Partido Colorado en el poder.",
	"Horacio Cartes gana las internas del Partido Colorado y lleva a su partido de vuelta al Ejecutivo paraguayo.",
	"Alberto Fujimori alcanza la presidencia por las urnas. Dos años después, un autogolpe rompe el orden constitucional.",
	"Alan García ocupa la presidencia peruana en dos períodos separados por dieciséis años.",
	"Ronald Venetiaan pasa de dirigir una escuela a ocupar una cartera ministerial y luego la presidencia de Surinam.",
	"Chan Santokhi forma parte del gabinete de Ronald Venetiaan. Una década después de salir del ministerio, llega a la presidencia.",
	"José Mujica gana una banca por Montevideo. Quince años después gana la elección presidencial uruguaya.",
	"Tabaré Vázquez llega a la Intendencia de Montevideo antes de sus dos mandatos presidenciales por el Frente Amplio.",
	"Hugo Chávez gana la presidencia. En 1999, tres votaciones marcan la elaboración de una nueva Constitución.",
	"Nicolás Maduro pasa de la Cancillería a la Vicepresidencia y disputa la elección convocada tras la muerte de Hugo Chávez."
]
const PARTS = [
	["La campaña","La crisis"],
	["Las elecciones","La posesión"],
	["La nueva Constitución","Las reelecciones"],
	["La Vicepresidencia","El mandato"],
	["Tres presidencias","Trabajo y sindicatos"],
	["De las urnas a la Carta","Desde el Chapare"],
	["Del campo a la crisis","De Tarija a Hacienda"],
	["El camino al Planalto","El primer balotaje"],
	["Cargos y elecciones","Tierra, aire y agua"],
	["De Magallanes a La Moneda","La federación"],
	["Del gabinete a la presidencia","Misiones en la ONU"],
	["La carrera electoral","La disputa de 2018"],
	["Antioquia y Bogotá","Del Concejo al Senado"],
	["Georgetown","Turno del Caribe"],
	["Cambios de gobierno","Un mercado regional"],
	["De la alianza al juicio","Misión y diócesis"],
	["De las internas al relevo","De la cancha al partido"],
	["Las instituciones","Universidad y elecciones"],
	["Dos gobiernos apristas","El camino del APRA"],
	["Escuela y gobierno","Aulas y partido"],
	["El cambio de funciones","Investigación policial"],
	["Diputado, ministro, presidente","La vuelta a la política"],
	["Tres períodos de gobierno","La cancha de La Teja"],
	["La Asamblea Constituyente","Antes de las urnas"],
	["Del gabinete a las urnas","El Parlamento"]
]
# Stages are regional backdrops, never claims of a meeting. Guest fighters
# represent the arcade challenge and do not enter the historical account.
const SCENES = [
	[2,2,2],
	[0,0,0],
	[3,3,3],
	[3,1,1],
	[2,0,0],
	[0,2,0],
	[0,0,2],
	[0,0,0],
	[1,3,1],
	[10,11,10],
	[11,10,11],
	[5,12,5],
	[12,5,12],
	[6,7,6],
	[7,6,7],
	[14,15,14],
	[15,14,15],
	[20,21,20],
	[21,20,21],
	[18,19,18],
	[19,18,19],
	[4,13,4],
	[13,4,13],
	[22,23,22],
	[23,22,23],
	[8,9,8],
	[9,8,9],
	[16,17,16],
	[17,16,17],
	[1,3,1],
	[10,11,10],
	[11,10,11],
	[12,5,12],
	[12,5,12],
	[6,7,6],
	[26,6,26],
	[14,15,14],
	[14,15,14],
	[20,21,56],
	[20,46,68],
	[0,18,19],
	[18,19,18],
	[4,13,4],
	[4,13,4],
	[23,22,23],
	[22,23,22],
	[9,8,9],
	[8,9,8],
	[17,16,17],
	[16,17,16]
]
const RIVALS = [
	[14,18,17],
	[17,19,18],
	[24,9,11],
	[7,11,9],
	[23,5,7],
	[3,21,10],
	[2,22,21],
	[2,5,24],
	[6,14,1],
	[6,23,2],
	[4,14,5],
	[21,23,8],
	[12,11,7],
	[10,11,1],
	[22,2,9],
	[12,9,7],
	[11,5,23],
	[20,19,14],
	[4,6,13],
	[21,5,16],
	[15,18,7],
	[18,6,12],
	[6,17,2],
	[14,13,20],
	[19,14,13],
	[22,7,15],
	[10,21,7],
	[2,5,12],
	[11,23,12],
	[13,22,0],
	[21,3,11],
	[17,9,15],
	[21,2,12],
	[14,16,24],
	[3,13,21],
	[20,15,18],
	[22,2,5],
	[8,18,22],
	[19,22,7],
	[16,0,20],
	[9,13,3],
	[1,8,13],
	[9,14,16],
	[4,0,11],
	[21,10,6],
	[3,12,16],
	[4,19,2],
	[16,9,14],
	[4,14,17],
	[7,20,9]
]
const SLOTS = [[0,3,4],[1,2,4]]
const ROUTES = [
	[
		["1984  /  El puerto","Abdalá Bucaram asume la Alcaldía de Guayaquil, la ciudad donde nació y donde crece la base electoral de su partido."],
		["1996  /  Primera vuelta","Jaime Nebot queda primero. Bucaram, candidato del Partido Roldosista Ecuatoriano, pasa con él a la segunda vuelta."],
		["7 JUL 1996  /  La remontada","El orden se invierte en la segunda vuelta. Bucaram derrota a Nebot y gana la presidencia de Ecuador."],
		["El rumbo a Carondelet","Bucaram gana la presidencia. Rosalía Arteaga es elegida vicepresidenta."],
		["Dato","Las siglas PRE correspondían al Partido Roldosista Ecuatoriano."]],
	[
		["10 AGO 1996  /  Quito","Bucaram asume la presidencia de Ecuador. El nuevo gobierno inicia su mandato en la capital."],
		["5 FEB 1997  /  El paro","Una jornada de paro nacional lleva a las calles a quienes piden la salida de Bucaram."],
		["6 FEB 1997  /  El Congreso","El Congreso Nacional declara el cese de Bucaram. La decisión abre una disputa sobre la sucesión presidencial."],
		["Una presidencia breve","Entre la posesión de agosto y la decisión de febrero transcurren menos de seis meses."],
		["Dato","La crisis política se extendió más allá de la salida de Bucaram."]],
	[
		["2021  /  Buenos Aires","Javier Milei es elegido diputado nacional por la Ciudad de Buenos Aires. La Libertad Avanza entra al Congreso."],
		["13 AGO 2023  /  Las PASO","En las primarias presidenciales, La Libertad Avanza se convierte en la fuerza más votada del país."],
		["22 OCT 2023  /  Primera vuelta","Sergio Massa queda primero y Milei segundo. Ninguno alcanza los votos necesarios para ganar en primera vuelta."],
		["Dos candidatos","La elección presidencial sigue abierta. Massa y Milei volverán a competir el 19 de noviembre."],
		["Dato","PASO significa primarias abiertas, simultáneas y obligatorias."]],
	[
		["19 NOV 2023  /  Balotaje","Milei vence a Sergio Massa en la segunda vuelta. Victoria Villarruel integra la fórmula ganadora."],
		["10 DIC 2023  /  El juramento","En el Congreso de la Nación, Milei jura como presidente de Argentina. Sucede a Alberto Fernández."],
		["10 DIC 2023  /  Las escalinatas","Tras prestar juramento, Milei sale del recinto y se dirige al público desde las escalinatas del Congreso."],
		["El balcón de la Rosada","Ese mismo día, Milei vuelve a hablar ante la multitud, esta vez desde el balcón de la Casa Rosada."],
		["Dato","La Casa Rosada está frente a la Plaza de Mayo, en Buenos Aires."]],
	[
		["26 NOV 2006  /  Las urnas","Rafael Correa supera a Álvaro Noboa en la segunda vuelta de las elecciones presidenciales de Ecuador."],
		["15 ENE 2007  /  La posesión","Correa asume la presidencia con Lenín Moreno como vicepresidente. La propuesta constituyente llega al gobierno."],
		["15 ABR 2007  /  La consulta","Los ecuatorianos votan a favor de convocar una Asamblea Constituyente para redactar una nueva Constitución."],
		["Montecristi","La Asamblea Constituyente se reúne en Montecristi, Manabí. Su proyecto debe someterse al voto popular."],
		["Dato","La consulta de 2007 autorizó convocar la Asamblea."]],
	[
		["28 SEP 2008  /  Referéndum","El electorado aprueba la nueva Constitución elaborada en Montecristi. Se abre un nuevo ciclo electoral."],
		["2009  /  Nuevas elecciones","En la primera elección presidencial bajo la nueva Constitución, Correa y Moreno ganan en primera vuelta."],
		["2013  /  Otra fórmula","Correa gana de nuevo la presidencia. Esta vez lo acompaña Jorge Glas como candidato a vicepresidente."],
		["24 MAY 2017  /  El relevo","Tras diez años en el poder, Correa entrega el mando a Lenín Moreno."],
		["Dato","La Constitución de 2008 sustituyó a la de 1998."]],
	[
		["15 ENE 2007  /  El binomio","Lenín Moreno asume la Vicepresidencia de Ecuador junto a Rafael Correa, ganador de las elecciones de 2006."],
		["2009  /  La reelección","Correa y Moreno vuelven a presentarse juntos tras la aprobación de la nueva Constitución. Ganan en primera vuelta."],
		["MAY 2013  /  El relevo","Moreno concluye su segundo período como vicepresidente. Jorge Glas lo sucede en el cargo."],
		["DIC 2013  /  Naciones Unidas","El secretario general de la ONU designa a Moreno enviado especial sobre discapacidad y accesibilidad."],
		["Dato","El nombramiento en la ONU se anunció el 19 de diciembre de 2013."]],
	[
		["2 ABR 2017  /  Segunda vuelta","Moreno gana la elección presidencial frente a Guillermo Lasso. Han pasado cuatro años desde su vicepresidencia."],
		["24 MAY 2017  /  Carondelet","En Quito, Moreno asume la presidencia de Ecuador. Recibe el mando de Rafael Correa."],
		["4 FEB 2018  /  La consulta","El electorado aprueba las siete preguntas del referéndum y la consulta, entre ellas el límite a la reelección."],
		["24 MAY 2021  /  Fin del período","Moreno completa su mandato. Guillermo Lasso, su contendiente en 2017, asume la presidencia de Ecuador."],
		["Dato","En 2018 hubo cinco preguntas de referéndum y dos de consulta."]],
	[
		["1946  /  Las urnas","Juan Domingo Perón gana la presidencia de Argentina con el respaldo de una parte importante del movimiento sindical."],
		["1955  /  El golpe","Un golpe militar derroca a Perón durante su segundo mandato. Comienza un largo exilio."],
		["1973  /  Buenos Aires","Tras volver del exilio, Perón gana otra elección presidencial. Es su tercera llegada a la Casa Rosada."],
		["Ficción  /  El doble balcón","El público pide un bis. Se abre el balcón de enfrente y aparece el campeón de otra época. La plaza decide por aplausos."],
		["Dato","Perón había dirigido la Secretaría de Trabajo y Previsión."]],
	[
		["2005  /  La elección","Evo Morales gana las elecciones del 18 de diciembre como candidato del Movimiento al Socialismo."],
		["2006  /  La Paz","El 22 de enero, Morales asume la presidencia de Bolivia. Ese año se instala una Asamblea Constituyente en Sucre."],
		["2009  /  El referéndum","El electorado aprueba la nueva Constitución en enero. Morales la promulga el 7 de febrero."],
		["Ficción  /  El voto del viento","Un vendaval se lleva la última papeleta de la liga. Cuando al fin cae, el árbitro descubre que pide un desempate."],
		["Dato","La nueva Carta define a Bolivia como Estado plurinacional."]],
	[
		["1952  /  La revolución","Tras la Revolución Nacional, Víctor Paz Estenssoro asume la presidencia de Bolivia por primera vez."],
		["1953  /  La tierra","El 2 de agosto, el gobierno del Movimiento Nacionalista Revolucionario promulga el decreto de reforma agraria."],
		["1985  /  Otro rumbo","Paz Estenssoro vuelve al gobierno en plena hiperinflación. Su administración adopta la Nueva Política Económica."],
		["Ficción  /  Letra pequeña","Un decreto de la liga ordena que toda revancha dure un minuto. El árbitro tarda tres horas en leer sus anexos."],
		["Dato","También gobernó Bolivia entre 1960 y 1964."]],
	[
		["1975  /  São Bernardo","Los metalúrgicos de São Bernardo do Campo y Diadema eligen a Lula presidente de su sindicato."],
		["2002  /  La presidencia","Lula gana la segunda vuelta de las elecciones presidenciales brasileñas del 27 de octubre."],
		["2022  /  La segunda vuelta","El 30 de octubre, Lula vence a Jair Bolsonaro en la segunda vuelta y obtiene un tercer mandato."],
		["Ficción  /  Cambio de turno","La sirena anuncia el final del combate. El público ficha la salida y un segundo turno llena las gradas para la revancha."],
		["Dato","Lula participó en la fundación del Partido de los Trabajadores en 1980."]],
	[
		["1989  /  Río de Janeiro","Jair Bolsonaro inicia su mandato como concejal de Río. En 1991 ocupa una banca en la Cámara de Diputados federal."],
		["2018  /  El balotaje","Bolsonaro gana la segunda vuelta de la elección presidencial brasileña frente a Fernando Haddad."],
		["2022  /  La reelección","Bolsonaro vuelve a disputar una segunda vuelta, esta vez contra Lula da Silva. El escrutinio da la victoria a Lula."],
		["Ficción  /  Eco de estadio","El saludo sónico rebota contra el Congreso. El juez da por terminado el duelo, pero el eco responde tres veces."],
		["Dato","Bolsonaro inició su primer mandato federal el 1 de febrero de 1991."]],
	[
		["2014  /  Magallanes","Gabriel Boric inicia su primer período en la Cámara de Diputados por el distrito 60, en el extremo sur de Chile."],
		["2021  /  La segunda vuelta","José Antonio Kast y Boric pasan a la segunda vuelta. El 19 de diciembre, Boric gana la elección presidencial."],
		["2022  /  Valparaíso","Boric asume la presidencia de Chile el 11 de marzo en el Congreso Nacional y sucede a Sebastián Piñera."],
		["Ficción  /  Marea alta","La ola arrastra el podio de la liga hasta el puerto. Un remolcador y dos surfistas escoltan al campeón."],
		["Dato","Boric representó a Magallanes durante dos períodos."]],
	[
		["2000  /  El gabinete","Michelle Bachelet asume el Ministerio de Salud de Chile. En enero de 2002 pasa a dirigir Defensa Nacional."],
		["2006  /  Santiago","El 11 de marzo, Bachelet comienza su primer mandato. Es la primera mujer en ocupar la presidencia de Chile."],
		["2014  /  El regreso","Bachelet inicia su segundo mandato tras los cuatro años de gobierno de Sebastián Piñera. Se mantiene en el cargo hasta 2018."],
		["Ficción  /  Voto unánime","El escudo encierra a los jueces. Por primera vez todos están de acuerdo. Lo primero será encontrar una puerta."],
		["Dato","Bachelet se formó como médica cirujana."]],
	[
		["2006  /  El Senado","Gustavo Petro inicia un período de cuatro años en el Senado de Colombia."],
		["2012  /  La capital","Petro asume la Alcaldía Mayor de Bogotá. Su período municipal termina en 2015."],
		["2022  /  La segunda vuelta","El 19 de junio, la fórmula de Gustavo Petro y Francia Márquez gana la segunda vuelta presidencial en Colombia."],
		["Ficción  /  Cielo despejado","El relámpago apaga los focos. El marcador sigue encendido porque un espectador lo enchufó al balcón."],
		["Dato","Tras quedar segundo en las elecciones de 2018, Petro volvió al Senado."]],
	[
		["1995  /  Antioquia","Álvaro Uribe inicia su mandato como gobernador del departamento de Antioquia, que se extiende hasta 1997."],
		["2002  /  Bogotá","Uribe gana las elecciones presidenciales de Colombia. En agosto comienza su primer período de cuatro años."],
		["2006  /  La reelección","Uribe obtiene un segundo mandato consecutivo y sigue al frente de la presidencia colombiana hasta 2010."],
		["Ficción  /  Foto final","El juez pide una foto de la llegada. Solo aparecen cuatro herraduras flotando sobre la línea de meta."],
		["Dato","Antes de ser gobernador, Uribe fue alcalde de Medellín y senador."]],
	[
		["2006  /  La Asamblea","Irfaan Ali entra en la Asamblea Nacional de Guyana. Es su primera experiencia como parlamentario."],
		["2015  /  El gabinete","A comienzos de 2015, Ali figura al frente del Ministerio de Vivienda y Agua de Guyana."],
		["2020  /  El juramento","El 2 de agosto, Ali presta juramento como presidente ejecutivo de Guyana."],
		["Ficción  /  Mesa para dos","El banquete gira tan rápido que sirve el postre antes del primer plato. La revancha espera hasta el café."],
		["Dato","Ali nació en Leonora, en la costa occidental de Demerara."]],
	[
		["1966  /  Independencia","Cuando Guyana se independiza del Reino Unido, Forbes Burnham está al frente del gobierno como primer ministro."],
		["1970  /  La república","Guyana se convierte en república. Arthur Chung ocupa la presidencia y Burnham sigue como primer ministro."],
		["1980  /  Nuevo cargo","Burnham pasa a ser el primer presidente ejecutivo de Guyana. Permanece en ese cargo hasta 1985."],
		["Ficción  /  Obra terminada","La última piedra de la muralla lleva grabado el resultado. El árbitro pide un cincel para corregir el marcador."],
		["Dato","Arthur Chung fue presidente de Guyana entre 1970 y 1980."]],
	[
		["2006  /  La política","Fernando Lugo, antiguo obispo de San Pedro, orienta su actividad hacia la política paraguaya."],
		["2008  /  La alternancia","Lugo gana la elección del 20 de abril. En agosto termina una serie de gobiernos colorados iniciada en 1948."],
		["2012  /  El Senado","El 22 de junio, el Senado destituye a Lugo en un juicio político. Asume su vicepresidente, Federico Franco."],
		["Ficción  /  Tiempo extra","La campana sigue sonando después del K.O. El juez descubre que la final coincide con el ensayo del campanario."],
		["Dato","Lugo asumió la presidencia el 15 de agosto de 2008."]],
	[
		["2012  /  Las internas","En diciembre, Cartes obtiene la candidatura presidencial del Partido Colorado en las elecciones internas."],
		["2013  /  Asunción","Cartes gana las elecciones generales y asume la presidencia de Paraguay el 15 de agosto."],
		["2018  /  Fin de mandato","El 15 de agosto, Cartes completa su período de cinco años en la presidencia paraguaya."],
		["Ficción  /  Partida gratis","La última ficha rebota en el escudo y cae en la ranura de la máquina. La pantalla anuncia otra partida."],
		["Dato","El Partido Colorado también se llama Asociación Nacional Republicana."]],
	[
		["1990  /  La elección","Alberto Fujimori asume la presidencia del Perú el 28 de julio tras ganar las elecciones de ese año."],
		["1992  /  El autogolpe","El 5 de abril, Fujimori anuncia la disolución del Congreso e interviene el Poder Judicial con respaldo militar."],
		["1995  /  La reelección","Después del cambio constitucional de 1993, Fujimori gana un nuevo mandato presidencial en las elecciones de 1995."],
		["Ficción  /  Fuera de escala","El diagrama del último golpe no cabe en el tablero. Los jueces alquilan la fachada de enfrente para completar la flecha."],
		["Dato","Alan García ocupó la presidencia peruana antes de Fujimori, hasta 1990."]],
	[
		["1985  /  Lima","Alan García, candidato del Partido Aprista Peruano, llega a la presidencia. Su primer mandato termina en 1990."],
		["2001  /  El regreso","García vuelve al Perú y disputa la elección presidencial. Llega a segunda vuelta, pero no logra la presidencia."],
		["2006  /  Las urnas","García gana las elecciones y vuelve a ocupar el cargo de presidente de la República hasta 2011."],
		["Ficción  /  Prueba de sonido","El último discurso sale antes por los altavoces de la otra plaza. El público aplaude con un segundo de adelanto."],
		["Dato","García nació en Lima el 23 de mayo de 1949."]],
	[
		["1973  /  Educación","Ronald Venetiaan asume la cartera de Educación en el gobierno de Henck Arron."],
		["1991  /  La presidencia","Venetiaan comienza su primer período al frente de Surinam. Su mandato se extiende hasta 1996."],
		["2000  /  El retorno","Venetiaan vuelve a la presidencia y permanece en el cargo durante dos períodos consecutivos, hasta 2010."],
		["Ficción  /  Órbita completa","La pelota da una vuelta a la plaza. En la pizarra, la trayectoria dibuja la firma del vencedor."],
		["Dato","En 1969, Venetiaan dirigía una escuela secundaria."]],
	[
		["2005  /  Paramaribo","Chan Santokhi asume el Ministerio de Justicia y Policía de Surinam en el gobierno de Ronald Venetiaan."],
		["2010  /  Cambio de gabinete","El 12 de agosto termina la gestión de Santokhi en Justicia y Policía, tras casi cinco años al frente de la cartera."],
		["2020  /  La presidencia","El 16 de julio, Santokhi asume la presidencia de Surinam."],
		["Ficción  /  Luz de salida","La red luminosa se queda en la plaza. De noche, la gente la usa para jugar al voleibol."],
		["Dato","Su gestión ministerial comenzó el 1 de septiembre de 2005."]],
	[
		["1994  /  Montevideo","José Mujica es elegido diputado por Montevideo. En 1999 obtiene una banca en el Senado de Uruguay."],
		["2005  /  El gabinete","Tabaré Vázquez asume la presidencia y Mujica pasa al Ministerio de Ganadería, Agricultura y Pesca."],
		["2010  /  La presidencia","Tras ganar las elecciones de noviembre de 2009, Mujica asume en marzo de 2010. Su mandato concluye en 2015."],
		["Ficción  /  Última ronda","La copa del torneo tiene una bombilla. El campeón la llena de agua caliente y la hace circular por las gradas."],
		["Dato","Mujica siguió viviendo en su chacra de Rincón del Cerro."]],
	[
		["1990  /  Montevideo","Tabaré Vázquez asume la Intendencia de Montevideo. Dirige el gobierno de la capital uruguaya hasta 1994."],
		["2005  /  El Frente Amplio","Vázquez inicia su primer mandato como presidente de Uruguay. Es el primer gobierno nacional del Frente Amplio."],
		["2015  /  El regreso","Después del mandato de José Mujica, Vázquez vuelve a la presidencia por cinco años, hasta 2020."],
		["Ficción  /  Pulso colectivo","El monitor dibuja una ola perfecta. En las gradas, el público intenta repetirla al ritmo del marcador."],
		["Dato","Vázquez fue médico y se especializó en oncología."]],
	[
		["1998  /  Las urnas","Hugo Chávez gana la elección presidencial de Venezuela. Asume el cargo el 2 de febrero de 1999."],
		["1999  /  La convocatoria","En abril, un referéndum da paso a una Asamblea Constituyente. En julio se elige a sus integrantes."],
		["1999  /  La Constitución","En diciembre, el electorado aprueba en referéndum una nueva Constitución para Venezuela."],
		["Ficción  /  Sigue al aire","Se apagan las cámaras. La transmisión continúa por una radio de bolsillo olvidada bajo el podio."],
		["Dato","La elección de constituyentes tuvo lugar el 25 de julio de 1999."]],
	[
		["2006  /  La Cancillería","Nicolás Maduro pasa de la presidencia de la Asamblea Nacional al Ministerio de Relaciones Exteriores."],
		["2012  /  La Vicepresidencia","En octubre, Hugo Chávez designa a Maduro vicepresidente ejecutivo de Venezuela."],
		["2013  /  La elección","Tras la muerte de Chávez se convocan elecciones. El Consejo Nacional Electoral proclama a Maduro vencedor en abril."],
		["Ficción  /  Última parada","El autobús se detiene ante el podio. Las puertas se abren y baja el público entero, cada uno con su boleto de revancha."],
		["Dato","La elección presidencial se celebró el 14 de abril de 2013."]],
	[
		["1943  /  La Secretaría","Desde Trabajo y Previsión, Juan Domingo Perón impulsa medidas laborales. La mayoría de los dirigentes de la CGT las respalda."],
		["1945  /  El 17 de octubre","Una movilización obrera exige que liberen a Perón. El 17 de octubre se vuelve una fecha central del peronismo."],
		["1946  /  La campaña","La CGT participa en la campaña que lleva a Perón a la presidencia. Su relación con el gobierno continúa durante los años siguientes."],
		["Ficción  /  Turno de noche","El reloj del estadio marca la salida. El campeón se ficha a sí mismo para el turno siguiente y vuelve al cuadrilátero."],
		["Dato","La CGT argentina nació en 1930."]],
	[
		["1988  /  El sindicato","Evo Morales llega a la secretaría ejecutiva de la Federación del Trópico, una organización de productores de coca."],
		["1997  /  El escaño","De las asambleas sindicales pasa a la Cámara de Diputados. Morales gana su circunscripción en las elecciones de 1997."],
		["2002  /  El segundo lugar","En su primera candidatura presidencial, Morales queda segundo en la votación popular de Bolivia."],
		["Ficción  /  Viento a favor","El remolino barre la plaza. Al volver, trae los sombreros del público ordenados por tamaño y el trofeo puesto en la punta."],
		["Dato","En 1992 presidió la coordinadora de seis federaciones."]],
	[
		["1938  /  Tarija","Víctor Paz Estenssoro representa a Tarija en la Asamblea Constituyente que se reúne después de la guerra del Chaco."],
		["1941  /  El manifiesto","El 10 de mayo, Paz hace público un manifiesto contra el gobierno del general Enrique Peñaranda."],
		["1943  /  Hacienda","Tras el golpe de diciembre, Gualberto Villarroel encabeza la junta de gobierno. Paz asume la cartera de Hacienda."],
		["Ficción  /  Papel sellado","Una ráfaga manda el acta del duelo al techo. Al bajarla, el árbitro descubre que el viento también firmó como testigo."],
		["Dato","La junta de Villarroel se instaló el 20 de diciembre."]],
	[
		["1982  /  São Paulo","Lula compite por el gobierno del estado de São Paulo. El Partido de los Trabajadores ya tiene presencia en casi todo Brasil."],
		["1986  /  La Constituyente","Lula entra en la Asamblea Constituyente. Es el candidato a diputado federal que más votos recibe en el país."],
		["1989  /  Frente a Collor","Brasil vuelve a elegir presidente por voto directo. Fernando Collor vence a Lula en la segunda vuelta."],
		["Ficción  /  Campana de acero","Un puño funde la campana con el poste. El público improvisa el sonido del último asalto con cucharas y vasos de metal."],
		["Dato","Habían pasado 29 años desde la última elección directa."]],
	[
		["1977  /  Resende","Jair Bolsonaro completa la formación de oficiales en la Academia Militar de las Agulhas Negras, en el estado de Río de Janeiro."],
		["1983  /  En el aire","En la brigada paracaidista de Río de Janeiro, Bolsonaro se forma como maestro de salto."],
		["1985  /  Bajo el agua","La formación de Bolsonaro incluye un curso de buceo autónomo con el cuerpo de bomberos de Río de Janeiro."],
		["Ficción  /  Salto de honor","El saludo sónico lanza la medalla al aire. Se abre un paracaídas diminuto y el premio baja en medio de una ovación."],
		["Dato","Su curso de paracaidismo militar también fue en 1977."]],
	[
		["2012  /  La FECh","Gabriel Boric sucede a Camila Vallejo al frente de la Federación de Estudiantes de la Universidad de Chile."],
		["2013  /  Magallanes","Boric se presenta a las elecciones parlamentarias como independiente, fuera de pacto. Consigue un escaño por Magallanes."],
		["2017  /  Un frente nuevo","En enero, Boric participa en la fundación del Frente Amplio, una alianza de partidos y movimientos políticos."],
		["Ficción  /  Voto a mano alzada","Una ola atraviesa las gradas. El jurado confunde tantas manos en alto con una votación y concede una revancha unánime."],
		["Dato","Su candidatura de 2013 correspondía al distrito 60."]],
	[
		["2010  /  ONU Mujeres","Tras su primer mandato en Chile, Michelle Bachelet asume la dirección ejecutiva de la nueva entidad ONU Mujeres."],
		["2013  /  El relevo","Bachelet concluye su labor como directora ejecutiva de ONU Mujeres. Al año siguiente inicia su segundo mandato en Chile."],
		["2018  /  Derechos Humanos","Tras dejar la presidencia de Chile, Bachelet asume el cargo de alta comisionada de la ONU para los Derechos Humanos."],
		["Ficción  /  Unanimidad","El marcador se divide en dos y cada mitad da un resultado distinto. Los jueces acuerdan por unanimidad cambiar las pilas."],
		["Dato","Su mandato como alta comisionada terminó en 2022."]],
	[
		["2018  /  El 27 de mayo","En la primera vuelta de Colombia, Gustavo Petro se clasifica al superar a Sergio Fajardo. Iván Duque queda primero."],
		["2018  /  Segunda vuelta","Duque gana el balotaje. Petro recibe más de ocho millones de votos en la segunda ronda."],
		["2018  /  Otra tribuna","Tras la derrota, Petro ocupa una curul en el Senado para el período 2018 a 2022. Desde allí dirige la oposición."],
		["Ficción  /  El balcón móvil","El balcón se desprende de la fachada y se desliza hasta la meta. El árbitro debe entregarle una medalla al edificio."],
		["Dato","Duque superó los diez millones de votos en el balotaje."]],
	[
		["1984  /  Medellín","Álvaro Uribe vuelve a la administración municipal de Medellín. Esta vez ocupa un puesto en el Concejo."],
		["1986  /  El escaño","En las elecciones legislativas del 9 de marzo, Uribe obtiene una curul en el Senado de Colombia."],
		["1990  /  La renovación","El 11 de marzo, los votantes renuevan el mandato de Uribe en el Senado por otros cuatro años."],
		["Ficción  /  Foto de llegada","La cabalgata deja dos sombras sobre la línea final. La cámara tarda tres intentos en distinguir al jinete de su propio eco."],
		["Dato","Uribe impulsó la reforma laboral de 1990."]],
	[
		["2024  /  Enero","El 1 de enero, el presidente guyanés Irfaan Ali asume por seis meses la presidencia rotativa de la Comunidad del Caribe."],
		["2024  /  Georgetown","Del 25 al 28 de febrero, Ali preside en la capital de Guyana la reunión ordinaria número 46 de los jefes de gobierno de CARICOM."],
		["2024  /  Granada","Al concluir junio termina el turno de Ali. Dickon Mitchell, primer ministro de Granada, lo sucede al frente de la comunidad."],
		["Ficción  /  Mesa giratoria","El tablero de la mesa sigue girando cuando termina la reunión. El trofeo pasa dos veces por delante del ganador antes de que lo atrape."],
		["Dato","La reunión número 47 tuvo lugar en Saint George’s."]],
	[
		["1965  /  Los primeros pasos","Barbados, la Guayana Británica y Antigua negocian una zona de libre comercio. Forbes Burnham dirige el gobierno guyanés."],
		["1968  /  El acuerdo","El 1 de mayo entra en vigor el acuerdo de libre comercio de CARIFTA con Guyana, Barbados, Antigua y Trinidad y Tobago."],
		["1973  /  Chaguaramas","Burnham firma por Guyana el tratado que crea la Comunidad del Caribe. También firman Barbados, Jamaica y Trinidad y Tobago."],
		["Ficción  /  Sin aranceles","El árbitro abre la muralla para que pase el trofeo. El público cruza detrás y convierte la premiación en una fiesta callejera."],
		["Dato","El tratado de Chaguaramas se firmó el 4 de julio."]],
	[
		["1977  /  La misión","Fernando Lugo se ordena sacerdote el 15 de agosto. Después viaja a Ecuador para trabajar como misionero."],
		["1982  /  El regreso","Lugo vuelve a Paraguay. Colabora en la formación de los novicios de la congregación del Verbo Divino."],
		["1994  /  San Pedro","Lugo recibe la ordenación episcopal y asume la diócesis de San Pedro, en Paraguay."],
		["Ficción  /  El toque final","La campana resuena tanto que el árbitro cuenta el eco como un segundo golpe. El marcador pide protección para los oídos."],
		["Dato","Tras su regreso a Paraguay viajó a Roma para estudiar."]],
	[
		["2001  /  Club Libertad","Horacio Cartes pasa a presidir el Club Libertad. Sigue al frente de la institución deportiva hasta diciembre de 2012."],
		["2009  /  La afiliación","Cartes se afilia al Partido Colorado de Paraguay mientras continúa como dirigente del club."],
		["2010  /  Honor Colorado","Cartes funda el movimiento Honor Colorado dentro de su partido para promover su candidatura a la presidencia."],
		["Ficción  /  El vestuario","El árbitro muestra una tarjeta amarilla al escudo por perder tiempo. La tarjeta se convierte en una ficha y marca el último punto."],
		["Dato","Cartes dejó la presidencia del club en año de internas."]],
	[
		["1984  /  La Molina","Alberto Fujimori asume el rectorado de la Universidad Nacional Agraria La Molina, en Lima."],
		["1987  /  Los rectores","Fujimori pasa a presidir la Asamblea Nacional de Rectores. También dirige un programa en la televisión pública."],
		["1989  /  Cambio 90","El 5 de octubre, Fujimori inscribe Cambio 90 como movimiento independiente. Al año siguiente competirá por la presidencia."],
		["Ficción  /  Plano de salida","El enjambre dibuja un laberinto alrededor del podio. Un espectador resuelve el recorrido doblando el plano por la mitad."],
		["Dato","El programa de televisión se llamaba Concertando."]],
	[
		["1978  /  La Asamblea","Antes de llegar a la presidencia, Alan García forma parte de la Asamblea Constituyente peruana de 1978."],
		["1980  /  La Cámara","García ocupa un escaño en la Cámara de Diputados. El período parlamentario se extiende hasta 1985."],
		["1982  /  La secretaría","García asume la secretaría general del Partido Aprista Peruano. Tres años después gana la elección presidencial."],
		["Ficción  /  Micrófono abierto","El último golpe de voz hace girar las letras del marcador. Cuando se detienen, anuncian el menú de la cafetería."],
		["Dato","La sigla PAP corresponde al Partido Aprista Peruano."]],
	[
		["1969  /  El aula","Ronald Venetiaan dirige la Algemene Middelbare School. Antes de dirigir la escuela había trabajado como profesor de matemáticas."],
		["1993  /  El relevo","Venetiaan sucede a Henck Arron en la presidencia del Partido Nacional de Surinam, conocido como NPS."],
		["2012  /  Un ciclo largo","Concluye la presidencia de Venetiaan en el NPS, una función que mantuvo durante diecinueve años."],
		["Ficción  /  La incógnita","Los jueces trazan una órbita en la pizarra. La tiza completa una vuelta, vuelve a la mano del campeón y subraya su nombre."],
		["Dato","Estudió matemáticas en los Países Bajos."]],
	[
		["1978  /  Apeldoorn","Chan Santokhi viaja a los Países Bajos para formarse en la academia de policía de Apeldoorn."],
		["1982  /  El ingreso","Tras graduarse, Santokhi se incorpora a la policía de Surinam. Sus primeros destinos incluyen la investigación criminal."],
		["1991  /  La jefatura","Santokhi pasa a dirigir el departamento judicial de la policía. Permanece al frente hasta 2005."],
		["Ficción  /  La red","La red de luz atrapa el confeti antes de que caiga. Un tirón a destiempo deja al jurado cubierto de papelitos."],
		["Dato","Ingresó a la academia con diecinueve años."]],
	[
		["1985  /  En libertad","Con el regreso de la democracia a Uruguay, José Mujica recupera la libertad junto con otros presos políticos."],
		["1989  /  El movimiento","Mujica participa en la fundación del Movimiento de Participación Popular junto con integrantes del MLN y otros grupos de izquierda."],
		["1999  /  La cámara alta","En las elecciones de 1999, Mujica obtiene una banca en el Senado. Ya había ocupado un escaño en la Cámara de Diputados."],
		["Ficción  /  Ronda de mate","El escudo se encoge hasta caber en una mano. Empieza a circular por la tribuna y el árbitro pierde la cuenta de los turnos."],
		["Dato","Mujica volvió a ser elegido senador en 2014."]],
	[
		["1979  /  Progreso","Tabaré Vázquez llega a la presidencia del Club Atlético Progreso, del barrio montevideano de La Teja."],
		["1986  /  El torneo","Progreso gana el Torneo Competencia. El resultado le abre las puertas de la Copa Libertadores de 1987."],
		["1989  /  El campeonato","Progreso gana el campeonato uruguayo de fútbol. Ese mismo año, Vázquez gana las elecciones a la Intendencia de Montevideo."],
		["Ficción  /  El descuento","El cuarto árbitro levanta la tablilla de tiempo adicional. El médico de la liga le toma el pulso al cronómetro y lo manda a descansar."],
		["Dato","Progreso volvió a jugar la Libertadores en 1990."]],
	[
		["1982  /  La organización","Hugo Chávez participa en la fundación de una organización militar clandestina conocida como MBR-200."],
		["1992  /  El 4 de febrero","Chávez encabeza un intento de golpe de Estado contra el presidente Carlos Andrés Pérez. El levantamiento fracasa."],
		["1994  /  La salida","Tras dos años en prisión por el intento de golpe, Chávez recupera la libertad. Recorre Venezuela para organizar su movimiento."],
		["Ficción  /  La frecuencia","El árbitro cambia de emisora para escuchar el resultado. Todas transmiten el mismo eco, excepto una que ya anuncia la revancha."],
		["Dato","En Caracas, uno de los objetivos era el palacio de Miraflores."]],
	[
		["1998  /  La Cámara","Nicolás Maduro participa en la organización del Movimiento V República. En las elecciones de ese año llega a la Cámara de Diputados."],
		["1999  /  La bancada","Al instalarse el Congreso en enero, los diputados de su partido eligen a Maduro como jefe de la bancada."],
		["2000  /  La Asamblea","El 30 de julio, los votantes del Distrito Capital eligen a Maduro para la nueva Asamblea Nacional de Venezuela."],
		["Ficción  /  Ruta circular","La pantalla del autobús anuncia la última parada. Las puertas se abren justo frente a la entrada del torneo y todos vuelven a subir."],
		["Dato","Su grupo contaba con 49 de los 189 diputados en 1999."]]
]

# Rivalries are scripted arcade pairings. Objectives only observe published
# combat events, so they cannot change inputs, damage or the simulation clock.
const DUELS = [
	[2,3,"El relevo de 2017","Correa entregó la presidencia a Moreno. En la plaza imaginaria, el turno cambia con cada ataque.","Bloquea un golpe o haz una parada","block",1],
	[7,8,"Brasil  /  Segunda vuelta","Lula y Bolsonaro disputaron el balotaje de 2022. En esta versión de arcade, el primer especial marca el ritmo.","Conecta tu primer poder  /  S","s0",1],
	[1,4,"Argentina  /  Dos épocas","Perón y Milei llegan desde décadas distintas. Solo en esta plaza de ficción coinciden ante los micrófonos.","Acumula tres impactos en el duelo","hit",3],
	[23,12,"Dos lados de la frontera","Venezuela y Colombia comparten frontera. La antena y la cabalgata de este duelo pertenecen a la sátira.","Haz dos desplazamientos rápidos","dash",2],
	[5,6,"Bolivia  /  Dos épocas","Las reformas de 1953 y la Constitución de 2009 pertenecen a épocas distintas. La liga imagina el encuentro.","Activa el antiaéreo  /  Abajo + S","s3",1],
	[9, 10, "La Moneda", "Un pañuelo de cueca cae en la plaza. Quien lo recoja deberá esquivar primero el siguiente golpe.", "Haz dos desplazamientos rápidos", "dash", 2],
	[13, 14, "Campanas de Guyana", "El reloj da la hora. La campana de la plaza hace de árbitro en este cruce imaginario.", "Conecta tu primer poder  /  S", "s0", 1],
	[15, 16, "El río y la campana", "La costanera se llena de fichas. La primera fila intenta adivinar de dónde llegará el ataque.", "Bloquea dos golpes", "block", 2],
	[17, 18, "El turno del micrófono", "Nadie cede la palabra. El cronómetro marcará la duración de cada intervención.", "Acumula cuatro impactos", "hit", 4],
	[19, 20, "Ángulos de Paramaribo", "El rival traza un arco de luz sobre el muelle. Hay que cortarlo antes de que toque el suelo.", "Activa el antiaéreo  /  Abajo + S", "s3", 1],
	[21, 22, "El mate de la plaza", "La ronda se detiene por un mate. Quien llegue tarde tendrá que abrir la guardia del rival.", "Conecta tu primer poder  /  S", "s0", 1],
	[0, 24, "Tarima y autobús", "El autobús se ha detenido frente al escenario. El público quiere saber quién se queda con el micrófono.", "Acumula tres impactos", "hit", 3]]

static func pairing(a,b):
	for row in DUELS:
		if (row[0] == a and row[1] == b) or (row[1] == a and row[0] == b):
			return row
	return []

static func opponent(id,default_id):
	for row in DUELS:
		if row[0] == id or row[1] == id:
			return row[1] if row[0] == id else row[0]
	return default_id

static func challenge(g):
	if g.s.events.is_empty():
		return
	var row = pairing(g.pick[0],g.pick[1])
	if row.is_empty() or g.goal_hits >= row[6]:
		return
	var key = row[5]
	for event in g.s.events:
		if event.side != 0:
			continue
		var met = event.kind == key or (key == "block" and event.kind == "parry")
		if key in ["s0","s3"]:
			met = event.kind == ("hit" if key == "s0" else "active") and event.detail == g.db[g.pick[0]].book[key].tag
		if met:
			g.goal_hits += 1
			if g.goal_hits >= row[6]:
				return

const EXTRA = [
	"Ficción  /  El alcalde pide un bis y la plaza vota a gritos.",
	"Ficción  /  El árbitro pierde el micrófono. Lo tiene la tribuna.",
	"Ficción  /  La motosierra corta la cinta de llegada en dos.",
	"Ficción  /  La caja registradora anuncia tiempo suplementario.",
	"Ficción  /  La próxima ronda se vota por telepatía.",
	"Ficción  /  El eco convoca otra sesión en plena madrugada.",
	"Ficción  /  Un escudo de luz convierte la plaza en una pista.",
	"Ficción  /  El gabinete pide receso para recargar el escudo."]

static func issue_id(book,route):
	# Do not interleave the new routes into the saved 29-issue catalogue.
	if book < 4:
		return book*2+route
	return book+4 if route == 0 else 29+(book-4)

static func empty():
	var rows = []
	for i in range(ROUTES.size()):
		rows.append([0,0])
	return rows

static func restore(rows):
	var clean = empty()
	if typeof(rows) == TYPE_ARRAY and rows.size() in [8,29,ROUTES.size()]:
		for i in range(rows.size()):
			var row = rows[i]
			if typeof(row) == TYPE_ARRAY and row.size() == 2 and J.bounded(row[0],0,3) and J.bounded(row[1],0,(1<<row[0])-1):
				clean[i] = row.duplicate()
	return clean

static func count(mask):
	return (mask&1)+((mask>>1)&1)+((mask>>2)&1)

static func open_page(g,book,route,page):
	if not J.bounded(book,0,NAMES.size()-1) or not J.bounded(route,0,PARTS[book].size()-1):
		return false
	var issue = issue_id(book,route)
	if not J.bounded(page,0,g.cfg.books[issue][0]):
		return false
	g.mode = "campaign"
	g.seat = 0
	g.series = page
	g.chapter = {"book":book,"route":route,"issue":issue,"seal":false,"slot":0}
	if page != 3:
		var fighter = g.hero if g.hero >= 0 else book
		var rival = RIVALS[issue][page]
		g.pick = [fighter,rival if fighter != rival else book]
		g.stage = SCENES[issue][page]
		g.chapter.slot = SLOTS[route][page]
	return true

static func observe(g):
	if g.chapter.seal:
		return
	for e in g.s.events:
		if e.side == 0 and e.kind == "active" and e.detail == g.db[g.pick[0]].book[B.KEYS[g.chapter.slot]].tag:
			g.chapter.seal = true

static func finish(g):
	if g.s.winner == 0:
		var row = g.cfg.books[g.chapter.issue]
		row[0] = maxi(row[0],g.series+1)
		if g.chapter.seal:
			row[1] |= 1<<g.series
		g.dirty = true
