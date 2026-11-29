# Medidas de cableado – 3ra Planta

Plano: `plano de redes - trabajo.dwg` · Unidad: metros (escala 1:1) · Switch: en la escalera, en el mismo lugar que el de Planta Baja.
Medidas en planta (horizontal), sacadas del dibujo con OpenCADStudio.

## 1. Metros de cable por boca (un cable por computadora/equipo, desde el switch)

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
| | **Total** | **15 cables** | **196,99 m** |

## 2. Metros de recorrido dibujado (canalización, cada tramo contado una vez)

| Tramo (handle) | Recorrido | Metros |
|---|---|---:|
| 2191E | Switch → pared superior → Presidencia | 13,01 |
| 21922 | Pared Presidencia/Secretaría → impresora | 4,38 |
| 2191F | Pared de la escalera → pared inferior → Secretaría, escritorio izq. | 14,11 |
| 21921 | Secretaría, escritorio der. | 0,12 |
| 21920 | Mesa Entrada | 0,50 |
| 21923 | Pared superior → pared derecha → Secretarios, escritorio izq. | 19,17 |
| 21924 | Secretarios, escritorio der. | 0,15 |
| 21925 | Ingeniero Jefe, impresora | 0,16 |
| 21926 | Ingeniero Jefe, escritorio | 0,68 |
| 21927 | Pared de la cocina → Dirección Obras, impresora | 3,47 |
| 21928 | Switch → pared de la escalera → pared inferior → Dirección Obras, escritorio 4 | 13,31 |
| 21929 / 2192A / 2192B | Dirección Obras, escritorios 3, 2 y 1 | 0,36 |
| 2192C | Dirección Obras, escritorio junto a la escalera | 0,36 |
| | **Total de recorrido** | **69,78 m** |

## Total del edificio (hasta ahora)

| Planta | Cables | Metros de cable |
|---|:---:|---:|
| Planta Baja | 22 | 280,25 |
| 3ra Planta | 15 | 196,99 |
| **Total** | **37** | **477,24 m** |

## Notas para el presupuesto

- Las paredes llevan un mazo de cables: cada boca tiene su propio cable hasta el switch, y la tabla 1 ya lo cuenta así.
- Se cuenta un cable para cada impresora/fotocopiadora (filas 2, 11 y 13). Si alguna no va a la red, se resta su fila.
- El switch de la 3ra Planta lo dibujé yo, en la misma posición que el de Planta Baja.
- Las medidas son solo en planta. No incluyen subidas y bajadas por la pared, la reserva en el rack y en cada boca, ni la unión entre los switches de las distintas plantas: hay que sumarlas.
