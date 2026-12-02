open Base
open Stdio

let count_colors colors =
  Array.init 6 ~f:(fun color -> List.count colors ~f:(fun x -> x = color))
;;

let parse lines =
  lines
  |> List.hd_exn
  |> String.to_list
  |> List.map ~f:(String.index_exn "roygbv")
  |> count_colors
;;

let solve counts =
  let n = Array.fold counts ~init:0 ~f:( + ) in
  let last_color = List.find (List.range 1 6) ~f:(fun color -> counts.(color) > 0) in
  let loss =
    match last_color with
    | Some color -> 6 - color
    | None -> 0
  in
  (6 * n) - loss
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
