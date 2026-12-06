open Base
open Stdio

let edges line =
  let node, rest = String.lsplit2_exn line ~on:'-' in
  let node = Int.of_string node in
  rest
  |> String.split ~on:','
  |> List.map ~f:Int.of_string
  |> List.concat_map ~f:(fun neighbour -> [ node, neighbour; neighbour, node ])
;;

let find_corners graph =
  graph |> Map.filter ~f:(fun neighbours -> List.length neighbours = 2) |> Map.keys
;;

let distances graph start =
  let rec bfs dist frontier d =
    match frontier with
    | [] -> dist
    | _ ->
      let next =
        frontier
        |> List.concat_map ~f:(Map.find_exn graph)
        |> List.filter ~f:(fun node -> not (Map.mem dist node))
        |> List.dedup_and_sort ~compare:Int.compare
      in
      let dist =
        List.fold next ~init:dist ~f:(fun dist node ->
          Map.set dist ~key:node ~data:(d + 1))
      in
      bfs dist next (d + 1)
  in
  bfs (Map.singleton (module Int) start 0) [ start ] 0
;;

let parse lines = List.concat_map lines ~f:edges |> Map.of_alist_multi (module Int)

let solve graph =
  let n = Float.sqrt (Float.of_int (Map.length graph)) |> Int.of_float in
  let one_side_away dist node = Map.find_exn dist node = n - 1 in
  let corners = find_corners graph in
  let c1 = List.hd_exn corners in
  let d1 = distances graph c1 in
  let c2 = List.find_exn corners ~f:(one_side_away d1) in
  let d2 = distances graph c2 in
  Map.keys graph
  |> List.find_exn ~f:(fun node -> one_side_away d1 node && one_side_away d2 node)
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
