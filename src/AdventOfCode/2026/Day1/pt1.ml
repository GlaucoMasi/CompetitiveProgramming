open Base
open Stdio

let parse lines = List.map lines ~f:Int.of_string

let solve nums =
  let groups = List.sort_and_group nums ~compare:Int.compare in
  let sorted =
    List.sort groups ~compare:(fun a b -> Int.compare (List.length b) (List.length a))
  in
  let top = List.take sorted 3 in
  let ids = List.map top ~f:List.hd_exn in
  List.fold ids ~init:1 ~f:( * )
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
