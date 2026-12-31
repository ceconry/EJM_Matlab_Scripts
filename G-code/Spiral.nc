(Set tool origin to surface of starting point using surface contact tool)

G21 (units in mm)
G90 (use absolute coordinates)

G01 z0.5 f100 (move down to target working gap at f in mm/min)

M03 (power on)

f1000 (set feedrate for tracks)
G02.1 X0.0 Y-15.0 I0. J45.0 F300 P2.    ( Spiral interpolation )
(should spiral out from origin to XY)
G03.1 X0.0 Y0 I0. J45.0 F300 P2.    ( Spiral interpolation )

M05 (power off)

M02 (end program)