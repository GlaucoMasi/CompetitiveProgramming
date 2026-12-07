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

let parse lines = lines |> List.map ~f:parse_info |> Map.of_alist_multi (module String)

let solve infos =
  let memo = Hashtbl.create (module String) in
  let rec locate name =
    Hashtbl.find_or_add memo name ~default:(fun () ->
      let avail = Map.find infos name |> Option.value ~default:[] in
      List.find_map avail ~f:(fun info ->
        match info with
        | Absolute pos -> Some pos
        | Relative ((dx, dy), other) ->
          locate other |> Option.map ~f:(fun (x, y) -> x + dx, y + dy)
        | Between (a, b) ->
          Option.both (locate a) (locate b)
          |> Option.map ~f:(fun ((x1, y1), (x2, y2)) -> (x1 + x2) / 2, (y1 + y2) / 2)))
  in
  locate "SHOVEL" |> Option.value_exn
;;

let () =
  In_channel.input_lines stdin |> parse |> solve |> fun (x, y) -> printf "%d,%d\n" x y
;;
