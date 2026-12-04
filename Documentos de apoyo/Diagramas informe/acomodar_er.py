# Acomoda el diagrama EER del modelo de la Plataforma JS2 (ejecutar en Workbench: Scripting > Run Workbench Script File)
import grt
d = grt.root.wb.doc.physicalModels[0].diagrams[0]
P = {
 'usuarios':             (20, 20, 190, '#98BFDA'),
 'preferencias':         (20, 175, 190, '#98BFDA'),
 'historial_accesos':    (20, 350, 190, '#98BFDA'),
 'actividad_usuarios':   (20, 580, 190, '#98BFDA'),
 'fallas':               (290, 20, 215, '#E8D3A0'),
 'reportes_fallas':      (290, 210, 215, '#E3A3B0'),
 'equipos':              (585, 20, 240, '#E3A3B0'),
 'historial_movimientos':(905, 20, 220, '#98BFDA'),
 'mantenimientos':       (905, 250, 220, '#E3A3B0'),
 'centros_salud':        (905, 500, 220, '#E8D3A0'),
}
for f in d.figures:
    if f.name in P:
        x, y, w, c = P[f.name]
        f.indicesExpanded = 0
        h = f.height
        f.manualSizing = 1
        f.left = x; f.top = y; f.width = w; f.height = h; f.color = c
print('Diagrama acomodado')
