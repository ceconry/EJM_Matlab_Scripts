(Set tool origin to surface of starting point using surface contact tool)

G21 (units in mm)
G90 (use absolute coordinates)

G01 z2 f600
G01 x0 y0 f300
G01 z0.5 f100 (move down to target working gap at f in mm/min)

M03 (power on)
f1000 (set feedrate for tracks)

G02 X1 R0.5
G02 X-1 R1
G02 X2 R1.5
G02 X-2 R2
G02 X3 R2.5
G02 X-3 R3
G02 X4 R3.5
G02 X-4 R4

M05 (power off)

M02 (end program)