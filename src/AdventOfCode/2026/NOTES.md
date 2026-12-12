# OCaml cheat sheet

`./aoc new 3` · `./aoc run 3` (both parts, example + input) · `./aoc run 3 1 [example.txt]` · `Ctrl+S` formats · test every example first

```ocaml
open Base
open Stdio

let parse lines = ...                 (* string list -> data *)

let solve data =
  let a = ... in                      (* inner let always ends with in *)
  a + 1                               (* last line = return, no let/in *)
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
```

## Syntax

| OCaml | C++ |
|---|---|
| `f x y` | `f(x, y)` |
| `fun x -> x * 2` | `[](int x) { return x * 2; }` |
| `x \|> f` | `f(x)` |
| `let on_digits v ~f = .. \|> f \|> ..` | your own function taking a function |
| `10_000` | `10000` |
| `match s, d with \| '\|', (Up \| Down) \| ... -> true` | match on a pair + or-patterns |
| `[ s ] -> ..` | list with exactly one element |
| `Poly.equal a b` | compare variants (Base `=` is ints only) |
| `Array.foldi` · `Array.existsi` · `Array.count` · `Array.sum (module Int)` | arrays have the list tools too |
| `~len` alone | punning for `~len:len` |
| `String.init n ~f:(fun i -> ..)` · `snd pair` · `String.strip` | build string · 2nd of pair · trim |
| `int` is 63-bit (~4.6e18) | no int64 needed, but `x * x` near 1e14 overflows |
| `1. +. 2.` · `Float.(a > b)` · `Float.iround_nearest_exn` | float ops have a dot; `Float.( )` for comparisons |
| `[ (fun (r, c) -> c, -r); ... ]` | functions are values: put them in a list, `find_exn` the one that works |
| `let pos = position d1 d2 n in` / local `let f x = .. in` | capture values instead of passing them every time |
| `Float.sqrt (Float.of_int n) \|> Int.of_float` | int and float never mix: convert explicitly |
| `~f:g` | named argument `f = g` |
| `List.map l ~f:(String.index_exn "abc")` | partial application: missing arg = new function |
| `( + )`, `( * )` | operator as a function (`( * )` needs spaces) |
| `if a > b then a else b` | `a > b ? a : b` |
| `if .. then .. else if .. then .. else ..` | same chain as C++ |
| `(a.(k) <- x; true)` | do something, then return a value |
| `let solve = min_period` | a function is a value: just rename it |
| `=` `<>` `not` `&&` `\|\|` | `==` `!=` `!` `&&` `\|\|` (never use OCaml `==`/`!=`: pointer compare) |
| `Char.equal a b` · `String.equal` | Base `=` is **ints only** |
| `(a, b)` / `let a, b = pair in` | pair / unpack it |
| `let f (grid, pts) = ...` · `fun ((r, c1), (_, c2)) -> ...` | unpack right in the parameters |
| `... \|> fun n -> n / 4` | one last step at the end of a pipeline |
| `_x` | unused variable |
| `'c'` / `"str"` | char / string |
| `failwith "msg"` | `throw` |
| `Printf.failwithf "bad %c" c ()` | `throw` with formatting |
| `-1 % 6 = 5` | Base `%` is never negative |
| `=` compare · `a.(i) <- x` · `r := x` | `==` · `a[i] = x` · `r = x` (`=` is **never** assignment) |
| `not (f x)` · `f (-1)` | `not`/`-` grab only the next token: parenthesize |
| `let ((_, g, s) as top) = ..` | unpack AND name the whole thing |
| `List.group l ~break:(fun a b -> ..)` | split into groups; `true` = start new group (blank-line blocks) |
| `List.dedup_and_sort ~compare:Poly.compare` | sort + unique (no plain dedup); `Poly.compare` for tuples |
| `min a c` · `[ a; b ]` | **not** `min (a, c)` / `[ a, b ]`: those are ONE tuple argument / element |
| `let parse_cond = function \| [] -> .. \| ..` | `fun x -> match x with`; matches the **last** arg |
| `failwith ("bad: " ^ line)` | `^` joins strings; parens because application binds tighter |
| `(* comment *)` · `open_` / `floor` | `//` is **not** a comment · `open` is a keyword: pick another name |

## Variant types

```ocaml
type button =                   let press value button =
  | Mul of int                      match button with
  | Replace of char * char          | Mul a -> value * a
  | Bksp                            | Replace (a, b) -> ...      (* Replace (x, y): pair needs , *)
                                    | Bksp -> value / 10         (* no `| _ ->`: compiler checks all cases *)
```

## match / Some / None

```ocaml
match c with                      match List.find l ~f:(fun x -> x > 3) with
| 'r' -> 0                        | Some x -> x
| _ -> failwith "?"               | None -> 0
```

`match String.split line ~on:' ' with [ name; "is"; "at"; xy ] -> .. | [ name; "is"; d; "from"; o ] -> ..` · match on a list of words: shape + pieces in one go.

`C of int * int` = 2 args, write `C (x, y)` · `C of (int * int)` = 1 pair arg, `C (f s)` works.

`match s with "oct" -> .. | _ when Char.equal s.[0] '*' -> ..` · match strings directly, `when` = extra condition, top to bottom.

## Lists `[1; 2; 3]`

| Code | Result |
|---|---|
| `List.map l ~f` / `List.iter l ~f` | transform each / do something with each |
| `List.fold l ~init:0 ~f:( + )` | combine into one value |
| `List.reduce_exn l ~f:( + )` | fold starting from first element |
| `List.length` · `List.hd_exn` · `List.tl_exn` | size · first · all but first |
| `List.take l 2` | first 2, as a list |
| `List.sort l ~compare:Int.compare` | ascending (`Int.compare b a` = descending) |
| `List.sort_and_group [5; 7; 5] ~compare:Int.compare` | `[[5; 5]; [7]]` |
| `List.count l ~f` · `List.find l ~f` | count_if · `Some x` / `None` |
| `List.filter_mapi l ~f:(fun i x -> if .. then Some .. else None)` | filter + map with index |
| `List.concat_mapi l ~f:(fun i x -> list)` | nested `for` + `push_back` into one list |
| `List.cartesian_product a b` · `a @ b` | all (x, y) pairs · concatenate |
| `List.chunks_of l ~length:3` · `List.split_n l 2` | fixed-size groups · `(first 2, rest)` |
| `List.concat_map l ~f` · `List.filter_opt` | map + flatten · drop `None`s, unwrap `Some`s |
| `List.rev l \|> List.fold ~init ~f:step` | fold from the back (`fold_right`'s `~f` takes elem first) |
| `List.range 1 4` · `List.range ~stride:(-1) 6 0` | `[1; 2; 3]` · `[6; ...; 1]` |
| ``List.range 1 n ~stop:`inclusive`` | `[1; ...; n]` |
| `List.find_exn l ~f` · `List.for_all l ~f` | first that matches · `all_of` |
| `List.dedup_and_sort l ~compare:Int.compare` | remove duplicates |
| `String.lsplit2_exn "a-b,c" ~on:'-'` | `("a", "b,c")` split at first |
| `List.sum (module Int) l ~f` | sum of `f x` (`(module Int)` says how to add) |
| `String.for_alli s ~f:(fun i ch -> ..)` | loop that stops at the first `false` |
| `String.concat ["ab"; "cd"]` · `"ab" ^ Int.to_string 3` | `"abcd"` · `"ab3"` (no auto conversion) |
| `String.split s ~on:' '` · `String.sub s ~pos ~len` · `String.drop_prefix s 1` | split · substr · drop first n |
| `String.tr ~target:'a' ~replacement:'x' s` · `Printf.sprintf "%o" n` | replace chars · format to string |
| `String.to_list "ab"` · `String.index_exn "abc" 'b'` | `['a'; 'b']` · `1` |
| `Int.of_string "5"` · `Int.max a b` | stoi · max |

`_exn` = can throw.

## Fold with two values

```ocaml
let total, _last =
  List.fold l ~init:(0, 0) ~f:(fun (total, prev) x -> total + (x - prev), x)
in
total
```

## Recursion

```ocaml
let rec explore (reached, frontier) =       (* loop until done, carrying state *)
  if Set.is_empty frontier then reached else (let ... in explore (..., ...))


let rec pairs l =                          (* [a; b; c] -> [(a,b); (a,c); (b,c)] *)
  match l with
  | [] -> []
  | x :: rest -> List.map rest ~f:(fun y -> x, y) @ pairs rest
;;
```

## Option

```ocaml
Option.map (Some 3) ~f:(fun x -> x + 1)   (* Some 4; None stays None *)
Option.both a b                            (* Some (x, y) only if both are Some *)
Option.value o ~default:[]   Option.value_exn o   List.find_map l ~f   (* first Some *)
```

Memo: `Hashtbl.find_or_add memo key ~default:(fun () -> ...)` inside a local `let rec`.

## Buffer / binary search

```ocaml
let buf = Buffer.create 16 in  Buffer.add_string buf "ab";  Buffer.length buf
Buffer.To_string.sub buf ~pos ~len      (* string; plain Buffer.sub gives bytes *)
let rec search lo hi = if lo = hi then lo else (let mid = (lo + hi) / 2 in
  if ok mid then search lo mid else search (mid + 1) hi)   (* smallest ok; watch overflow in ok *)
```

## Backtracking

```ocaml
exception Contradiction                                   (* declare once, top level *)
raise Contradiction                                       (* anywhere, however deep *)
match attempt s with                                      (* try / catch *)
| solved -> solved
| exception Contradiction -> try_each rest
let copy = Array.map grid ~f:Array.copy                   (* cheap: immutable lists are shared *)
```

## Set

```ocaml
Set.singleton (module Int) 0    Set.of_list (module Int) l    (* (module Int) only when creating *)
Set.union a b   Set.diff a b   Set.filter s ~f   Set.is_empty s   Set.to_list s
Set.sum (module Int) s ~f:Fn.id                   Fn.apply_n_times ~n:3 f x
Set.Poly.singleton (f, g, state)   Set.min_elt_exn q   Set.remove q x   Set.add q x
```

Persistent: `add`/`remove` copy only the O(log n) path, rest shared (like persistent segtree).
**Priority queue** = `Set.Poly` of `(priority, .., state)`: tuples compare left to right, `min_elt_exn` pops.

A* (unit costs, BFS too big): sort by `f = g + h`, `h` = lower bound (max robot distance).
`best` = `Hashtbl.Poly.create ()` state -> g; `Hashtbl.find` (option) · `Hashtbl.set best ~key ~data`.
Multi-source BFS: start with all targets in the frontier -> distance grid (`-1` = unvisited).

**Dijkstra** (weights ≥ 0): `Set.Poly` of `(dist, node)` + `Map.Poly` node -> dist, lazy deletion:
pop `Set.min_elt`, `Set.remove`, fold over `(v, dv)` edges: `if dv < Option.value (Map.find dist v) ~default:inf`
then `Map.set` + `Set.add` else unchanged. O(E log V).
BFS = unit weights · Dijkstra = weights ≥ 0 · Bellman–Ford = negative weights · Floyd–Warshall = all pairs, tiny graph.
One Dijkstra per source you care about (4 doors) beats all-pairs on 1444 nodes.

**Self-similar / recursive maps**: summarize a block by a small table (door x door -> dist, `inf` = no path).
Same `combine` for cells (floor = all 0, wall = all `inf`, step = 1) and for sub-blocks; `Fn.apply_n_times ~n step level0`.
Check the trick holds (only middle doors live) with brute-force BFS on small levels.

## Map

```ocaml
Map.of_alist_multi (module Int) [ 1, "a"; 1, "c" ]   (* {1 -> ["a"; "c"]}: build from a list of pairs *)
Map.singleton (module Int) k v   Map.set m ~key ~data   Map.mem m k   Map.length m
Map.find_exn m k   Map.find m k (Some/None)   Map.keys m   Map.filter m ~f:(fun value -> ..)
Map.of_alist_exn (module Char) [ 'a', 1 ]   Map.map m ~f (same keys, new values)   Map.Poly.singleton k v
```

Interval sets (inclusive `(lo, hi)`): sort, then fold keeping the result **reversed** so the head is `out.back()`:
`| (cl, ch) :: rest when lo <= ch + 1 -> (cl, max ch hi) :: rest | _ -> (lo, hi) :: acc` then `List.rev`.
Work **backwards** through a program: preimage = (invert(S) ∩ cond holds) ∪ (S ∩ cond fails). `±10^15` as infinity.

BFS: `let rec bfs dist frontier d = match frontier with [] -> dist | _ -> ... bfs dist next (d + 1)`

## Grid

```ocaml
let grid = Array.of_list lines in      (* string array *)
grid.(r).[c]                           (* .( ) array, .[ ] string; check bounds first with && *)
Array.length grid   String.length grid.(r)
```

## Arrays `[| 1; 2 |]` and mutation

```ocaml
Array.init 6 ~f:(fun i -> List.count l ~f:(fun x -> x = i))   (* count into array *)
Array.make_matrix ~dimx:4 ~dimy:4 0   [| 0, m; m, n - 1 |].(d)   (* 2D array · index a literal *)
Array.create ~len:6 0      a.(2)      a.(2) <- a.(2) + 1      Array.fold a ~init:0 ~f:( + )
let t = ref 0 in  for i = 1 to 3 do t := !t + i done;  !t     (* := write, ! read *)
```

## Errors

| Error | Fix |
|---|---|
| `Syntax error` on a `let` | look at the line **above**: missing `in`, or empty function |
| `has type X but ... expected of type Y` | you gave X, it wanted Y |
| `Unbound value x` | `x` doesn't exist here |
| type error on a line that looks fine | OCaml inferred the type from an **earlier** use, look there |
| `Syntax error: ) expected` in a lambda | missing `fun` |
| `Not_found_s` / exception at runtime | read the stack trace **bottom up**; often an empty line in example.txt |
| `has type 'a * 'b but ... expected int` | you called `f (a, b)`: write `f a b` |
| `Hint: This function application is partial` | you forgot an argument |
| unsure what `~f` receives | hover the function in VS Code: the type says it |
