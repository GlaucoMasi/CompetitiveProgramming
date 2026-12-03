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

let is_square grid ((r1, c1), (r2, c2)) =
  let dr = r2 - r1 in
  let dc = c2 - c1 in
  (dr <> 0 || dc <> 0)
  && is_point grid (r2 + dc, c2 - dr)
  && is_point grid (r1 + dc, c1 - dr)
;;

let solve (grid, points) =
  List.cartesian_product points points |> List.count ~f:(is_square grid) |> fun n -> n / 4
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
