# OCaml cheat sheet

`./aoc new 3` · `./aoc run 3 1 [example.txt]` · `Ctrl+S` formats · test every example first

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
| `~f:g` | named argument `f = g` |
| `List.map l ~f:(String.index_exn "abc")` | partial application: missing arg = new function |
| `( + )`, `( * )` | operator as a function (`( * )` needs spaces) |
| `if a > b then a else b` | `a > b ? a : b` |
| `=` `<>` `not` | `==` `!=` `!` |
| `(a, b)` / `let a, b = pair in` | pair / unpack it |
| `_x` | unused variable |
| `'c'` / `"str"` | char / string |
| `failwith "msg"` | `throw` |
| `Printf.failwithf "bad %c" c ()` | `throw` with formatting |
| `-1 % 6 = 5` | Base `%` is never negative |

## match / Some / None

```ocaml
match c with                      match List.find l ~f:(fun x -> x > 3) with
| 'r' -> 0                        | Some x -> x
| _ -> failwith "?"               | None -> 0
```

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
| `List.range 1 4` · `List.range ~stride:(-1) 6 0` | `[1; 2; 3]` · `[6; ...; 1]` |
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

## Arrays `[| 1; 2 |]` and mutation

```ocaml
Array.init 6 ~f:(fun i -> List.count l ~f:(fun x -> x = i))   (* count into array *)
Array.create ~len:6 0      a.(2)      a.(2) <- a.(2) + 1      Array.fold a ~init:0 ~f:( + )
let t = ref 0 in  for i = 1 to 3 do t := !t + i done;  !t     (* := write, ! read *)
```

## Errors

| Error | Fix |
|---|---|
| `Syntax error` on a `let` | look at the line **above**: missing `in`, or empty function |
| `has type X but ... expected of type Y` | you gave X, it wanted Y |
| `Unbound value x` | `x` doesn't exist here |
