# Cableado estructurado y presupuesto — FIRULAIS SRL (punto 1, Fase 2)

**Fecha:** 26/11/2026 · **Fuente:** `plano de redes - trabajo.dwg` (dibujado en OpenCAD Studio) + `presupuesto_firulais.xlsx` (PCs por sector)
**Entregable:** `presupuesto_cableado_firulais.xlsx` (7 hojas con formato y fórmulas editables)

## 1. Cómo se calculó (metodología)

1. Se leyó el DWG desde OpenCAD Studio (MCP): se extrajeron las **69 polilíneas de la capa `Cableado`** con sus coordenadas reales.
2. Se clasificaron por planta según su posición respecto de los rótulos (PLANTA BAJA / 1ra / 2da / 3ra) y se midió cada tramo con hipotenusa entre vértices.
3. Se contaron los **puntos de red** como los extremos de tendido que caen a los puestos (sin contar las uniones del pasillo).
4. Se cruzó con la hoja **"PCs por sector"** del presupuesto de equipos (73 PCs en 32 sectores) y se agregaron periféricos en red.
5. Se aplicaron los criterios de canalización de TIA-568-B con reserva del 10%.

## 2. Lo que hay dibujado en el CAD

| Planta | Polilíneas de cableado | Canalización medida (m) |
|---|---|---|
| Planta baja | 11 | 48,9 |
| 1ra planta | 27 | 78,8 |
| 2da planta | 16 | 83,6 |
| 3ra planta | 15 | 69,8 |
| **Total** | **69** | **281,1** |

Los recorridos son los pasillos centrales de cada planta con "bajadas" a cada oficina — **la canalización ya está bien pensada en el plano**: pasa por el cielorraso del pasillo y de ahí baja a los puestos. El diseño de instalación respeta exactamente eso.

## 3. Supuestos (inventados con criterio)

| Dato | Valor | Justificación |
|---|---|---|
| **Altura de entrepiso** | **3,20 m** | Edificio de oficinas estándar (3,0–3,5 m). PB podría ser mayor, se iguala por simplicidad. |
| Cielorraso | 2,70 m | Altura típica de oficina |
| Salida de red | 0,30 m del piso | Altura de mesada |
| Bajada por punto | 2,40 m | De bandeja (2,70) a salida (0,30) |
| Subida rack → bandeja | 0,70 m | Patch panel a 2,00 m de altura en el rack |
| Vertical total por punto | 3,10 m | 2,40 + 0,70 |

## 4. Puntos de red (base 73 PCs del presupuesto + periféricos)

| Planta | PCs | Impresoras | Fotocopiadora | Plotter | AP WiFi | Puntos | +10% reserva |
|---|---|---|---|---|---|---|---|
| Planta baja | 18 | 5 | 1 | – | 2 | 26 | **29** |
| Piso 1 | 25 | 7 | 1 | – | 2 | 35 | **39** |
| Piso 2 | 18 | 6 | 1 | 1 | 2 | 28 | **31** |
| Piso 3 | 12 | 7 | 1 | 1 | 2 | 23 | **26** |
| **Total** | **73** | **25** | **4** | **2** | **8** | **112** | **125** |

## 5. Cálculo de cable (método técnico)

**Diseño:** 1 rack por planta junto al núcleo de escalera (punto equidistante de todos los puntos = recorrido promedio mínimo). El MDF es la Sala de Servidores en 2da planta; los IDFs enlazan por el riser del núcleo vertical.

Metros/punto = (canalización ÷ 4 — rack central) + 3,10 m vertical, con +10% de curvas y reserva:

| Planta | Canalización (m) | m/punto final | Puntos c/reserva | Metros de cable | Cajas 305 m |
|---|---|---|---|---|---|
| Planta baja | 48,9 | 16,9 | 29 | 490 | 2 |
| Piso 1 | 78,8 | 25,1 | 39 | 979 | 4 |
| Piso 2 | 83,6 | 26,4 | 31 | 818 | 3 |
| Piso 3 | 69,8 | 22,7 | 26 | 590 | 2 |
| **Total** | **281,1** | — | **125** | **≈ 2.878** | **10** (3.050 m) |

**Comparación con la fórmula del enunciado** (`puntos × 15 m × 1,2`): 125 × 15 × 1,2 = **2.250 m (8 cajas)**. El cálculo técnico da un 28% más porque los pasillos miden ~80 m y se presupuesta el recorrido real. **Se presupuesta el cálculo técnico.**

## 6. Por dónde pasar los cables (decisión de instalación)

1. **Cielorraso del pasillo central**: bandeja portacables galvanizada de 100 mm siguiendo exactamente los recorridos del CAD (281 m + 10%).
2. **Bajadas**: canaleta PVC 50×50 desde el cielorraso hasta la roseta de cada puesto (~1,5 m promedio por punto); en PB las bajadas van por canaleta de superficie pintada.
3. **Riser vertical**: por el núcleo de escalera (misma posizione en todas las plantas según el plano), cableado UTP Cat6 de interconexión MDF↔IDF + fibra opcional.
4. **Racks**: mural 12U en PB, 1ra y 3ra; rack de piso 42U en la Sala de Servidores (2da planta = MDF).
5. Todo rotulado TIA-606-B en ambos extremos, certificado 100% con Fluke.

## 7. Resultado del presupuesto

| Rubro | AR$ |
|---|---|
| Materiales de cableado (pasivos) | $12.792.000 |
| Red activa (switches, APs, router, UPS) | ≈ 7.220.000 |
| Mano de obra y certificación | ≈ 7.320.000 |
| **TOTAL INSTALACIÓN DE RED** | **$27.332.000** |

*(los valores exactos se calculan con las fórmulas de la hoja "Resumen" del xlsx — editar precios actualiza todo)*

## 8. Pendientes de esta fase

- [ ] Cotización formal con 3 proveedores homologados (requisito del enunciado)
- [ ] Presupuesto en PDF firmado (además del Excel)
- [ ] Fase física: montaje de canaletas/racks y certificación Fluke (cuando se ejecute)
- [ ] Fase lógica: VLANs por departamento ( Packet Tracer / servidor)
