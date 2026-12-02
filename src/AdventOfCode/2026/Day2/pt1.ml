open Base
open Stdio

let parse lines =
  lines |> List.hd_exn |> String.to_list |> List.map ~f:(String.index_exn "roygbv")
;;

let color_distance src dst = if src < dst then dst - src else dst - src + 6

let solve input =
  let total, _final_color =
    List.fold input ~init:(0, 0) ~f:(fun (total, color) next_color ->
      total + color_distance color next_color, next_color)
  in
  total
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
