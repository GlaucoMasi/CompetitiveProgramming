open Base
open Stdio

let parse lines =
  let grid = Array.of_list lines in
  let points =
    List.concat_mapi lines ~f:(fun r line ->
      String.to_list line
      |> List.filter_mapi ~f:(fun c ch -> if Char.equal ch '#' then Some (r, c) else None))
  in
  grid, points
;;

let is_point grid (r, c) =
  r >= 0
  && r < Array.length grid
  && c >= 0
  && c < String.length grid.(r)
  && Char.equal grid.(r).[c] '#'
;;

let rec pairs l =
  match l with
  | [] -> []
  | x :: rest -> List.map rest ~f:(fun y -> x, y) @ pairs rest
;;

let is_square grid ((r, c1), (_, c2)) =
  let d = c2 - c1 in
  is_point grid (r + d, c1) && is_point grid (r + d, c2)
;;

let solve (grid, points) =
  points
  |> List.sort_and_group ~compare:(fun (r1, _) (r2, _) -> Int.compare r1 r2)
  |> List.concat_map ~f:pairs
  |> List.count ~f:(is_square grid)
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
