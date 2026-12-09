open Base
open Stdio

type dir =
  | Up
  | Down
  | Left
  | Right

let connects s d =
  match s, d with
  | '|', (Up | Down)
  | '-', (Left | Right)
  | 'F', (Right | Down)
  | '7', (Left | Down)
  | 'L', (Up | Right)
  | 'J', (Up | Left) -> true
  | _ -> false
;;

let opposite dir =
  match dir with
  | Up -> Down
  | Down -> Up
  | Left -> Right
  | Right -> Left
;;

let all_shapes = [ '|'; '-'; 'F'; '7'; 'L'; 'J' ]
let all_directions = [ Up; Down; Left; Right ]

let candidates ch =
  match ch with
  | '#' -> []
  | '.' -> all_shapes
  | shape -> [ shape ]
;;

let move r c d =
  match d with
  | Up -> r - 1, c
  | Down -> r + 1, c
  | Left -> r, c - 1
  | Right -> r, c + 1
;;

let inside grid r c =
  r >= 0 && r < Array.length grid && c >= 0 && c < Array.length grid.(0)
;;

let neighbour_options grid r c d =
  let nr, nc = move r c d in
  if (not (inside grid nr nc)) || List.is_empty grid.(nr).(nc)
  then false, true
  else (
    let options = grid.(nr).(nc) in
    let back = opposite d in
    ( List.exists options ~f:(fun x -> connects x back)
    , List.exists options ~f:(fun x -> not (connects x back)) ))
;;

let refine grid r c =
  let before = grid.(r).(c) in
  let after =
    List.filter before ~f:(fun s ->
      List.for_all all_directions ~f:(fun d ->
        let can_connect, can_not_connect = neighbour_options grid r c d in
        if connects s d then can_connect else can_not_connect))
  in
  grid.(r).(c) <- after;
  List.length after <> List.length before
;;

let rec update grid r c =
  if inside grid r c && refine grid r c
  then
    List.iter all_directions ~f:(fun d ->
      let nr, nc = move r c d in
      update grid nr nc)
;;

let cost s =
  match s with
  | '|' -> 2
  | '-' -> 3
  | 'F' -> 5
  | '7' -> 7
  | 'L' -> 11
  | 'J' -> 13
  | _ -> 0
;;

let score r c cell =
  match cell with
  | [ s ] -> cost s * (1 + r + (1000 * c))
  | _ -> 0
;;

let parse lines =
  lines
  |> List.map ~f:(fun line -> String.to_array line |> Array.map ~f:candidates)
  |> Array.of_list
;;

let solve grid =
  Array.iteri grid ~f:(fun r row -> Array.iteri row ~f:(fun c _ -> update grid r c));
  Array.foldi grid ~init:0 ~f:(fun r acc row ->
    Array.foldi row ~init:acc ~f:(fun c acc cell -> acc + score r c cell))
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
