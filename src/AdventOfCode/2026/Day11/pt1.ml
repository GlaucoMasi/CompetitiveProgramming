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

let holds cond acc =
  match cond with
  | Always -> true
  | Less x -> acc < x
  | Greater x -> acc > x
;;

let apply op acc =
  match op with
  | Add x -> acc + x
  | Sub_from x -> x - acc
;;

let parse lines = List.map lines ~f:parse_line

let solve instructions =
  List.fold instructions ~init:2026 ~f:(fun acc (op, cond) ->
    if holds cond acc then apply op acc else acc)
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
