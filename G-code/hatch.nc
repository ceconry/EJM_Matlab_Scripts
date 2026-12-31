(Set tool origin to surface of starting point using surface contact tool)

G21 (units in mm)
G90 (use absolute coordinates)

G01 z2 f600 (move to safe standby working gap at f in mm/min)
G01 x0 y0 f300 (move to origin)
G01 z0.5 f100 (move down to target working gap)

M03 (power on)

f1000 (set feedrate for tracks)
G91
M98 P11 L5 (call subprogram 10, L times)
G01 y0.25 (move up by half diameter to stagger hatch)
M98 P12 L5 (call subprogram 10, L times)

M05 (power off)

M02 (end program)


O11 (hatch pattern down)
G01 x10
G01 x-10
G01 y-0.5 (move down by one nozzle diameter)
M99 (end subprogram)

O12 (hatch pattern up)
G01 x10
G01 x-10
G01 y0.5 (move up by one nozzle diameter)
M99 (end subprogram)