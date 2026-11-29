# Medidas de cableado – Planta Baja

Plano: `plano de redes - trabajo.dwg` · Unidad: metros (escala 1:1) · Switch: escalera junto al baño de hombres.
Medidas en planta (horizontal), sacadas del dibujo con OpenCADStudio.

## 1. Metros de cable por boca (un cable por computadora/equipo, desde el switch)

| # | Boca | Equipos | m por cable | Cables | Metros totales |
|---|------|:-------:|------------:|:------:|---------------:|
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
| | **Total** | | | **22 cables** | **280,25 m** |

## 2. Metros de recorrido dibujado (canalización, cada tramo contado una vez)

| Tramo (handle) | Recorrido | Metros |
|---|---|---:|
| 218DE | Switch → unión con la red existente | 5,39 |
| 218DF | Pared superior → mesa de 4 de Administración | 14,98 |
| 218E0 | Administración, impresora | 7,16 |
| 218E1 | Mesa Entrada, impresora | 0,12 |
| 218E2 | Mesa Entrada, escritorio izq. | 5,11 |
| 218E3 | Mesa Entrada, escritorio der. | 0,11 |
| 218E4 | Seguridad y Entrada (izq.) | 2,23 |
| 218E5 | Archivo | 2,88 |
| 218E6 | Switch → Medicina Laboral, escritorio der. | 6,95 |
| 218E7 | Medicina Laboral, escritorio izq. | 0,11 |
| 218E8 | Medicina Laboral, impresora | 3,87 |
| 201EA | Existente – Despacho / pared superior | 9,01 |
| 201ED | Existente – Despacho escritorio / mesa de 4 de Asuntos Laborales | 2,52 |
| 201F9 | Existente – mesa de 2 de Asuntos Laborales / Seguridad (der.) | 5,70 |
| 20201 | Existente – bajada a pared inferior | 5,91 |
| | **Total de recorrido** | **72,05 m** |

## Notas para el presupuesto

- **Total de cable: 280,25 m (22 cables).** De cada mesa sale un cable por computadora: 4 por cada mesa de 4 puestos y 2 por la mesa de 2 puestos.
- La tabla 2 es la longitud de canalización: varios cables comparten el mismo tramo.
- Se cuenta un cable para cada impresora/fotocopiadora (filas 2, 3, 10 y 11). Si alguna no va a la red, se resta su fila.
- Las medidas son solo en planta. No incluyen subidas y bajadas por la pared ni la reserva en el rack y en cada boca: hay que sumarlas.
