import Crayon.Fit
import Crayon.Export
import Crayon.Test
import Crayon.Plan
import Crayon.Fetch
import JacksonHeights
import BallparkBayonne
import EmpireConnection
import PennGrandCentral
import AtlanticBergen
import HunterFlyover
import ShellFlyover
import QueensFlyover
import GctStatenIsland
import GcmHoboken
import QueensLink
import QueensLinkAlon
import UticaAvenue
import UticaThirdAvenue
import RStatenIsland
import RedHook
import NostrandSheepshead
import GatewayCenter
import CanarsiePier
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
import NewtownWestShore
import TottenvillePerthAmboy
import UniversityAvenue
import OneCityLine
import DGunHill
import SixDyre
import IbxBronx
import NorthernBoulevard50th
import SevenWhitestone
import AJamaica
import CambriaHeights
import SixPath
import StreetcarKingsbridgeRoad
import Streetcar149thStreet
import Streetcar170thStreet
import Streetcar161stStreet
import StreetcarWhitestone
import StreetcarSouthernBoulevard
import StreetcarThirdAvenueBronx
import StreetcarGrandConcourse
import StreetcarWebsterAvenue
import StreetcarGunHillRoad
import StreetcarFordhamPelham
import StreetcarTremontAvenue
import HblrStatenIsland
import HblrNewark
import OliveTrunkNj
import Bergenline
import GwbRoute4
import JerseyCitySubway
import LSecaucus
import SevenHoboken
import Streetcar86thStreet
import StreetcarQueensboroBridge
import StreetcarBrooklynBridge
import Streetcar14thStreet
import StreetcarPennsylvaniaAvenue
import StreetcarKingsHighway
import StreetcarChurchAvenue
import StreetcarFlatbushAvenue
import StreetcarFlushingAvenue
import StreetcarBayRidge86thStreet
import StreetcarRedHook
import StreetcarUnionTurnpike
import StreetcarQueensBoulevard
import StreetcarJunctionBoulevard
import StreetcarCollegePoint
import StreetcarMainStreet
import StreetcarKissenaBoulevard
import StreetcarLeffertsBoulevard
import StreetcarSutphinBoulevard
import StreetcarMerrickBoulevard
import StreetcarRosedale
import TenaflyNyack
/-! `crayon <name> fit|export|test`: run one step of the pipeline on one crayon, from the
repository root (the crayon's files are under its `dir`). And the tools for drawing a new one:
`crayon plan <spec.json>` (`Crayon.Plan`), `crayon fetch-osm ...` and `crayon abb ...`
(`Crayon.Fetch`). -/

/-- every crayon, by name -/
def crayons : List (String × Crayon.Crayon) := [
  ("jackson-heights", JacksonHeights.crayon),
  ("ballpark-bayonne", BallparkBayonne.crayon),
  ("empire-connection", EmpireConnection.crayon),
  ("penn-grand-central", PennGrandCentral.crayon),
  ("atlantic-bergen", AtlanticBergen.crayon),
  ("hunter-flyover", HunterFlyover.crayon),
  ("shell-flyover", ShellFlyover.crayon),
  ("queens-flyover", QueensFlyover.crayon),
  ("gct-staten-island", GctStatenIsland.crayon),
  ("gcm-hoboken", GcmHoboken.crayon),
  ("queenslink", QueensLink.crayon),
  ("queenslink-alon", QueensLinkAlon.crayon),
  ("utica-avenue", UticaAvenue.crayon),
  ("utica-third-avenue", UticaThirdAvenue.crayon),
  ("r-staten-island", RStatenIsland.crayon),
  ("red-hook", RedHook.crayon),
  ("nostrand-sheepshead", NostrandSheepshead.crayon),
  ("gateway-center", GatewayCenter.crayon),
  ("canarsie-pier", CanarsiePier.crayon),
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
  ("southeast-queens", SoutheastQueens.crayon),
  ("newtown-west-shore", NewtownWestShore.crayon),
  ("tottenville-perth-amboy", TottenvillePerthAmboy.crayon),
  ("university-avenue", UniversityAvenue.crayon),
  ("one-city-line", OneCityLine.crayon),
  ("d-gun-hill", DGunHill.crayon),
  ("six-dyre", SixDyre.crayon),
  ("ibx-bronx", IbxBronx.crayon),
  ("northern-boulevard-50th", NorthernBoulevard50th.crayon),
  ("seven-whitestone", SevenWhitestone.crayon),
  ("a-jamaica", AJamaica.crayon),
  ("cambria-heights", CambriaHeights.crayon),
  ("seven-hoboken", SevenHoboken.crayon),
  ("l-secaucus", LSecaucus.crayon),
  ("jersey-city-subway", JerseyCitySubway.crayon),
  ("gwb-route-4", GwbRoute4.crayon),
  ("bergenline", Bergenline.crayon),
  ("olive-trunk-nj", OliveTrunkNj.crayon),
  ("hblr-newark", HblrNewark.crayon),
  ("hblr-staten-island", HblrStatenIsland.crayon),
  ("six-path", SixPath.crayon),
  ("streetcar-86th-street", Streetcar86thStreet.crayon),
  ("streetcar-queensboro-bridge", StreetcarQueensboroBridge.crayon),
  ("streetcar-brooklyn-bridge", StreetcarBrooklynBridge.crayon),
  ("streetcar-14th-street", Streetcar14thStreet.crayon),
  ("streetcar-pennsylvania-avenue", StreetcarPennsylvaniaAvenue.crayon),
  ("streetcar-kings-highway", StreetcarKingsHighway.crayon),
  ("streetcar-church-avenue", StreetcarChurchAvenue.crayon),
  ("streetcar-flatbush-avenue", StreetcarFlatbushAvenue.crayon),
  ("streetcar-flushing-avenue", StreetcarFlushingAvenue.crayon),
  ("streetcar-bay-ridge-86th-street", StreetcarBayRidge86thStreet.crayon),
  ("streetcar-red-hook", StreetcarRedHook.crayon),
  ("streetcar-kingsbridge-road", StreetcarKingsbridgeRoad.crayon),
  ("streetcar-149th-street", Streetcar149thStreet.crayon),
  ("streetcar-170th-street", Streetcar170thStreet.crayon),
  ("streetcar-161st-street", Streetcar161stStreet.crayon),
  ("streetcar-whitestone", StreetcarWhitestone.crayon),
  ("streetcar-southern-boulevard", StreetcarSouthernBoulevard.crayon),
  ("streetcar-third-avenue-bronx", StreetcarThirdAvenueBronx.crayon),
  ("streetcar-grand-concourse", StreetcarGrandConcourse.crayon),
  ("streetcar-webster-avenue", StreetcarWebsterAvenue.crayon),
  ("streetcar-gun-hill-road", StreetcarGunHillRoad.crayon),
  ("streetcar-fordham-pelham", StreetcarFordhamPelham.crayon),
  ("streetcar-tremont-avenue", StreetcarTremontAvenue.crayon),
  ("streetcar-union-turnpike", StreetcarUnionTurnpike.crayon),
  ("streetcar-queens-boulevard", StreetcarQueensBoulevard.crayon),
  ("streetcar-junction-boulevard", StreetcarJunctionBoulevard.crayon),
  ("streetcar-college-point", StreetcarCollegePoint.crayon),
  ("streetcar-main-street", StreetcarMainStreet.crayon),
  ("streetcar-kissena-boulevard", StreetcarKissenaBoulevard.crayon),
  ("streetcar-lefferts-boulevard", StreetcarLeffertsBoulevard.crayon),
  ("streetcar-sutphin-boulevard", StreetcarSutphinBoulevard.crayon),
  ("streetcar-merrick-boulevard", StreetcarMerrickBoulevard.crayon),
  ("streetcar-rosedale", StreetcarRosedale.crayon),
  ("tenafly-nyack", TenaflyNyack.crayon)]

def usage : String :=
  s!"usage: crayon <name> fit|export|test|fetch-platforms\n       crayon plan <spec.json>\n       crayon fetch-osm <out.json> <south> <west> <north> <east> | <out.json> --around <guide.json> [metres]\n       crayon abb fetch|lines|guide|stations ...\n  names: {", ".intercalate (crayons.map (·.1))}"

def main (args : List String) : IO UInt32 := do
  match args with
  | ["plan", spec] => Crayon.Plan.run spec; return 0
  | "fetch-osm" :: rest => Crayon.Fetch.fetchOsm rest; return 0
  | "abb" :: rest => Crayon.Fetch.abb rest; return 0
  | [name, step] =>
    match crayons.find? (·.1 == name) with
    | none => IO.eprintln s!"no crayon {name}\n{usage}"; return 2
    | some (_, c) =>
      match step with
      | "fit" => Crayon.Fit.run c; return 0
      | "export" => Crayon.Export.run c; return 0
      | "test" => Crayon.Test.run c
      | "fetch-platforms" => Crayon.Fetch.fetchPlatforms c; return 0
      | _ => IO.eprintln usage; return 2
  | _ => IO.eprintln usage; return 2
