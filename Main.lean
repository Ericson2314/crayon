import Crayon.Fit
import Crayon.Export
import Crayon.Test
import JacksonHeights
import EmpireConnection
import PennGrandCentral
import AtlanticBergen
import HunterFlyover
import ShellFlyover
import QueensFlyover
import GctStatenIsland
import GcmHoboken
import QueensLink
import UticaAvenue
import SecondAvenuePhase2
import Crosstown125thStreet
import SecondAvenuePhase3
import SecondAvenuePhase4
import Ibx
import IbxAstoria
import LongIslandExpressway
import AstoriaLaGuardia
import FlushingExtension
import HillsideAvenue
import PelhamExtension
import CrossBronxExpress
import SoutheastQueens
/-! `crayon <name> fit|export|test`: run one step of the pipeline on one crayon, from the
repository root (the crayon's files are under its `dir`). -/

/-- every crayon, by name -/
def crayons : List (String × Crayon.Crayon) := [
  ("jackson-heights", JacksonHeights.crayon),
  ("empire-connection", EmpireConnection.crayon),
  ("penn-grand-central", PennGrandCentral.crayon),
  ("atlantic-bergen", AtlanticBergen.crayon),
  ("hunter-flyover", HunterFlyover.crayon),
  ("shell-flyover", ShellFlyover.crayon),
  ("queens-flyover", QueensFlyover.crayon),
  ("gct-staten-island", GctStatenIsland.crayon),
  ("gcm-hoboken", GcmHoboken.crayon),
  ("queenslink", QueensLink.crayon),
  ("utica-avenue", UticaAvenue.crayon),
  ("second-avenue-phase-2", SecondAvenuePhase2.crayon),
  ("crosstown-125th-street", Crosstown125thStreet.crayon),
  ("second-avenue-phase-3", SecondAvenuePhase3.crayon),
  ("second-avenue-phase-4", SecondAvenuePhase4.crayon),
  ("ibx", Ibx.crayon),
  ("ibx-astoria", IbxAstoria.crayon),
  ("long-island-expressway", LongIslandExpressway.crayon),
  ("astoria-laguardia", AstoriaLaGuardia.crayon),
  ("flushing-extension", FlushingExtension.crayon),
  ("hillside-avenue", HillsideAvenue.crayon),
  ("pelham-extension", PelhamExtension.crayon),
  ("cross-bronx-express", CrossBronxExpress.crayon),
  ("southeast-queens", SoutheastQueens.crayon)]

def usage : String :=
  s!"usage: crayon <name> fit|export|test\n  names: {", ".intercalate (crayons.map (·.1))}"

def main (args : List String) : IO UInt32 := do
  match args with
  | [name, step] =>
    match crayons.find? (·.1 == name) with
    | none => IO.eprintln s!"no crayon {name}\n{usage}"; return 2
    | some (_, c) =>
      match step with
      | "fit" => Crayon.Fit.run c; return 0
      | "export" => Crayon.Export.run c; return 0
      | "test" => Crayon.Test.run c
      | _ => IO.eprintln usage; return 2
  | _ => IO.eprintln usage; return 2
