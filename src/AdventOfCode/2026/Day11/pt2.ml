open Base
open Stdio

type op =
  | Add of int
  | Sub_from of int

type cond =
  | Always
  | Less of int
  | Greater of int

let parse_cond = function
  | [] -> Always
  | [ "if"; "acc"; "<"; y ] -> Less (Int.of_string y)
  | [ "if"; "acc"; ">"; y ] -> Greater (Int.of_string y)
  | _ -> failwith "Bad condition"
;;

let parse_line line =
  match String.split line ~on:' ' with
  | "acc" :: "=" :: "acc" :: "+" :: x :: rest -> Add (Int.of_string x), parse_cond rest
  | "acc" :: "=" :: x :: "-" :: "acc" :: rest ->
    Sub_from (Int.of_string x), parse_cond rest
  | _ -> failwith "Bad line"
;;

let inf = 1_000_000_000_000_000

let invert op (lo, hi) =
  match op with
  | Add x -> lo - x, hi - x
  | Sub_from x -> x - hi, x - lo
;;

let holds_range cond =
  match cond with
  | Always -> -inf, inf
  | Less x -> -inf, x - 1
  | Greater x -> x + 1, inf
;;

let fails_range cond =
  match cond with
  | Always -> []
  | Less x -> [ x, inf ]
  | Greater x -> [ -inf, x ]
;;

let intersect (a, b) (c, d) = if b < c || a > d then None else Some (max a c, min b d)

let normalize intervals =
  List.sort intervals ~compare:Poly.compare
  |> List.fold ~init:[] ~f:(fun acc (lo, hi) ->
    match acc with
    | (cur_lo, cur_hi) :: rest when lo <= cur_hi + 1 -> (cur_lo, max cur_hi hi) :: rest
    | _ -> (lo, hi) :: acc)
  |> List.rev
;;

let step_back intervals (op, cond) =
  List.concat_map intervals ~f:(fun s ->
    intersect (invert op s) (holds_range cond)
    :: List.map (fails_range cond) ~f:(intersect s))
  |> List.filter_opt
  |> normalize
;;

let parse lines = List.map lines ~f:parse_line

let solve instructions =
  List.rev instructions
  |> List.fold ~init:[ 2026, 2026 ] ~f:step_back
  |> List.sum (module Int) ~f:(fun (lo, hi) -> hi - lo + 1)
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
