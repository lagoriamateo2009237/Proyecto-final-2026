ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

TRABAJO FINAL

Lic. Hugo Omar Arias

2026

Año Académico:
TECNICATURA: Técnico en Informática Profesional y Personal
DOCENTES A CARGO:
Lic. Hugo Omar ARIAS
ESPACIO
CURRICULAR:

REDES DE COMUNICACIÓN
PROGRAMACIÓN
INSTALACIÓN Y REEMPLAZO DE COMPONENTES
INTERNOS

LOS CONTENIDOS DE CADA MATERIA SE EVALUAN POR SERPARDO:

PROPUESTA – PRESENTACIÓN DEL PROBLEMA A RESOLVER

"Los alumnos deberán asumir el rol de trabajadores en una empresa de servicios
informáticos, la cual ha sido contratada por FIRULAIS SRL. Esta organización se
trasladará  a  un  nuevo  edificio  y,  como  parte  del  proceso,  planea  adquirir  9
servidores y 300 equipos informáticos nuevos para implementar en sus nuevas
instalaciones. Por ello, FIRULAIS SRL solicita los servicios de su empresa para
llevar a cabo las siguientes tareas:"

EN BASE AL PLANO EN AUTOCAD DE LAS NUEVAS INSTALACIONES

1)  Implementación de Red Corporativa: Conexión Física y Lógica.

a.  Planificación de Infraestructura Física.

i.  Mapeo de Equipos:

1.  Realizar

un

levantamiento

topográfico

por

piso/oficina, registrando en planos.

2.  Herramientas:  AutoCAD,  Lucidchart  o  Visio  con

simbología ANSI/TIA-606-B.

ii.  Requerimientos por Área:

1.  Ejemplo:

Piso  Oficina

Equipos

Puntos
de Red

Notas

Trabajo Final

Página 1

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

1

Gerencia  3  PCs,  1
impresora
láser

4

Cableado
blindado
(EMI)

b.  Presupuesto de Infraestructura Tecnológica:
i.  Cableado estructurado UTP;
ii.  Fichas RJ45;
iii.  Jacks RJ45;
iv.  Pacheras;
v.  Racks;
vi.  Cable canal;
vii.  Puntos de acceso, switchs, repetidores y routers;
viii.  PC’s;
ix.  Servidores;
x.  Impresoras en red;
xi.  Fotocopiadoras en red;
xii.  Plotters en red.

Cálculos de Cableado:

# Fórmula para cable UTP:
metros_totales = (puntos_red * 15m) * 1.2  # +20% para rutas
print(f"Se requieren {metros_totales}m de cable Cat6")

Checklist de Implementación

Fase Física:

Instalación de canaletas y racks (norma TIA-568-A o B o D)

Certificación de cables (fluke test)

Fase Lógica:

Configuración de VLANs por departamento

Políticas de compartición

2)  Armar la planificación del Proyecto.

a.  Utilizar como herramienta Microsoft Project o Open Project;
b.  Establecer un nombre al proyecto;
c.  Establecer las metas a alcanzar;
d.  Establecer una metodología de trabajo individual o grupal;

Trabajo Final

Página 2

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

e.  Establecer  y  ordenar  el  total  de  las  actividades  que  se  van  a

desarrollar en el proyecto;

f.  Establecer para cada una de las actividades una fecha estipulada

de inicio y finalización para el mejor caso;

g.  Establecer para cada una de las actividades una fecha estipulada

de inicio y finalización para el peor caso;

h.  Establecer  para  cada  una  de  las  actividades  los  siguientes

recursos:

i.  Recurso humano;
ii.  Recurso Hardware;
iii.  Recurso Software;
iv.  Costo $;

3)  Realizar  una  simulación  en  software  de  la  futura  red  con  los  sistemas
software GNC o Cisco Packet Tracer. (pueden simular un piso del edificio)

4)  Realizar  y  documentar  un  plan  de  mantenimiento  preventivo  de

computadoras de escritorio.

a.  El  plan  debe  contener  un  objetivo,  metas  a  alcanzar  y  una
metodología de trabajo de como van a encarar el mantenimiento
preventivo;

b.  Registrar en un archivo .xlsx todas las computadoras de la empresa

(por piso, departamento u oficina);

c.  Registrar el año de fabricación, el último mantenimiento preventivo,
las observaciones, y la fecha probable del próximo mantenimiento;

5)  Realizar y documentar un plan de realización de copias de seguridad de

los servidores y los equipos de cada operario (cliente):

a.  El plan debe contener un objetivo general, metas a alcanzar y la
metodología  de  trabajo  a  utilizar  para  alcanzar  el  objetivo  y  las
metas propuestas por el equipo de servicio técnico informático;
b.  Registrar en un archivo .xlsx por equipo, por piso y oficina los tipos

de backups que utilizara

c.  Documentar alguna herramienta de backup automática para cada

equipo. (instalar e implementar).

d.  Documentar alguna herramienta de backup para cada servidor;

6)  Realizar  y  documentar  un  plan  de  mantenimiento  correctivo  de

computadoras de escritorio.

a.  El plan debe contener un objetivo general, metas a alcanzar y la
metodología de trabajo que utilizara el equipo de servicio técnico
informático;

b.  Registrar en un archivo .xlsx todas piezas y repuestos necesarios
según  el  fabricante  y  especificaciones  técnicas  de  las  placas

Trabajo Final

Página 3

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

madres de los equipos de los clientes, como por ejemplo bancos
de memoria, tarjetas de red etc..

c.  Establecer  un  manual  de  procedimientos  para  realizar

la

reparación o intercambio de piezas para:

i.  Placa madre;
ii.  Módulos de memoria;
iii.  Discos SSH o DDH;
iv.  Placas de red;
v.  Placa de Video;
vi.  Fuentes de alimentación cambio de capacitores;

d.  Establecer  un  manual  de  procedimientos  para  diagnosticar  fallas

en los siguientes componentes:

i.  Placa madre;
ii.  Módulos de memoria;
iii.  Discos SSH o DHH;
iv.  Placa de Video;
v.  Placas de red;
vi.  Fuentes de alimentación;
vii.  Controladores o Drivers;
viii.  Pantallazo Azul;
ix.  Reinicio de PC;
x.  Perdida de Datos;

7)  Realizar  la  instalación  y  documentación  de  las  aplicaciones  específicas
para cada operario (aplicaciones de diseño, de desarrollo, de edición de
imágenes,  ofimática,  antivirus  etc.).  (Además,  Deben  explicar  en  que
consiste cada herramienta)

a.  Realizar y documentar instalación de paquete ofimática.

i.  Microsoft Office.
ii.  Open Office.

b.  Realizar y documentar la instalación de Antivirus para Clientes.
c.  Realizar  y  documentar  la  instalación  de  GlassWire  Network

Security.

d.  Realizar y documentar la instalación de LightShot.
e.  Realizar y documentar la instalación de f.lux.
f.  Realizar y documentar la instalación de AutoCad.
g.  Realizar y documentar la instalación de Visual Studio Code.
h.  Realizar y documentar la instalación de Visual Studio 2022.
i.  Realizar y documentar la instalación de Photoshop Elements 12.
j.  Realizar y documentar la instalación de pgAdmin.
k.  Realizar y documentar la instalación de MySql Workbeanch.
l.  Realizar y documentar la instalación de DB Browser SQLCipher.

EN  BASE  A  LA
INSTALACIÓN,  CONFIGURACIÓN  Y  PUESTA  EN
FUNCIONAMIENTO SERVIDOR WINDOWS SERVER – ACTIVE DIRECTORY

Trabajo Final

Página 4

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

8)  Que  cada  usuario  desde  cualquier  computadora  pueda  contar  con  los

permisos apropiados para acceder a la información del servidor.

a.  Instalar, configurar y poner en funcionamiento Active Directory en

el servidor Windows Server.

IMPORTANTE:  El  servidor  debe  tener  dos  particiones  y  en  la
segunda  partición  debe  tener  carpetas  compartidas  para  todos  y
carpetas privadas para los usuarios que se conectan al dominio.

Requisitos críticos:

Disco con dos particiones (C:\ para SO, D:\ para datos).

En D:\, crear:

Carpetas
\\Server\Publicos\Ventas).

públicas:

Acceso

por

departamento

(ej:

Carpetas  privadas:  Acceso
\\Server\Privados\UsuarioA).

restringido  por  usuario

(ej:

b.  Configurar IP;

i.  Asignar IP estática al servidor (ej: 192.168.1.10/24).

ii.  Documentar gateway y DNS.

c.  Realizar y documentar las pruebas de ping entre servidor y clientes;
d.  En  cada  una  de  las  estaciones  de  trabajo  –  cliente  realizar  la
conexión al dominio creado y crear dos carpetas o directorios:

i.  Crear  Usuarios  y  Grupos  de  Usuarios  por  sector,  piso  o

departamento;

ii.  En el Server crear dos particiones un disco C y un disco D;
iii.  En  el  disco  D;  crear  un  directorio  privado,  establecer

seguridad y privilegios de acceso;

iv.  En  el  Disco  D:  crear  un  directorio  público,  establecer
seguridad  y  privilegios  de  acceso  según  la  oficina,  sector,
piso o departamento a la que pertenezca;

v.  En  los  equipos  de  los  usuarios,  realizar  y  documentar  la

configuración de la placa de red

vi.  En  los  equipos  de  los  usuarios  (clientes),  realizar  y
documentar las Pruebas de Conectividad, Acceso directo a

Trabajo Final

Página 5

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

la  unidad  de  Red  carpetas  compartidas,  privadas  y
Departamento
En cada cliente:

Unir equipos al dominio creado.

Verificar acceso a:

Recursos públicos/privados.

Unidades de red mapeadas.

Creación de Usuarios/Grupos:

Estructurar
OU=Ventas,DC=firulais,DC=local).

OU

por

departamento

(ej:

Asignar permisos NTFS y compartidos:

e.  Documentación Obligatoria

i.  Evidencias requeridas:

ii.  Capturas de pantalla de:

iii.  Configuración de IP en servidor/clientes.

iv.  Pruebas de ping exitosas.

v.  Permisos asignados en carpetas (pestaña "Seguridad").

vi.  Informe PDF con:

vii.  Estructura de OU y grupos.

viii.  Problemas encontrados y soluciones aplicadas.

9)  Replicar datos entre servidores. (clusters entre servidores).

a.  Realizar y documentar el clusters de Windows server;

IMPORTANTE:  Debe  tener  configurado  y  detallado  en  la  guía  el
uso del sistema clusters entre servidores;

b.  Configuración del Clúster:
i.  Requisitos Previos:

Trabajo Final

Página 6

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

•  Mínimo  2  servidores  con  Windows
o

Standard

(versión

Server
Datacenter).

ii.  Pasos Clave:

•  Almacenamiento  compartido  (SAN,
iSCSI o discos conectados vía SAS).

•

IPs estáticas y mismo dominio Active
Directory.

•

Instalar el rol "Failover Clustering" en
ambos servidores.

•  Validar

la  configuración  con  el

Asistente de Validación de Clúster.

•  Crear el clúster asignando:

1  Nombre  del  clúster  (ej:  CLUS-

FIRULAIS).

2

IP
192.168.10.50).

del

clúster

(ej:

3  Nodos  miembros

(Servidor1,

Servidor2).

iii.  Configuración de Replicación:

•  Habilitar  "Cluster  Shared  Volumes"
almacenamiento

para

(CSV)
compartido.

•  Configurar réplica de datos mediante:

1  Storage  Replica  (para  réplica

sincrónica/asincrónica).

2  O  DFS  Replication
carpetas específicas).

(para

c.  Documentación Técnica:

Trabajo Final

Página 7

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

Entregables Obligatorios:

Guía Detallada (PDF) que incluya:

Capturas de pantalla de:

Validación exitosa del clúster.

•  powershell

Configuración de réplica (ej: pantalla de Storage Replica).

Diagrama  de  la  arquitectura  del  clúster  (usar  Draw.io  o
Visio).

Comandos PowerShell clave ejecutados:

New-Cluster  -Name  CLUS-FIRULAIS  -Node  Servidor1,
Servidor2 -StaticAddress 192.168.10.50
Pruebas de Failover:

Reporte de pruebas simulando fallos (ej: apagar un nodo y
verificar migración automática)

INSTALAR, CONFIGURAR Y PONER EN FUNCIONAMIENTO UN SERVIDOR
DE BASE DE DATOS

10) Realizar la instalación, configuración y puesta en funcionamiento de de un

servidor de bases de datos:

a.  Realizar y documentar la instalación del sistema operativo Ubuntu
Server.  Este  será  el  sistema  base  para  el  servidor  de  bases  de
datos.

b.  Realizar y documentar la instalación y configuración de SSH;
c.  Realizar y documentar la instalación y configuración de una de las
bases de datos, que puede ser mysql  o mariadb o postgresql.

i.  Es importante que esta instalación y configuración se realice
desde otro equipo con Windows que tenga instalado Putty
para  trabajar  remotamente  con  el  servidor,  detallar  y
documentar los pasos;

d.  Realizar y documentar el clusters del servidor de bases de datos

IMPORTANTE:  Debe  tener  configurado  y  detallado  en  la  guía  o
manuela el uso del sistema clusters.

i.  sincronización  servicio  web  -  balanceador  de  carga  para

aplicaciones WEB;

ASTERISK O ELASTIX

Trabajo Final

Página 8

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

11) Implementar  en  el  edificio  Voip  Voz  sobre  Protocolo  de  Internet  con

Asterisk o Elastix o alguna otra alternativa software.

a.  Guía detalla de la instalación, configuración y puesta en marcha de

la tecnología Voip Voz sobre Protocolo de Internet;
b.  Realizar y documentar las pruebas de funcionamiento;

FIREWALL

12) Implementar un servidor mikrotik, IPECOP, coyote o pfSense

a.  Guía  detallada  de  la  instalación,  configuración  y  puesta  en

funcionamiento de un servidor firewall;

b.  Realizar y documentar las pruebas de funcionamiento del servidor;

INSTALAR, CONFIGURAR Y PONER EN FUNCIONAMIENTO SERVIDOR DE
CORREO ELECTRONICO

13) Instalar,  Configurar  y  poner  en  funcionamiento  un  Servidor  de  Correo

Electrónico:

a.  Instalar como base de sistema operativo la distribución Centos 8 o

9 o 10;

b.  Configurar placa de red, establecer y documentar el número de IP;
c.  Realizar pruebas de conectividad, documentar trazado de ip;
d.  Realizar y documentar la instalación y configuración de SSH;
e.  Es importante que esta instalación y configuración se realice desde
otro equipo con Windows que tenga instalado Putty para trabajar
remotamente con el servidor, detallar y documentar los pasos;
f.  Habilitar  el  usuario  root,  establecer  para  este  usuario  un  nuevo

password. Documentar el procedimiento por consola.

g.  Realizar  y  documentar  la  instalación,  configuración  y  puesta  en

funcionamiento del servicio de correo electrónico;

h.  Realizar  y  documentar  las  pruebas  de  intercambio  de  correo

electrónicos entre clientes;

INSTALAR, CONFIGURAR Y PONER EN FUNCIONAMIENTO SERVIDOR DE
ARCHIVOS SAMBA

14)  Instalar, configurar y poner en  funcionamiento  un  Servidor de Archivos

Samba:

a.  Instalar como base de sistema operativo la distribución Centos 8 o

9 o 10;

b.  Configurar la dirección de la placa de red, establecer y documentar

el número de IP;

c.  Realizar pruebas de conectividad, documentar trazado de IP;
d.  Realizar y documentar la instalación y configuración de SSH;

Trabajo Final

Página 9

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

e.  Es importante que esta instalación y configuración se realice desde
otro equipo con Windows que tenga instalado Putty para trabajar
remotamente con el servidor, detallar y documentar los pasos;
f.  Habilitar  el  usuario  root,  establecer  para  este  usuario  un  nuevo
password.  Documentar  el  procedimiento  el  cual  es  realizado  por
consola;

g.  Realizar  y  documentar  la  instalación,  configuración  y  puesta  en

funcionamiento de samba;

h.  Realizar y documentar las pruebas de intercambio de archivos con

samba entre diversos clientes;

INSTALAR, CONFIGURAR Y PONER EN FUNCIONAMIENTO UN SERVIDOR
WEB

15)  Instalar, configurar y poner en funcionamiento un Servidor WEB:

a.  Instalar  como  base  de  sistema  operativo  la  distribución  Ubuntu

Server;

b.  Configurar la dirección de la placa de red, establecer y documentar

el número de IP;

c.  Realizar pruebas de conectividad, documentar trazado de IP;
d.  Habilitar  el  usuario  root,  establecer  para  este  usuario  un  nuevo
password.  Documentar  el  procedimiento  el  cual  es  realizado  por
consola;

e.  Realizar y documentar la instalación y configuración de SSH;
f.  Es importante que esta instalación y configuración se realice desde
otro equipo con Windows que tenga instalado Putty para trabajar
remotamente con el servidor, detallar y documentar los pasos;
g.  Realizar y documentar la instalación de NGINX como servidor web;
h.  Realizar y documentar la instalación de PHP;
i.  Realizar  y  documentar  las  pruebas  del  servidor  web  con  la

APLICACIÓN DEL SISTEMA INFORMATICO WEB;

INSTALAR, CONFIGURAR Y PONER EN FUNCIONAMIENTO UN SERVIDOR
FTP

16)  Instalar, configurar y poner en funcionamiento un servidor FTP;

a.  Instalar  como  base  de  sistema  operativo  la  distribución  Ubuntu

Server;

b.  Configurar la dirección de la placa de red, establecer y documentar

el número de IP;

c.  Realizar pruebas de conectividad, documentar trazado de IP;
d.  Habilitar  el  usuario  root,  establecer  para  este  usuario  un  nuevo
password.  Documentar  el  procedimiento  el  cual  es  realizado  por
consola;

e.  Realizar y documentar la instalación y configuración de SSH;

Trabajo Final

Página 10

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

f.  Es importante que esta instalación y configuración se realice desde
otro equipo con Windows que tenga instalado Putty para trabajar
remotamente con el servidor, detallar y documentar los pasos;
g.  Realizar  y  documentar  la  instalación,  configuración  y  puesta  en

funcionamiento del servidor ftp;

h.  Realizar  y  documentar  la  instalación,  configuración  y  puesta  en
funcionamiento en una maquina cliente Windows el cliente ftp;
i.  Realizar y documentar las pruebas de intercambio, subida y bajada

de archivos a través del servicio ftp;

REALIZAR UN SISTEMA SOFTWARE INFORMÁTICO WEB

17)  Realizar, un sistema software informático web;

a.  Definir lo siguiente;

i.  Que es un sistema en despliegue;
ii.  Que es un sistema MVC;
iii.  Que es CSS;
iv.  Que es HTML;
v.  Que es Javascripts;
vi.  Que es PHP;

b.  Definir que producto software que van a desarrollar, debe realizar
una  pequeña  oración  describiendo  que  es  lo  que  su  producto
software para a realizar, especificando detalles de lo que se quiere
resolver y realizar;

c.  Una vez definido el producto, deben especificar que metodología
de  desarrollo  de  software  van  a  aplicar,  deben  investigar  y
documentar que metodología implementaran. Ejemplos:

i.  Cascada;
ii.  Prototipado;
iii.  Espiral;
iv.  Incremental;
v.  Scrum;

d.  Deben especificar en la planificación los tiempos de desarrollo del
software  según  el  criterio  que  hayan  elegido  como  modelo  o
metodología de desarrollo;

e.  Una vez identifica el problema a resolver “la definición del producto
los  actores  que
software  a  desarrollar”,  deben
intervendrán en la abstracción de datos para plasmarlos luego en
las bases de datos:

identificar

i.  Deben elegir que motor de bases de datos que van a utilizar,
según  la  elección, ese  será  luego el servidor  de  bases de
datos que deben implementar:

a.  Diagramar  las  bases  de  datos  realizar  los

diagramas de entidad de relación

f.  Realizar  y  documentar  la  instalación,  configuración  y  puesta  en

funcionamiento de XAMPP;

Trabajo Final

Página 11

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

i.  Especificar la versión de PHP que van a utilizar para luego
implementarla  en  el  servidor  WEB,  de  tal  manera  de
respetar la versión;

g.  Según  la  metodología  que  hayan  elegido,  deben  realizar  y
documentar  todo  el  proceso  de  desarrollo;  estableciendo  en  la
planificación los tiempo, actividades y recursos asignados a cada
una de las tareas a trabajar.

REALIZAR LA IMPLEMENTACION DE UN AGENTE IA EN HERMES

18)  Considerando  el  siguiente  escenario:  Deben  desplegar  un  servidor
Ubuntu  Server virtualizado  que  aloje  un agente de  IA  construido con  el
framework Hermes. Dicho agente debe estar integrado con un modelo de
lenguaje (ya sea local, mediante Ollama, o externo, a través de una API
REST) para analizar documentos de texto. La entrada de documentos se
realizará  mediante  la  recepción  de  correos  electrónicos  (con  archivos
adjuntos de texto/PDF), y el agente deberá extraer el contenido, generar
un resumen automático  y, finalmente, enviar ese resumen a un usuario
final a través de una API de mensajería (WhatsApp o Telegram). ¿Qué
pasos técnicos y arquitectónicos seguirían para lograr este flujo completo,
y  qué  consideraciones  de  seguridad  y  rendimiento  tendrían  en  cuenta
para que el sistema funcione de manera autónoma y eficiente?

19)  Realizar al final del documento un glosario de todos los términos técnicos

vistos en este proyecto.

20)  Incluir en el documento la bibliografía utilizada.

CRITERIOS GENERALES – EVALUACIÓN DE LA DOCUMENTACIÓN

1-  Redacción comprensible y clara.
2-  Cumplimiento de reglas ortográficas.
3-  Presencia  de  los  ítems  y/o  puntos  solicitados  para  cada  uno  de  los

“Pasos” del trabajo.

4-  Adecuación a las pautas de trabajo, formato y presentación establecidas.
Referencia  a  la  bibliografía  y  páginas  web  consultadas,  respetando  las
Normas APA 7° edición.

5-  El trabajo debe ser enviado en archivo en formato PDF.

Trabajo Final

Página 12

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

6-  Las  imágenes  fotográficas,  datos,  croquis  y  el  resto  del  material
complementario se deben incorporar en un anexo específico en el mismo
documento.

7-  Citas y referencias de fuentes bibliográficas consultadas.
8-  La  documentación  debe  tener  una  conclusión  final,  donde  detalle  su
perspectiva final o nuevas que tenga sobre el trabajo final, esta conclusión
debe ser coherente y clara, un resumen de los puntos mas relevantes que
se han presentado a lo largo de la propuesta presentada.

METODOLOGIA DE “COMO” ORGANIZAR EL TRABAJO

1) Establecer el equipo de trabajo:

(a) Los  alumnos  pueden  optar  por  trabajar  en  grupo  (de  3  o  4

integrantes) o de manera individual.

(b) En  caso  de  elegir  la  modalidad  grupal,  el  equipo  deberá

mantenerse dentro del rango establecido (3-4 personas).

(c) Si  un  integrante  decide  retirarse  del  grupo  en  cualquier
trabajando

continuar

momento  del  proyecto,  podrá
individualmente.

(d) Se  permite

individuos,
la  colaboración  entre  grupos  o
incluyendo  el  intercambio  de  conocimientos  o  materiales,
siempre  que
las  normas  académicas
cumplan
correspondientes (ej.: citar fuentes, evitar plagio, etc.).

se

2) Organizar las actividades en un archivo .xlsx o .ods;

(a) Principio de responsabilidad única en las actividades:

Una vez organizadas las actividades, cada una debe enfocarse
en una única tarea específica y ser autónoma en su ejecución.
Esto garantiza claridad y facilita la gestión del proyecto.

Ejemplo práctico:
Si  la  actividad  general  es  "Instalar,  configurar  y  poner  en
funcionamiento  un  servidor  web",  esta  debe  dividirse  en
subtareas independientes, cada una con un objetivo único:

Actividad

Actividad “dividida”

Instalar un servidor web

Trabajo Final

Página 13

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

Instalar,  configurar  y  poner  en
funcionamiento un servidor web

Configurar un servidor web

Poner  en
servidor web

funcionamiento  un

Objetivo: Cada subtarea debe resolver un único punto crítico,
evitando solapamientos o ambigüedades.

(b) Planificación de actividades con dependencias y recursos:

Una vez definida cada actividad única, se debe:

•  Asignar

los

recursos  necesarios

(humanos, técnicos y temporales)

•  Respetar

las  dependencias  entre
actividades  (no  iniciar  una  tarea  sin
completar sus predecesoras)

•  Estimar  tiempos  realistas  para  cada

etapa

Nro

Actividades

Recursos

1

Instalar un servidor web

2

3

Configurar un servidor
web

Poner en funcionamiento
el servidor web realizar
pruebas

Servidor #1
Notebook # 2
SO Ubuntu server
Alumno 1
Alumno 2
Servidor # 1
Notebook # 4
SO Ubuntu server
Alumno 3
Alumno 4
Servidor # 1
Notebook # 1
Notebook # 4
SO Ubuntu server
Alumno 1
Alumno 2
Alumno 3
Alumno 4

Tiemp
o
estim
ado
1 día

Actividad
predecesora

-

3 días

Actividad N° 1

7 días

Actividad N° 2

(c) Sistematización de la planificación en herramientas de gestión:

Una  vez  completada  la  planificación  detallada  de  actividades
(con su descomposición en tareas únicas, recursos asignados
y dependencias establecidas), se procederá a:

Trabajo Final

Página 14

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

1.  Digitalización en herramientas especializadas:

a.  Implementar  el  plan  en  software  de  gestión  de

proyectos (Microsoft Project o OpenProject)

b.  Verificar  que  todas  las  relaciones  de  precedencia  y

asignaciones se reflejen correctamente

2.  Generación de documentación adjunta:

a.  Exportar el cronograma resultante a formato PDF

b.  Incluirlo  como  Anexo  A  (o  según  numeración
correspondiente) en la documentación principal

c.  Asegurar  que  mantenga  legibilidad  (ajustar  zoom,

distribución en páginas)

Requisitos técnicos:
✔ Formato PDF/A para preservación a largo plazo
✔ Resolución mínima de 300 ppp para garantizar lectura clara
✔ Incluir metadatos descriptivos (autor, fecha, versión)
✔  Numeración  de  páginas  coherente  con  el  documento
principal

Ejemplo de estructura recomendada:

ANEXO A - PLANIFICACIÓN DE PROYECTO
   A.1 Diagrama de Gantt (vista general)
   A.2 Listado de tareas con recursos
   A.3 Rutas críticas identificadas

3) Estructura y criterios de documentación.

El documento final deberá cumplir con los siguientes estándares formales y
técnicos:

1.  Estructura básica obligatoria:

a.  Portada

b.  Logo institucional/empresarial

Trabajo Final

Página 15

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

c.  Nombre del proyecto

d.  Integrantes del equipo

e.  Fecha de entrega

2.  Índice

a.  Numeración jerárquica (1., 1.1, 1.1.1)

b.  Paginación precisa

3.  Introducción técnica

(b) En  la  introducción,  ustedes  como  una  empresa  de  servicios
deben especificar los criterios técnicos que plasmaran a lo largo
del trabajo.

4) Planificación Física y Presupuestaria.

Fase 1: Organización de Actividades Técnicas

1.  Análisis de Infraestructura

a.  Interpretación  de  planos  arquitectónicos  (escalas,
rutas  de  cableado

distribución  de  espacios,
existentes)

b.  Identificación de zonas críticas:

 Sala de servidores (racks, UPS, refrigeración)

i.
ii.   Puntos de acceso WiFi (cobertura por piso)
iii.   Ubicación de puestos de trabajo

2.  Inventario Técnico

- [ ] Equipos terminales: PCs/notebooks (300 unidades)
- [ ] Nodos de red: Switches, routers, puntos de acceso
- [ ] Cableado estructurado: UTP Cat6 (metros lineales)
- [ ] Accesorios: Patch panels, conectores RJ45,
canaletas

Fase 2: Elaboración de Presupuesto

Metodología de Cálculo:

Trabajo Final

Página 16

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

Rubro

Cálculo

Ejemplo FIRULAIS SRL

Cableado UTP

(m² edificio × 0.15) + 20% margen  500m² × 0.15 = 75m +

Mano de obra

8h/piso × $[tarifa local]

Licencias
software

N° equipos × costo licencia
volumen

15m reserva

3 pisos × $120.000 =
$360.000

Checklist de Validación:

✓ Cotización con 3 proveedores homologados

✓ Incluir costos logísticos (transporte, almacenamiento)

✓ Presupuesto en formato editable (Excel) y PDF firmado

Trabajo Final

Página 17

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

5) Directrices de Trabajo Grupal:

(a) Gestión de Esfuerzo y Complejidad.

(i)  Clasificación de actividades:

1.  Tareas  críticas:  Requieren  mayor  dedicación

(ej:

configuración de servidores).

2.  Tareas rutinarias: De baja complejidad (ej: inventario de

equipos).

(ii)  Recomendación:
1.  "Asignar

roles  según  competencias

técnicas  y
disponibilidad, equilibrando carga laboral mediante una
matriz de habilidades."

Trabajo Final

Página 18

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

(b) Criterios de Evaluación.

(i)  Enfoque holístico:

La calificación considerará:
1. Integración de todas las fases del proyecto
2. Cumplimiento de plazos globales
3. Calidad técnica unificada
Nota:  No  habrá  evaluaciones  parciales  por  actividades
individuales.

(c) Acceso a la Información.

(i)  Protocolo obligatorio:

1.  Repositorio  centralizado  (GitHub/Google  Drive  con

permisos de edición grupal)

2.  Documentación actualizada diariamente.
compartidas  mediante
3.  Credenciales

contraseñas (Bitwarden/LastPass)

gestor

de

(d) Si algún integrante del grupo decide retirarse del grupo, no se
le debe retener la documentación y las máquinas virtuales en
las que haya o no trabajado. Para este caso deben elaborar un
contrato  entre  los  integrantes  donde  se  respeten  las  pautas
conformadas y aceptadas por todos los individuos del grupo.

6) Gestión del Proyecto: Organización, Planificación y Dirección:

(1) Organización de Actividades:

(a) Definición de prioridades:

•  Actividades  críticas:  Deben  iniciarse
primero (ej: instalación de servidores).

•  Actividades dependientes: Requieren
la  finalización  previa  de  otras  tareas
red  post-
(ej:  configuración  de
instalación).

•  Actividades  paralelizables:  Pueden
ejecutarse
(ej:
inventario  de  equipos  y  cableado
estructurado).

simultáneamente

(b) Herramienta recomendada:

Trabajo Final

Página 19

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

•  Diagrama  de  Gantt  para  visualizar

dependencias y flujo de trabajo.

(2) Planificación de Tiempos y Recursos:

(a) Cronograma detallado:

•  Fechas de inicio y fin por actividad.

•  Asignación  clara  de  responsables  y

recursos

(3) Liderazgo y Documentación:

(a) Rol del Director de Proyecto:

•  Coordinar reuniones semanales para

revisar avances

•  Asegurar  que  todos  los  miembros
tengan  acceso  a  la  documentación
actualizada.

•  Redactar actas de reunión con:

✓ Objetivos cumplidos.
✓ Tareas pendientes.
✓ Decisiones clave.

(b) Metodología recomendada:

•  SMART

para

objetivos
(Específicos,  Medibles,  Alcanzables,
Relevantes, Temporales).

definir

7) Herramientas de Gestión de Proyectos:

Para  una  organización  eficiente  de  roles,  actividades  y  recursos,  se
recomienda utilizar herramientas de gestión que faciliten la planificación y el
seguimiento del proyecto. A continuación, se presentan algunas opciones:

(a) Plantillas de Proyecto

Definición:

Trabajo Final

Página 20

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Estructuras prediseñadas que incluyen:

Lic. Hugo Omar Arias

Beneficios:

•  Objetivos claros
•  Cronogramas
•  Asignación

de

roles

y

responsabilidades
•  Listas de recursos

•  Ahorran  tiempo  en  la  creación  de

documentos.

•  Garantizan

coherencia

en

la

estructura del proyecto

(b) Ejemplos de Plantillas Recomendadas:

Herramienta

Enlace

Características

Asana

Smartsheet

https://asana.com/es/templates/cross-
functional-project-plan

Ideal  para  equipos  con
roles cruzados

https://es.smartsheet.com/free-
project-proposal-templates

Útil  para  planificación
detallada y presupuestos

(c) Flexibilidad en la Elección:

No es obligatorio usar las plantillas mencionadas.

Los grupos pueden:

•  Utilizar  otras  herramientas  (Trello,

Notion, ClickUp).

•  Crear  sus  propios  formatos,  siempre

que sean:
✔  Claros:  Fácil  comprensión  para
todos los miembros.
✔  Coherentes:  Misma  estructura  en
toda la documentación.
✔  Accesibles:  Almacenados  en  una
ubicación  compartida  (Google  Drive,
GitHub).

Trabajo Final

Página 21

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

8) Enfoque Profesional como Empresa de Servicios Informáticos.

Como equipo de una empresa de servicios TI contratada por FIRULAIS SRL,
deben adoptar una mentalidad proactiva y resolutiva, garantizando soluciones
técnicas coherentes y oportunas.

(a) Compromiso con el Cliente.

(i)  Objetivo principal:

Resolver  las  necesidades  específicas  de  FIRULAIS  SRL,
alineadas con:

•  Requerimientos
(infraestructura,
funcionalidad).

técnicos
seguridad,

•  Plazos  establecidos  (6  meses  de

ejecución)

(ii)  Metodología de trabajo:

•  Análisis  continuo  de  problemas
emergentes durante el proyecto.

•  Documentación

soluciones
implementadas  (para  replicabilidad  y
auditoría).

de

(b) Palabras Clave del Proyecto:

(i)  BUSCAR RESOLVER:

•  Enfoque  en  soluciones  prácticas,  no

solo en identificar problemas.

•  Ejemplo: "Si hay un cuello de botella
en  el  ancho  de  banda,  proponer
upgrades de hardware o optimización
de QoS."

(ii)  SER AUTODIDACTAS

Trabajo Final

Página 22

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

•  Autoformación  en

tecnologías  no
dominadas (ej: configurar VLANs si es
necesario).

•  Uso de recursos abiertos:

[Documentación

-
Server](https://ubuntu.com/server/docs)
-
Cisco
Academy](https://www.netacad.com/)

[Cursos

oficial

en

de

Ubuntu

Networking

Cronograma Clave

Hito

Fecha

Inicio del proyecto

07/09/2026

Entrega final

13/12/2026 - 20/12/2026

Trabajo Final

Página 23

ESCUELA INDUSTRIAL Nº 4
“José Menéndez”

Lic. Hugo Omar Arias

Trabajo Final

Página 24

