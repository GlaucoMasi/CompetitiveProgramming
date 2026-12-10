open Base
open Stdio

let position_of ch lines =
  List.concat_mapi lines ~f:(fun r line ->
    String.to_list line
    |> List.filter_mapi ~f:(fun c x -> if Char.equal x ch then Some (r, c) else None))
;;

let parse_region region =
  Array.of_list region, position_of '@' region, position_of 'S' region
;;

let is_shelter grid (r, c) = Char.equal grid.(r).[c] 'S'
let is_open grid (r, c) = not (Char.equal grid.(r).[c] '#')
let directions = [ -1, 0; 1, 0; 0, -1; 0, 1 ]
let neighbours (r, c) = List.map directions ~f:(fun (dr, dc) -> r + dr, c + dc)

let shelter_distances grid shelters =
  let dist = Array.map grid ~f:(fun row -> Array.create ~len:(String.length row) (-1)) in
  let rec bfs frontier d =
    if not (List.is_empty frontier)
    then (
      List.iter frontier ~f:(fun (r, c) -> dist.(r).(c) <- d);
      let next =
        List.concat_map frontier ~f:neighbours
        |> List.filter ~f:(fun (r, c) -> is_open grid (r, c) && dist.(r).(c) = -1)
        |> List.dedup_and_sort ~compare:Poly.compare
      in
      bfs next (d + 1))
  in
  bfs shelters 0;
  dist
;;

let step grid state (dr, dc) =
  List.map state ~f:(fun (r, c) ->
    let next = r + dr, c + dc in
    if is_open grid next then next else r, c)
;;

let region_cost (grid, robots, shelters) =
  let dist = shelter_distances grid shelters in
  let h state = List.fold state ~init:0 ~f:(fun acc (r, c) -> Int.max acc dist.(r).(c)) in
  let best = Hashtbl.Poly.create () in
  let rec search queue =
    let ((_, g, state) as top) = Set.min_elt_exn queue in
    let queue = Set.remove queue top in
    if h state = 0
    then g
    else (
      let queue =
        List.map directions ~f:(step grid state)
        |> List.filter ~f:(fun next ->
          match Hashtbl.find best next with
          | None -> true
          | Some old_g -> g + 1 < old_g)
        |> List.fold ~init:queue ~f:(fun queue next ->
          Hashtbl.set best ~key:next ~data:(g + 1);
          Set.add queue (g + 1 + h next, g + 1, next))
      in
      search queue)
  in
  search (Set.Poly.singleton (h robots, 0, robots))
;;

let parse lines =
  lines
  |> List.group ~break:(fun a b -> String.is_empty a || String.is_empty b)
  |> List.filter ~f:(fun l -> not (String.is_empty (List.hd_exn l)))
  |> List.map ~f:parse_region
;;

let solve regions =
  List.fold regions ~init:1 ~f:(fun acc region -> acc * region_cost region)
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
