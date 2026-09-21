import Crayon.Test
/-! `test`: the tie smoke test on lirr_reroute.geojson; exits 1 on any failure -/
def main : IO UInt32 := Crayon.Test.run
