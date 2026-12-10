open Base
open Stdio

let position_of ch lines =
  List.concat_mapi lines ~f:(fun r line ->
    String.to_list line
    |> List.filter_mapi ~f:(fun c x -> if Char.equal x ch then Some (r, c) else None))
;;

let parse_region region = Array.of_list region, position_of '@' region
let is_shelter grid (r, c) = Char.equal grid.(r).[c] 'S'
let is_open grid (r, c) = not (Char.equal grid.(r).[c] '#')
let neighbours (r, c) = [ r - 1, c; r + 1, c; r, c - 1; r, c + 1 ]

let nearest_shelter grid visited start =
  let mark cells = List.iter cells ~f:(fun (r, c) -> visited.(r).(c) <- true) in
  let rec bfs frontier dist =
    mark frontier;
    if List.exists frontier ~f:(is_shelter grid)
    then dist
    else (
      let next =
        List.concat_map frontier ~f:neighbours
        |> List.filter ~f:(fun (r, c) -> is_open grid (r, c) && not visited.(r).(c))
      in
      bfs next (dist + 1))
  in
  bfs [ start ] 0
;;

let region_cost (grid, robots) =
  let visited =
    Array.map grid ~f:(fun row -> Array.create ~len:(String.length row) false)
  in
  List.sum (module Int) robots ~f:(nearest_shelter grid visited)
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
