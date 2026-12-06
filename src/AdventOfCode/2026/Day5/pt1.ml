open Base
open Stdio

type button =
  | Append of int
  | Mul of int
  | Div of int
  | Replace of char * char
  | Oct
  | Bksp

let parse_button token =
  let s = String.sub token ~pos:1 ~len:(String.length token - 2) in
  match s with
  | "oct" -> Oct
  | "bksp" -> Bksp
  | _ when Char.equal s.[0] '*' -> Mul (Int.of_string (String.drop_prefix s 1))
  | _ when Char.equal s.[0] '/' -> Div (Int.of_string (String.drop_prefix s 1))
  | _ when String.is_substring s ~substring:"->" -> Replace (s.[0], s.[3])
  | _ -> Append (Int.of_string s)
;;

let on_digits value ~f = Int.to_string value |> f |> Int.of_string

let press value button =
  match button with
  | Append a when value = 0 -> a
  | Append a -> on_digits value ~f:(fun d -> d ^ Int.to_string a)
  | Mul a -> value * a
  | Div a -> value / a
  | Replace (a, b) -> on_digits value ~f:(String.tr ~target:a ~replacement:b)
  | Oct -> Printf.sprintf "%o" value |> Int.of_string
  | Bksp -> value / 10
;;

let step buttons (reached, frontier) =
  let pressed =
    Set.to_list frontier
    |> List.concat_map ~f:(fun value -> List.map buttons ~f:(press value))
    |> Set.of_list (module Int)
  in
  let frontier = Set.diff pressed reached in
  Set.union reached frontier, frontier
;;

let parse lines = lines |> List.hd_exn |> String.split ~on:' ' |> List.map ~f:parse_button

let solve input =
  let start = Set.singleton (module Int) 0 in
  let reached, _frontier = Fn.apply_n_times ~n:3 (step input) (start, start) in
  Set.sum (module Int) reached ~f:Fn.id
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
