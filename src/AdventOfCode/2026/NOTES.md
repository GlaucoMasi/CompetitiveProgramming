# OCaml notes

Things I learned, day by day. C++ equivalents in comments.

## Workflow

```bash
./aoc new 3                  # create Day3/
./aoc run 3 1                # run part 1 on input.txt
./aoc run 3 1 example.txt    # run part 1 on the example
```

- `Ctrl+S` formats the file (auto-save doesn't).
- Test on **every** example of the puzzle before running the real input, and again after every change.
- Part 2: start by copying `pt1.ml` into `pt2.ml`.

## File shape

```ocaml
open Base     (* using namespace: Jane Street's standard library *)
open Stdio    (* input/output, printf *)

let parse lines = ...     (* string list -> your data *)
let solve data = ...      (* your data -> int *)
let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"   (* main *)
```

## `let` and `in`

```ocaml
let solve nums =          (* function solve(nums) *)
  let a = ... in          (* auto a = ...;  every inner let ends with in *)
  let b = ... in
  a + b                   (* last line = return value: no let, no in *)
;;                        (* formatter adds ;; after multi-line top-level functions *)
```

- No `return`: a function returns its last expression.
- `let x = 5 in x + 1` reads "let x be 5 in x + 1".
- Top-level `let` (not inside a function) has no `in`.
- Normal variables can't be changed. For that use `ref` or an array (below).

## Functions

```ocaml
f x y                                (* f(x, y): spaces, no parens, no commas *)
fun x -> x * 10                      (* lambda: [](int x) { return x * 10; } *)
List.map nums ~f:(fun x -> x * 10)   (* ~f: is a named argument, "using this function" *)
List.map nums ~f:Int.of_string       (* pass a function without calling it *)
List.map chars ~f:(String.index_exn "roygbv")   (* partial application: give fewer
                                                   args, get a function waiting for the rest *)
List.fold nums ~init:0 ~f:( + )      (* operators as functions; ( * ) needs the spaces *)
```

## `|>` (pipe)

`x |> f` is `f x`. Read left to right:

```ocaml
lines |> List.hd_exn |> String.to_list |> List.map ~f:color_index
```

## `if` and comparisons

```ocaml
let m = if a > b then a else b       (* a > b ? a : b; both branches same type *)
```

| C++ | OCaml |
|---|---|
| `==` | `=` |
| `!=` | `<>` |
| `!` | `not` |
| `&&`, `\|\|`, `<`, `>`, `<=`, `>=` | same |

`Int.max a b`. In Base, `%` is never negative: `-1 % 6 = 5`.

## `match` (switch)

```ocaml
let color_index c =
  match c with
  | 'r' -> 0
  | 'o' -> 1
  | _ -> Printf.failwithf "unknown letter %c" c ()   (* _ = default; failwith = throw *)
```

## Maybe a value: `Some` / `None`

```ocaml
match List.find colors ~f:(fun c -> c > 0) with
| Some c -> 6 - c       (* found: use c *)
| None -> 0             (* not found *)
```

A `match` returns a value: `let loss = match ... with ... in`.

## Lists `[1; 2; 3]`

| Code | Result |
|---|---|
| `List.length l` | number of elements |
| `List.map [1; 2] ~f:(fun x -> x * 10)` | `[10; 20]` |
| `List.iter l ~f:(printf "%d ")` | do something with each (prints) |
| `List.fold [2; 3; 4] ~init:0 ~f:( + )` | `9`: combine into one value |
| `List.reduce_exn [2; 3; 4] ~f:( + )` | `9`: fold starting from the first element |
| `List.hd_exn [9; 8]` | `9`: first element |
| `List.tl_exn [9; 8; 7]` | `[8; 7]`: all but the first |
| `List.take [10; 20; 30] 2` | `[10; 20]`: first n, still a list |
| `List.sort l ~compare:Int.compare` | ascending |
| `List.sort l ~compare:(fun a b -> Int.compare b a)` | descending (b before a) |
| `List.sort_and_group [5; 7; 5] ~compare:Int.compare` | `[[5; 5]; [7]]` |
| `List.count l ~f:(fun x -> x = 3)` | how many satisfy it (count_if) |
| `List.find l ~f:(fun x -> x > 3)` | `Some x` or `None` |
| `List.range 1 4` | `[1; 2; 3]` (stops before 4) |
| `List.range ~stride:(-1) 6 0` | `[6; 5; 4; 3; 2; 1]` |

`_exn` at the end of a name = can throw (empty list, not found...).

## Fold with two values: a pair as accumulator

```ocaml
let total, _last_color =                       (* unpack the final pair; _ = unused *)
  List.fold program ~init:(0, 0) ~f:(fun (total, color) next_color ->
    total + distance color next_color, next_color)    (* return the new pair *)
in
total
```

Like a C++ loop with two variables: each step returns their new values.

## Strings and chars

```ocaml
String.to_list "cat"            (* ['c'; 'a'; 't'] *)
String.index_exn "roygbv" 'y'   (* 2: position of the char, like s.find(c) *)
Int.of_string "57"              (* stoi *)
'c'                             (* char: single quotes *)
```

## Arrays `[| 1; 2; 3 |]` (fixed size, mutable)

```ocaml
Array.create ~len:6 0                          (* vector<int>(6, 0) *)
Array.init 6 ~f:(fun i -> i * i)               (* element i = f i *)
counts.(2)                                     (* counts[2] *)
counts.(2) <- counts.(2) + 1                   (* counts[2] += 1 *)
Array.fold counts ~init:0 ~f:( + )             (* sum *)
```

Count occurrences into a fixed-size array:

```ocaml
Array.init 6 ~f:(fun color -> List.count colors ~f:(fun c -> c = color))
```

## Mutable variables and loops (fine for simulations)

```ocaml
let total = ref 0 in        (* int total = 0; *)
for i = 1 to 3 do           (* for (int i = 1; i <= 3; i++) *)
  total := !total + i       (* := assigns, ! reads *)
done;                       (* ; = do this, then continue *)
!total
```

## Printing

```ocaml
printf "%d\n" n                  (* int *)
printf "%s %c\n" s c             (* string, char *)
In_channel.input_lines stdin |> parse |> List.iter ~f:(printf "%d ")   (* debug a list *)
```

## Reading errors

| Error | Usually means |
|---|---|
| `Syntax error` on a `let` | the line **above** is broken: missing `in`, or a function with nothing after `=` |
| `This expression has type X but an expression was expected of type Y` | you gave X, it wanted Y (list vs string, array vs list...) |
| `Unbound value x` | `x` doesn't exist here (typo, or used before/outside where it's defined) |

## Days

- **Day 1:** 3 most frequent numbers. `sort_and_group`, sort by `List.length`, `take`, `fold` for the product.
- **Day 2:** robot on a color cycle. Part 1: `fold` with a pair. Part 2: count colors into an array, then a formula instead of simulating.
