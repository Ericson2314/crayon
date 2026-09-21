import Crayon.Basic
/-! A small JSON writer: numbers are given as already formatted strings, so coordinates keep
their 8 decimals (Lean's own Float printing has 6). -/
namespace Crayon

inductive J
  | num (formatted : String)
  | str (s : String)
  | bool (b : Bool)
  | null
  | arr (xs : List J)
  | obj (fields : List (String × J))
deriving Inhabited

def J.float (x : Float) (decimals : Nat) : J := .num (shortest x decimals)
def J.nat (n : Nat) : J := .num (toString n)

def escapeJson (s : String) : String :=
  s.foldl (fun acc c =>
    acc ++ match c with
      | '"' => "\\\""
      | '\\' => "\\\\"
      | '\n' => "\\n"
      | c => String.singleton c) ""

partial def J.render : J → String
  | .num s => s
  | .str s => "\"" ++ escapeJson s ++ "\""
  | .bool b => if b then "true" else "false"
  | .null => "null"
  | .arr xs => "[" ++ ", ".intercalate (xs.map render) ++ "]"
  | .obj fs => "{" ++ ", ".intercalate (fs.map fun (k, v) => "\"" ++ escapeJson k ++ "\": " ++ render v) ++ "}"

/-- like `render`, but one line per element of the top-level arrays and objects -/
partial def J.renderPretty (j : J) (indent : String := "") : String :=
  match j with
  | .arr xs => "[\n" ++ ",\n".intercalate (xs.map fun x => indent ++ " " ++ x.renderPretty (indent ++ " ")) ++ "\n" ++ indent ++ "]"
  | .obj fs => "{\n" ++ ",\n".intercalate (fs.map fun (k, v) => indent ++ " \"" ++ escapeJson k ++ "\": " ++ v.renderPretty (indent ++ " ")) ++ "\n" ++ indent ++ "}"
  | j => j.render

end Crayon
