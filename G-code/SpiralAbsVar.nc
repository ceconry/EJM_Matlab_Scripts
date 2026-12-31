(Set tool origin to surface of starting point using surface contact tool)

G21 (units in mm)
G90 (use absolute coordinates)

G01 z2 f600
G01 x0 y0 f300
G01 z0.5 f100 (move down to target working gap at f in mm/min)

#100 = 0.4 (nozzle diameter)
#101 = 0.2 (nozzle radius)

M03 (power on)
f1000 (set feedrate for tracks)

#102 = #100 (nozzle diameter temp)
#103 = #101 (nozzle radius temp)

M98 P1 L10 (call subprogram 1, L times)

M05 (power off)

M02 (end program)

o1 (spiral clockwise out)
G02 X#102 R#103
#103 = #103 + #101 (increment to get new radius)
G02 X[-#102] R#103
#103 = #103 + #101 (increment to get new radius)
#102 = #102 + #100 (increment to get new diameter)
M99