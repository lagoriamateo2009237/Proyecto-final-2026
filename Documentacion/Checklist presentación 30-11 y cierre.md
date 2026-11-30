---
tipo: proyecto
tags: [redes/trabajo-final]
creado: 2026-11-29
actualizado: 2026-11-29 (noche)
relacionado: ["Trabajo Final FIRULAIS — Checklist", "Trabajo Final FIRULAIS — MOC", "Trabajo Final FIRULAIS — Bitácora"]
---

# 🎤 Checklist — Presentación lunes 30/11 18hs y cierre del TP

CTM IT Service · Integrantes: Calbucura Camila, Lagoria Mateo, Nieves Thiago · Docente: Lic. Hugo Omar Arias

## 🔴 Hoy domingo (antes de las 22:00) — reunir todo

### Thiago
- [x] Mandar por Discord los `informe_*.md` que falten → están en la carpeta `Thiago-20261129…` y todo ya está integrado al LaTeX (29/11)
- [x] Mandar sus capturas pendientes → **subidas al LaTeX en la rama `thiago/cierre`**: root de SRV-WEB, panel de pfSense y troncal VoIP. Root de FTP ya estaba. Packet Tracer: AP + 8 capturas hechas (30/11). FileZilla, Linphone, XAMPP y PuTTY: hechas el 30/11 desde una PC con Windows
- [x] Confirmar el clúster BD → **lo arma Mateo**; Thiago conecta la app (SRV-WEB → VIP) cuando esté

### Camila
- [ ] Mandar los manuales e inventarios que falten (los .docx/.xlsx ya llegaron y están formateados en `Manuales/` ✅)
- [ ] Redactar contrato entre integrantes, 1 acta de constitución y los objetivos SMART (media carilla cada uno — ver checklist fase 0)

### Mateo
- [x] Capítulos del informe de los puntos 2, 8, 9 y 14 ✅ (integrados 29/11)
- [x] Anexo A + planos reales + manuales integrados al LaTeX ✅
- [ ] Preparar la estructura del Overleaf para pegar lo de Thiago y Camila
- [ ] Revisar el `Resumen para exponer` de Thiago contra el estado real del proyecto

## ☀️ Lunes 30/11

### Mañana (10:00 - 14:00) — Mateo
- [ ] Integrar al LaTeX lo último de Thiago y Camila y **compilar en Overleaf** (pdfLaTeX + Biber)
- [ ] Revisar el PDF: paginación del índice, imágenes legibles, que cada punto tenga sus ítems
- [x] Reemplazar si quedó algún recuadro naranja con las capturas que manden → no queda ninguno (30/11)

### Temprano (lo antes posible) — Thiago
- [x] Ejecutar el clúster de BD + balanceador (guía lista, §2 a §8) → armado y probado el 30/11; la app usa la VIP `.25`
- [ ] Captura de `smbstatus` si faltara algo del punto 14

### Media tarde (14:00 - 16:00) — Todos
- [ ] Ensayo de la exposición con el .pptx/Resumen de Thiago: quién expone qué (sugerencia: Mateo = red/presupuesto/planificación, Thiago = servidores y simulación, Camila = manuales/mantenimiento y sistema)
- [ ] Preparar demo si el aula lo permite: dominio + clúster Windows + Samba + web (olas de arranque A y C)

### 16:00 - 17:30 — Todos
- [ ] Revisión final de los 3: ortografía, formato uniforme, PDF compilado sin errores
- [ ] Guardar el PDF final compilado en el directorio (`Informe/` y Drive)

### Kit para el colegio (en el pendrive `TP FIRULAIS - presentacion 30-11`)

- [x] Informe compilado (193 págs.) · Anexo A · Plan Actividades · 3 presupuestos firmados · cotizaciones (4) · 4 manuales CTM · ZIP Overleaf v3
- [ ] Verificar en la PC del aula: que el PDF abre bien, proyector, y mostrar el repo de GitHub (`Proyecto-final-2026` + app de Thiago)
- [ ] Demo si hay tiempo: Packet Tracer (el .pkt está en `PacketTracer/` del proyecto)

### 🎤 18:00 — PRESENTACIÓN

## 📦 Para la entrega formal (13/12 - 20/12) — lo que queda para después

- [x] Firmar los PDF de presupuesto → ✅ 29/11: firmados digitalmente (garabato) y con los datos completos; las cotizaciones ya estaban. En `Presupuestos/` con los nombres originales
- [x] Correo (punto 13) → implementado (SRV-MAIL, CentOS Stream 10, Postfix + Dovecot, cap. 08b); tildado en el checklist general
- [x] Troncal VoIP → hecha el 29/11 (proveedor simulado, salida 0 + número y entrada por DID, 3 capturas). Capturas de Linphone: hechas (30/11)
- [ ] Captura `02-traceroute` de SRV-SMB con `traceroute -I 192.168.10.10`
- [x] Contraseña del admin de pfSense → cambiada (29/11, en KeePassXC)
- [x] Root por consola de SRV-WEB y SRV-FTP (con captura)
- [x] Cliente FileZilla en Windows (con captura) → hecho el 30/11 en una PC con Windows
- [ ] Diagrama de arquitectura del clúster Windows (Draw.io)
- [ ] Importar el CSV a OpenProject si se quiere mostrar la herramienta real
- [x] Repositorio central creado (GitHub: `nievesthiago24108/firulais-gestion-it`) — queda subir ahí el resto de los archivos finales (PDF del informe, presupuestos, manuales)
- [ ] Entregar PDF + anexos (.xlsx, .pkt, manuales, presupuestos) al docente
