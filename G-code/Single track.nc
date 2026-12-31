(Set tool origin to surface of starting point using surface contact tool)

G21 (units in mm)
G90 (use absolute coordinates)

G01 z0.5 f100 (move down to target working gap at f in mm/min)

M03 (power on)

f1000 (set feedrate for tracks)
M98 P1 L5 (call subprogram 1, L times)

M05 (power off)

M02 (end program)


O1 (define subprogram 1)
G01 y-10
G01 y0
M99 (end subprogram)

