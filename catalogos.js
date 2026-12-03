// =====================================================================
//  catalogos.js — Catálogos compartidos del sistema
//  Jurisdicción Sanitaria No. 2 · Control de Equipos
//
//  · Fallas posibles y su prioridad (documento "Sistema de reporte de
//    fallas de equipos de cómputo")
//  · Colores de prioridad: Alta = rojo, Media = amarillo, Baja = verde
//  · Ubicación de un equipo: Clave CLUES, Centro de Salud (C.S.) y
//    Área / Departamento (opcional)
//
//  Para agregar una falla nueva basta con añadir una línea a FALLAS.
// =====================================================================

export const PRIORIDADES = {
  ALTA:  { clave: "ALTA",  corta: "P.A.", nombre: "Prioridad alta",  color: "Rojo",     orden: 0 },
  MEDIA: { clave: "MEDIA", corta: "P.M.", nombre: "Prioridad media", color: "Amarillo", orden: 1 },
  BAJA:  { clave: "BAJA",  corta: "P.B.", nombre: "Prioridad baja",  color: "Verde",    orden: 2 }
};

export const FALLAS = [
  { id: "NO_ENCIENDE",      nombre: "No enciende",                    corta: "No enciende",      prioridad: "ALTA",  icono: "fa-power-off" },
  { id: "PANTALLA_AZUL",    nombre: "Pantalla azul",                  corta: "Pantalla azul",    prioridad: "ALTA",  icono: "fa-display" },
  { id: "SO_DANADO",        nombre: "Sistema operativo dañado",       corta: "S.O. dañado",      prioridad: "ALTA",  icono: "fa-bug" },
  { id: "SUISSY",           nombre: "SUISSY no entra",                corta: "SUISSY no entra",  prioridad: "ALTA",  icono: "fa-hospital-user" },
  { id: "CONTRASENA",       nombre: "Contraseña incorrecta",          corta: "Contraseña",       prioridad: "MEDIA", icono: "fa-key" },
  { id: "OFFICE",           nombre: "Paquetería Office desactivada",  corta: "Office desactivado", prioridad: "MEDIA", icono: "fa-file-word" },
  { id: "LENTO",            nombre: "Lento el equipo de cómputo",     corta: "Equipo lento",     prioridad: "BAJA",  icono: "fa-hourglass-half" },
  { id: "SONIDO",           nombre: "No funciona el sonido",          corta: "Sin sonido",       prioridad: "BAJA",  icono: "fa-volume-xmark" },
  { id: "CAMARA",           nombre: "No funciona la cámara",          corta: "Sin cámara",       prioridad: "BAJA",  icono: "fa-video-slash" }
];

export const falla = (id) => FALLAS.find((f) => f.id === id) || null;

/** Ordena reportes: pendientes primero, luego por prioridad (alta→baja) y del más nuevo al más viejo */
export function ordenarReportes(a, b) {
  const pa = a.estado === "PENDIENTE" ? 0 : 1, pb = b.estado === "PENDIENTE" ? 0 : 1;
  if (pa !== pb) return pa - pb;
  const oa = PRIORIDADES[a.prioridad]?.orden ?? 9, ob = PRIORIDADES[b.prioridad]?.orden ?? 9;
  if (oa !== ob) return oa - ob;
  return (fechaDe(b.fecha) || 0) - (fechaDe(a.fecha) || 0);
}

export const fechaDe = (f) => (f?.toDate ? f.toDate() : f instanceof Date ? f : null);

/** Círculo de color de la prioridad (HTML) */
export function circuloPrioridad(prioridad, conTexto = true) {
  const p = PRIORIDADES[prioridad] || PRIORIDADES.BAJA;
  return `<span class="prioridad prioridad--${p.clave.toLowerCase()}" title="${p.corta} – ${p.nombre}">` +
         `<span class="prioridad__circulo" aria-hidden="true"></span>${conTexto ? `<span>${p.corta}</span>` : ""}</span>`;
}

/**
 * Ubicación de un equipo, compatible con los registros anteriores
 * (antes se guardaba solo ubicacionRef.area, idSede e idUbicacion).
 */
export function ubicacionDe(eq) {
  const u = eq?.ubicacionRef || {};
  return {
    clues: (u.clues || "").toUpperCase(),
    centroSalud: u.centroSalud || "",
    area: u.area || eq?.area || ""
  };
}

/** Formato de Clave CLUES: 2 letras del estado + 3 letras + 6 números (ej. YNSSA000054) */
export const PATRON_CLUES = /^[A-Z]{5}\d{6}$/;

/** Catálogo de centros de salud ya usados en el inventario: { "Buctzotz": "YNSSA000054", ... } */
export function catalogoCentros(equipos) {
  const mapa = {};
  equipos.forEach((eq) => {
    const u = ubicacionDe(eq);
    if (u.centroSalud && !mapa[u.centroSalud]) mapa[u.centroSalud] = u.clues;
  });
  return mapa;
}

export const escaparHtml = (t) =>
  String(t ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
