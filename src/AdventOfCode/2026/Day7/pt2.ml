open Base
open Stdio

type info =
  | Absolute of (int * int)
  | Relative of (int * int) * string
  | Between of string * string

let parse_coords token =
  let x, y = String.lsplit2_exn token ~on:',' in
  Int.of_string x, Int.of_string y
;;

let parse_info line =
  match String.split line ~on:' ' with
  | [ name; "is"; "at"; coords ] -> name, Absolute (parse_coords coords)
  | [ name; "is"; coords; "from"; other ] -> name, Relative (parse_coords coords, other)
  | [ name; "is"; "between"; a; "and"; b ] -> name, Between (a, b)
  | _ -> failwith "unknown line"
;;

let names_in (name, info) =
  match info with
  | Absolute _ -> [ name ]
  | Relative (_, other) -> [ name; other ]
  | Between (a, b) -> [ name; a; b ]
;;

(* Gauss-Jordan elimination on [coefficients | rx ry].
   For each variable: Some (x, y) if the system determines it, None otherwise. *)
let solve_linear n equations =
  let rows =
    Array.of_list_map equations ~f:(fun (coefficients, (rx, ry)) ->
      let row = Array.create ~len:(n + 2) 0. in
      List.iter coefficients ~f:(fun (j, c) -> row.(j) <- row.(j) +. c);
      row.(n) <- rx;
      row.(n + 1) <- ry;
      row)
  in
  let eps = 1e-9 in
  let pivot_row = Array.create ~len:n None in
  let next = ref 0 in
  for col = 0 to n - 1 do
    if !next < Array.length rows
    then (
      let best = ref !next in
      for i = !next + 1 to Array.length rows - 1 do
        if Float.(abs rows.(i).(col) > abs rows.(!best).(col)) then best := i
      done;
      if Float.(abs rows.(!best).(col) > eps)
      then (
        Array.swap rows !next !best;
        let pivot = rows.(!next) in
        let p = pivot.(col) in
        Array.map_inplace pivot ~f:(fun v -> v /. p);
        Array.iteri rows ~f:(fun i row ->
          let factor = row.(col) in
          if i <> !next && Float.(abs factor > eps)
          then Array.iteri pivot ~f:(fun j v -> row.(j) <- row.(j) -. (factor *. v)));
        pivot_row.(col) <- Some !next;
        Int.incr next))
  done;
  Array.mapi pivot_row ~f:(fun col r ->
    Option.bind r ~f:(fun r ->
      let row = rows.(r) in
      let free = ref false in
      for j = 0 to n - 1 do
        if j <> col && Float.(abs row.(j) > eps) then free := true
      done;
      if !free then None else Some (row.(n), row.(n + 1))))
;;

let parse lines = lines |> List.map ~f:parse_info

let solve infos =
  let index =
    infos
    |> List.concat_map ~f:names_in
    |> List.dedup_and_sort ~compare:String.compare
    |> List.mapi ~f:(fun i name -> name, i)
    |> Map.of_alist_exn (module String)
  in
  let equation (name, info) =
    match info with
    | Absolute (x, y) -> [ name, 1. ], (Float.of_int x, Float.of_int y)
    | Relative ((dx, dy), other) ->
      [ name, 1.; other, -1. ], (Float.of_int dx, Float.of_int dy)
    | Between (a, b) -> [ name, 1.; a, -0.5; b, -0.5 ], (0., 0.)
  in
  let equations =
    List.map infos ~f:(fun info ->
      let coeffs, rhs = equation info in
      List.map coeffs ~f:(fun (name, c) -> Map.find_exn index name, c), rhs)
  in
  let values = solve_linear (Map.length index) equations in
  let x, y = Option.value_exn values.(Map.find_exn index "X") in
  Float.iround_nearest_exn x, Float.iround_nearest_exn y
;;

let () =
  In_channel.input_lines stdin |> parse |> solve |> fun (x, y) -> printf "%d,%d\n" x y
;;
