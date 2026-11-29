# Informe de cableado de red – Planta Baja y 3ra Planta

**Plano de trabajo:** `plano de redes - trabajo.dwg` (copia de `plano de redes.dwg`; el original quedó sin modificar)
**Carpeta:** `Documentos/5ºInformatica/Proyecto Final Hugo/`
**Herramienta:** OpenCADStudio (las mediciones salen de la geometría del dibujo, no de una estimación a ojo)
**Fecha:** 25/10/2026

---

## 1. Resumen

| Planta | Ubicación del switch | Bocas / cables | Metros de cable | Metros de recorrido dibujado |
|---|---|:---:|---:|---:|
| Planta Baja | Escalera, al lado del baño de hombres (bloque existente) | 22 | 280,25 m | 72,05 m |
| 3ra Planta | Escalera, misma posición que en Planta Baja (dibujado nuevo) | 15 | 196,99 m | 69,78 m |
| **Total** | | **37** | **477,24 m** | **141,83 m** |

- **Metros de cable** es lo que hay que comprar de UTP (en planta). Cada computadora o equipo tiene su propio cable hasta el switch.
- **Metros de recorrido dibujado** es la longitud de canalización: por cada tramo de pared pasa un mazo de varios cables.

---

## 2. Verificación del plano

### 2.1 Unidad y escala

- El archivo no declara unidad (INSUNITS = 0).
- Las cotas del plano están explotadas (son líneas y textos, no objetos de cota), así que la verificación se hizo a mano:
  - El texto de cota **"6,5"** tiene sus puntas de flecha en y = 152,0995 y y = 158,5995 → distancia **6,500**.
- **Conclusión: 1 unidad de dibujo = 1 metro, dibujo a escala 1:1.**

### 2.2 Plantas del plano

| Planta | Posición en la hoja | Zona aproximada (m) |
|---|---|---|
| Planta Baja | arriba a la izquierda | x 217–246 · y 171–176,5 |
| 1ra Planta | abajo a la izquierda | x 217–246 · y 152–158 |
| 3ra Planta | arriba a la derecha | x 272,6–300,7 · y 170,3–177,3 |
| 2da Planta | abajo a la derecha | x 272–302 · y 152–158 (tiene "Sala de servidores") |

### 2.3 Capas usadas para el trabajo

| Capa | Contenido | Observaciones |
|---|---|---|
| **Cableado** | Recorridos de los cables (polilíneas azules) | Ya existía en el plano y estaba vacía |
| **Layer1** | Cotas de los cables y textos "N UTP" | Ya existía vacía; le cambié el color a verde y el tipo de línea a continua. Se puede renombrar (por ejemplo a COTAS-CABLEADO) desde el administrador de capas |
| **0** | Las líneas azules existentes de Planta Baja y el switch dibujado en 3ra Planta | Las líneas existentes quedaron como estaban |

**Estilo de cota:** modifiqué el estilo STANDARD (ningún objeto del plano lo usaba): texto de 0,07 m, flechas de 0,05 m, 2 decimales con coma, texto sobre la línea.

---

## 3. Criterios de diseño

1. **Un cable por equipo.** Cada computadora, impresora o fotocopiadora tiene su propio cable UTP hasta el switch. No se encadenan de PC en PC.
2. **Mazos por las paredes.** Los cables viajan juntos por dentro del espesor de las paredes (líneas centrales de muro) y se separan con una bajada corta hacia cada escritorio.
3. **Recorridos ortogonales.** Solo tramos horizontales y verticales, como las líneas existentes que ya tenía el plano en Planta Baja.
4. **Medición.** Para cada cable se mide el recorrido completo desde el switch hasta su equipo, siguiendo el camino dibujado. Si 10 cables comparten un tramo de pared, ese tramo cuenta 10 veces en el total de cable.
5. **Control cruzado.** La suma de (longitud de cada tramo × cables que pasan por él) da el mismo total de cada planta: 280,25 m y 196,99 m.
6. **Impresoras/fotocopiadoras.** Los muebles largos del plano (bloque `of38-1`) son fotocopiadoras/impresoras. Se cuenta un cable para cada una. Si alguna no va a la red, se resta su fila.

---

## 4. Planta Baja

### 4.1 Switch

- **Ubicación:** bloque existente en la parte superior de la escalera, al lado del baño de hombres.
- **Coordenadas:** x 232,00–232,58 · y 175,75–176,17.

### 4.2 Equipos por sector

| Sector | Computadoras | Impresoras/fotocopiadoras | Cables |
|---|:---:|:---:|:---:|
| Administración | 4 (mesa de 4 puestos) | 1 | 5 |
| Mesa Entrada | 2 | 1 | 3 |
| Seguridad y Entrada (izq.) | 1 | – | 1 |
| Archivo | 1 | – | 1 |
| Medicina Laboral | 2 | 1 | 3 |
| Despacho | 1 | 1 | 2 |
| Asuntos Laborales | 6 (mesa de 4 + mesa de 2) | – | 6 |
| Seguridad y Entrada (der.) | 1 | – | 1 |
| **Total** | **18** | **4** | **22** |

### 4.3 Metros de cable por boca

| # | Boca | Equipos | m por cable | Cables | Metros |
|---|------|:-------:|------------:|:------:|-------:|
| 1 | Administración – mesa de 4 puestos | 4 PC | 15,20 | 4 | 60,80 |
| 2 | Administración – impresora/fotocopiadora | 1 | 17,76 | 1 | 17,76 |
| 3 | Mesa Entrada – impresora/fotocopiadora | 1 | 8,72 | 1 | 8,72 |
| 4 | Mesa Entrada – escritorio izq. | 1 PC | 11,95 | 1 | 11,95 |
| 5 | Mesa Entrada – escritorio der. | 1 PC | 10,37 | 1 | 10,37 |
| 6 | Seguridad y Entrada (izq.) – escritorio | 1 PC | 13,74 | 1 | 13,74 |
| 7 | Archivo – escritorio | 1 PC | 12,06 | 1 | 12,06 |
| 8 | Medicina Laboral – escritorio der. | 1 PC | 6,95 | 1 | 6,95 |
| 9 | Medicina Laboral – escritorio izq. | 1 PC | 5,08 | 1 | 5,08 |
| 10 | Medicina Laboral – impresora/fotocopiadora | 1 | 7,87 | 1 | 7,87 |
| 11 | Despacho – impresora/fotocopiadora | 1 | 8,56 | 1 | 8,56 |
| 12 | Despacho – escritorio | 1 PC | 12,09 | 1 | 12,09 |
| 13 | Asuntos Laborales – mesa de 4 puestos | 4 PC | 12,88 | 4 | 51,52 |
| 14 | Asuntos Laborales – mesa de 2 puestos | 2 PC | 18,24 | 2 | 36,48 |
| 15 | Seguridad y Entrada (der.) – escritorio | 1 PC | 16,30 | 1 | 16,30 |
| | **Total Planta Baja** | | | **22** | **280,25 m** |

- Cable más largo: 18,24 m (mesa de 2 de Asuntos Laborales).
- Cable más corto: 5,08 m (Medicina Laboral, escritorio izq.).

### 4.4 Recorridos dibujados (canalización)

| Tramo (handle) | Recorrido | Metros | Origen |
|---|---|---:|---|
| 218DE | Switch → pared superior → unión con la red existente | 5,39 | nuevo |
| 218DF | Pared superior → mesa de 4 de Administración | 14,98 | nuevo |
| 218E0 | Pared Administración/Mesa Entrada → pared inferior → impresora de Administración | 7,16 | nuevo |
| 218E1 | Impresora de Mesa Entrada | 0,12 | nuevo |
| 218E2 | Pared Mesa Entrada/Cocina → escritorio izq. de Mesa Entrada | 5,11 | nuevo |
| 218E3 | Escritorio der. de Mesa Entrada | 0,11 | nuevo |
| 218E4 | Seguridad y Entrada (izq.) | 2,23 | nuevo |
| 218E5 | Pared oeste de Archivo → escritorio | 2,88 | nuevo |
| 218E6 | Switch → pared de la escalera → Medicina Laboral, escritorio der. | 6,95 | nuevo |
| 218E7 | Medicina Laboral, escritorio izq. | 0,11 | nuevo |
| 218E8 | Pared oeste de Medicina Laboral → impresora | 3,87 | nuevo |
| 201EA | Despacho / pared superior / mesa de 4 de Asuntos Laborales | 9,01 | existente |
| 201ED | Escritorio de Despacho / mesa de 4 de Asuntos Laborales | 2,52 | existente |
| 201F9 | Mesa de 2 de Asuntos Laborales / Seguridad y Entrada (der.) | 5,70 | existente |
| 20201 | Bajada hasta la pared inferior | 5,91 | existente |
| | **Total de recorrido** | **72,05 m** | |

### 4.5 Mazos principales (cables que pasan por cada tramo)

| Tramo | Cables | Longitud (m) |
|---|:---:|---:|
| Bajada del switch a la pared superior | 19 | 0,22 |
| Pared superior, del switch hacia Mesa Entrada / Administración | 10 | 6,62 |
| Pared superior, del switch hacia Despacho / Asuntos Laborales | 9 | 5,17 |
| Pared superior, entre Mesa Entrada y la impresora de Mesa Entrada | 6 | 1,76 |
| Pared superior, entre la impresora de Mesa Entrada y Administración | 5 | 2,00 |
| Pared superior sobre Despacho, hacia Asuntos Laborales | 5 | 4,40 |
| Bajada a la mesa de 4 de Administración | 4 | 2,37 |
| Bajada por la pared Mesa Entrada/Cocina | 4 | 2,34 |
| Bajada a la mesa de 4 de Asuntos Laborales | 4 | 1,27 |
| Pared de la escalera hacia Medicina Laboral | 3 | 2,74 |
| Bajada a la pared inferior (Asuntos Laborales / Seguridad der.) | 3 | 3,05 |

Al switch llegan 22 cables: 19 por la pared superior y 3 por la pared de la escalera (Medicina Laboral). Estos números sirven para elegir el tamaño de la canaleta o bandeja de cada tramo.

### 4.6 Observaciones de Planta Baja

- **Mesa Entrada y Seguridad y Entrada (izq.) son un mismo ambiente abierto.** Lo que parece una pared entre ellos es una cota explotada, por eso ese cable cruza el piso.
- **Las líneas azules que ya tenía el plano** (Despacho, Asuntos Laborales y Seguridad der.) no llegaban al switch. Las uní con el tramo 218DE y no las modifiqué. Dos de ellas empiezan en x = 243,51 y no se unen entre sí.
- **Cotas:** 37 cotas alineadas, una por tramo recto.
- **Textos:** 15 textos "N UTP" (4 UTP, 2 UTP y 1 UTP), uno por mesa o equipo.

---

## 5. 3ra Planta

### 5.1 Switch

- **Ubicación:** la 3ra Planta no tenía switch dibujado. Lo dibujé en la parte superior de la escalera, en la misma posición relativa que el de Planta Baja (capa 0).
- **Coordenadas:** x 287,10–287,68 · y 176,52–176,94.

### 5.2 Equipos por sector

| Sector | Computadoras | Impresoras/fotocopiadoras | Cables |
|---|:---:|:---:|:---:|
| Presidencia | 1 | – | 1 |
| Secretaría de Presidencia | 2 | 1 | 3 |
| Mesa Entrada | 1 | – | 1 |
| Dirección Obras | 5 | 1 | 6 |
| Ingeniero Jefe | 1 | 1 | 2 |
| Secretarios | 2 | – | 2 |
| **Total** | **12** | **3** | **15** |

### 5.3 Metros de cable por boca

| # | Boca | Equipos | Metros |
|---|------|:-------:|-------:|
| 1 | Presidencia – escritorio | 1 PC | 13,01 |
| 2 | Secretaría de Presidencia – impresora/fotocopiadora | 1 | 15,10 |
| 3 | Secretaría de Presidencia – escritorio izq. | 1 PC | 16,28 |
| 4 | Secretaría de Presidencia – escritorio der. | 1 PC | 15,07 |
| 5 | Mesa Entrada – escritorio | 1 PC | 13,14 |
| 6 | Dirección Obras – escritorio junto a la escalera | 1 PC | 4,51 |
| 7 | Dirección Obras – escritorio 1 | 1 PC | 9,66 |
| 8 | Dirección Obras – escritorio 2 | 1 PC | 10,87 |
| 9 | Dirección Obras – escritorio 3 | 1 PC | 12,09 |
| 10 | Dirección Obras – escritorio 4 | 1 PC | 13,31 |
| 11 | Dirección Obras – impresora/fotocopiadora | 1 | 8,41 |
| 12 | Ingeniero Jefe – escritorio | 1 PC | 12,56 |
| 13 | Ingeniero Jefe – impresora/fotocopiadora | 1 | 15,44 |
| 14 | Secretarios – escritorio izq. | 1 PC | 19,39 |
| 15 | Secretarios – escritorio der. | 1 PC | 18,17 |
| | **Total 3ra Planta** | **15 cables** | **196,99 m** |

- Cable más largo: 19,39 m (Secretarios, escritorio izq.).
- Cable más corto: 4,51 m (Dirección Obras, escritorio junto a la escalera).

### 5.4 Recorridos dibujados (canalización)

| Tramo (handle) | Recorrido | Metros |
|---|---|---:|
| 2191E | Switch → pared superior → Presidencia | 13,01 |
| 21922 | Pared Presidencia/Secretaría → impresora de Secretaría | 4,38 |
| 2191F | Pared oeste de la escalera → pared inferior → Secretaría, escritorio izq. | 14,11 |
| 21921 | Secretaría, escritorio der. | 0,12 |
| 21920 | Mesa Entrada | 0,50 |
| 21923 | Pared superior → pared este → Secretarios, escritorio izq. | 19,17 |
| 21924 | Secretarios, escritorio der. | 0,15 |
| 21925 | Ingeniero Jefe, impresora | 0,16 |
| 21926 | Ingeniero Jefe, escritorio | 0,68 |
| 21927 | Pared de la cocina → Dirección Obras, impresora | 3,47 |
| 21928 | Switch → pared este de la escalera → pared inferior → Dirección Obras, escritorio 4 | 13,31 |
| 21929 / 2192A / 2192B | Dirección Obras, escritorios 3, 2 y 1 | 0,36 |
| 2192C | Dirección Obras, escritorio junto a la escalera | 0,36 |
| | **Total de recorrido** | **69,78 m** |

### 5.5 Mazos principales

| Tramo | Cables | Longitud (m) |
|---|:---:|---:|
| Bajada del switch a la pared superior | 10 | 0,22 |
| Pared superior, del switch hacia la izquierda | 5 | 1,95 |
| Pared superior, del switch hacia la derecha | 5 | 4,73 |
| Pared este de la escalera (Dirección Obras) | 5 | 3,95 |
| Pared superior sobre Cocina/Baño, hacia Ingeniero Jefe | 4 | 6,93 |
| Pared inferior de Dirección Obras | 4 | 3,02 |
| Pared oeste de la escalera, hasta la pared inferior | 3 | 6,74 |
| Pared inferior, hacia Mesa Entrada / Secretaría | 3 | 3,73 |
| Pared este, hacia Secretarios | 3 | 1,85 |
| Pared superior, hacia Presidencia / Secretaría | 2 | 8,55 |

Al switch llegan 15 cables: 10 por la pared superior y 5 por la pared este de la escalera.

### 5.6 Observaciones de 3ra Planta

- **Cable de la impresora de Secretaría de Presidencia.** Primero lo pasé por la pared inferior (19,92 m). Lo cambié a la bajada por la pared Presidencia/Secretaría desde la pared superior: **15,10 m, 4,82 m menos**.
- **Paso sobre el vacío.** La pared superior pasa sobre los vacíos/patios (los cuadros con una X al lado de la escalera). El cable va por el muro exterior. Hay que verificar en obra que ese muro permita el paso.
- **Cotas:** 28 cotas alineadas, una por tramo.
- **Textos:** 15 textos "1 UTP", uno por escritorio o equipo. Acá todos los escritorios tienen una sola computadora.
- **Cota "2,70" en Secretarios:** en pantalla se superpone con el nombre del ambiente. En el archivo ya está corrida hacia arriba; AutoCAD la muestra en el lugar correcto al regenerar el dibujo.

---

## 6. Presupuesto de cable

### 6.1 Metros en planta

| Concepto | Planta Baja | 3ra Planta | Total |
|---|---:|---:|---:|
| Cables (bocas) | 22 | 15 | **37** |
| Metros de cable UTP en planta | 280,25 | 196,99 | **477,24 m** |
| Metros de canalización (recorrido) | 72,05 | 69,78 | **141,83 m** |

### 6.2 Lo que hay que sumar (no está en el plano)

Las medidas son **horizontales, en planta**. Para el metraje final de compra hay que sumar:

1. **Bajadas y subidas por la pared:** desde la altura de la canalización hasta la boca y hasta el switch. Es por cable y depende de la altura de los techos y de las bocas.
2. **Reserva:** un sobrante en el rack (para peinar y conectar) y en cada boca.
3. **Unión entre switches** de la Planta Baja y de la 3ra Planta (troncal vertical por la escalera), si los switches se conectan entre sí.

**Fórmula para el metraje final:**

```
Metros a comprar = 477,24 m (en planta)
                 + 37 cables × (bajada + subida por cable)
                 + 37 cables × (reserva por cable)
                 + troncal entre switches
```

> Ejemplo, solo para ilustrar (ajustar con las medidas reales del edificio): con 3 m por cable entre bajadas y reserva → 477,24 + 37 × 3 = **588,24 m**, más la troncal.

### 6.3 Si alguna impresora/fotocopiadora no va a la red

| Equipo | Metros a restar |
|---|---:|
| PB – Administración | 17,76 |
| PB – Mesa Entrada | 8,72 |
| PB – Medicina Laboral | 7,87 |
| PB – Despacho | 8,56 |
| 3ra – Secretaría de Presidencia | 15,10 |
| 3ra – Dirección Obras | 8,41 |
| 3ra – Ingeniero Jefe | 15,44 |

---

## 7. Elementos agregados al plano

| Planta | Elemento | Capa | Handles | Cantidad |
|---|---|---|---|:---:|
| PB | Recorridos de cable | Cableado | 218DE – 218E8 | 11 |
| PB | Cotas | Layer1 | 218E9 – 2190D | 37 |
| PB | Textos "N UTP" | Layer1 | 2190E – 2191C | 15 |
| 3ra | Switch (rectángulo) | 0 | 2191D | 1 |
| 3ra | Recorridos de cable | Cableado | 2191E – 2192C | 15 |
| 3ra | Cotas | Layer1 | 2192D – 21948 | 28 |
| 3ra | Textos "1 UTP" | Layer1 | 21949 – 21957 | 15 |

---

## 8. Pendientes y supuestos

- [ ] Confirmar la posición del switch de la 3ra Planta (se asumió la misma que en Planta Baja).
- [ ] Confirmar qué impresoras/fotocopiadoras van conectadas a la red.
- [ ] Definir la altura de las bocas y de la canalización para calcular las bajadas.
- [ ] Definir la reserva por cable en el rack y en cada boca.
- [ ] Definir si los switches de las plantas se unen entre sí y por dónde va la troncal.
- [ ] Verificar en obra el paso por el muro exterior sobre los vacíos de la 3ra Planta.
- [ ] Opcional: rotular en el plano la cantidad de cables de cada tramo de pared (mazos).
- [ ] Opcional: renombrar la capa "Layer1" a "COTAS-CABLEADO".
- [ ] Plantas restantes: 1ra y 2da.

---

## 9. Actualización (26/10/2026): 1ra y 2da Planta

Mismo criterio que en Planta Baja y 3ra Planta. Switch en la escalera, en la misma posición que en las demás plantas. El detalle completo de las 4 plantas está en **cableado_red_edificio.xlsx**.

### 1ra Planta

Switch: x 232,10–232,68 · y 157,92–158,34.

| Boca | m por cable | Cables | Metros |
|---|---:|:---:|---:|
| Salón de Reuniones Protocolares – PC en la mesa | 11,30 | 1 | 11,30 |
| Higiene y Seguridad – escritorio izq. | 9,46 | 1 | 9,46 |
| Higiene y Seguridad – escritorio der. | 6,46 | 1 | 6,46 |
| Higiene y Seguridad – impresora/fotocopiadora | 12,56 | 1 | 12,56 |
| Planeamiento – escritorio junto a pared oeste | 19,92 | 1 | 19,92 |
| Planeamiento – impresora/fotocopiadora | 16,77 | 1 | 16,77 |
| Planeamiento – escritorios enfrentados (2 puestos) | 16,78 | 2 | 33,56 |
| Planeamiento – escritorio contra pared inferior | 13,61 | 1 | 13,61 |
| Planeamiento – escritorio junto a pared este | 13,83 | 1 | 13,83 |
| Recepción – escritorio | 6,90 | 1 | 6,90 |
| Director Comercial – escritorio junto a escalera | 4,03 | 1 | 4,03 |
| Director Comercial – escritorio der. | 11,51 | 1 | 11,51 |
| Compras y Ventas – escritorio superior | 4,83 | 1 | 4,83 |
| Compras y Ventas – escritorio medio | 7,93 | 1 | 7,93 |
| Compras y Ventas – escritorio inferior | 9,28 | 1 | 9,28 |
| Contaduría – escritorio superior izq. | 8,02 | 1 | 8,02 |
| Contaduría – escritorio superior der. | 9,33 | 1 | 9,33 |
| Contaduría – escritorio pared oeste | 8,95 | 1 | 8,95 |
| Departamento de Cargas – escritorio 1 | 11,17 | 1 | 11,17 |
| Departamento de Cargas – escritorio 2 | 12,39 | 1 | 12,39 |
| Departamento de Cargas – escritorio 3 | 13,60 | 1 | 13,60 |
| Departamento de Cargas – escritorio 4 | 14,82 | 1 | 14,82 |
| Dirección de Tesorería – escritorio superior | 11,75 | 1 | 11,75 |
| Dirección de Tesorería – escritorio pared este (sup.) | 15,43 | 1 | 15,43 |
| Dirección de Tesorería – impresora/fotocopiadora | 17,18 | 1 | 17,18 |
| Dirección de Tesorería – escritorio pared este (inf.) | 18,66 | 1 | 18,66 |
| Dirección de Tesorería – escritorio inferior | 17,51 | 1 | 17,51 |
| **Total** | | **28** | **340,76 m** |

Recorrido dibujado (canalización): 78,83 m,

### 2da Planta

Switch: x 287,10–287,68 · y 158,14–158,56.

| Boca | m por cable | Cables | Metros |
|---|---:|:---:|---:|
| Director de Informática – escritorio | 10,97 | 1 | 10,97 |
| Dirección de Informática – mesa de 4 puestos | 17,86 | 4 | 71,44 |
| Prensa y Difusión – escritorios enfrentados (2 puestos) | 16,48 | 2 | 32,96 |
| Envíos a Nación – escritorio junto a pared oeste | 14,43 | 1 | 14,43 |
| Envíos a Nación – escritorio junto a escalera | 6,77 | 1 | 6,77 |
| Envíos a Nación – impresora/fotocopiadora | 7,98 | 1 | 7,98 |
| Redeterminaciones – escritorio junto a escalera | 4,42 | 1 | 4,42 |
| Redeterminaciones – escritorio der. | 12,01 | 1 | 12,01 |
| Redeterminaciones – impresora/fotocopiadora | 6,31 | 1 | 6,31 |
| Certificaciones – escritorios enfrentados (2 puestos) | 14,14 | 2 | 28,28 |
| Director de Planificación – escritorio | 19,23 | 1 | 19,23 |
| Asuntos Legales – escritorio 1 (pared oeste) | 9,23 | 1 | 9,23 |
| Asuntos Legales – escritorio 2 | 11,97 | 1 | 11,97 |
| Asuntos Legales – escritorio 3 | 11,97 | 1 | 11,97 |
| Asuntos Legales – escritorio 4 (pared este) | 14,57 | 1 | 14,57 |
| Asuntos Legales – impresora/fotocopiadora | 14,57 | 1 | 14,57 |
| **Total** | | **21** | **277,11 m** |

Recorrido dibujado (canalización): 83,58 m,

### Total del edificio

| Planta | Cables | Metros de cable |
|---|:---:|---:|
| Planta Baja | 22 | 280,25 |
| 1ra Planta | 28 | 340,76 |
| 2da Planta | 21 | 277,11 |
| 3ra Planta | 15 | 196,99 |
| **Total** | **86** | **1.095,11 m** |

En el Excel el total da 1.095,13 m porque suma los metros por cable ya redondeados a 2 decimales.
