open Base
open Stdio

let parse lines =
  let lines = List.filter lines ~f:(fun line -> not (String.is_empty line)) in
  let n = String.length (List.nth_exn lines 1) in
  let rooms =
    List.chunks_of lines ~length:((2 * n) + 1)
    |> List.map ~f:(fun chunk ->
      match chunk with
      | header :: rest ->
        let recursive, mundane = List.split_n rest n in
        header.[6], (Array.of_list recursive, Array.of_list mundane)
      | [] -> failwith "Empty chunk")
  in
  n, Map.of_alist_exn (module Char) rooms
;;

let inf = 100_000_000_000_000_000
let delta = [| -1, 0; 0, 1; 1, 0; 0, -1 |]

let door n d =
  let m = n / 2 in
  [| 0, m; m, n - 1; n - 1, m; m, 0 |].(d)
;;

let combine n tile =
  let dijkstra src =
    let rec go dist pq =
      match Set.min_elt pq with
      | None -> dist
      | Some ((du, (r, c, d)) as top) ->
        let pq = Set.remove pq top in
        let inside = List.init 4 ~f:(fun d' -> (r, c, d'), du + (tile r c).(d).(d')) in
        let across =
          let dr, dc = delta.(d) in
          let nr, nc = r + dr, c + dc in
          if nr >= 0 && nr < n && nc >= 0 && nc < n
          then [ (nr, nc, (d + 2) % 4), du + 1 ]
          else []
        in
        let dist, pq =
          List.fold (inside @ across) ~init:(dist, pq) ~f:(fun (dist, pq) (v, dv) ->
            let old = Option.value (Map.find dist v) ~default:inf in
            if dv < old
            then Map.set dist ~key:v ~data:dv, Set.add pq (dv, v)
            else dist, pq)
        in
        go dist pq
    in
    let r, c = door n src in
    go (Map.Poly.singleton (r, c, src) 0) (Set.Poly.singleton (0, (r, c, src)))
  in
  Array.init 4 ~f:(fun a ->
    let dist = dijkstra a in
    Array.init 4 ~f:(fun b ->
      let r, c = door n b in
      Option.value (Map.find dist (r, c, b)) ~default:inf))
;;

let solve (n, rooms) =
  let floor = Array.make_matrix ~dimx:4 ~dimy:4 0 in
  let wall = Array.make_matrix ~dimx:4 ~dimy:4 inf in
  let level0 =
    Map.map rooms ~f:(fun (_, mundane) ->
      combine n (fun r c -> if Char.equal mundane.(r).[c] '.' then floor else wall))
  in
  let step summaries =
    Map.map rooms ~f:(fun (recursive, _) ->
      combine n (fun r c -> Map.find_exn summaries recursive.(r).[c]))
  in
  let top = Fn.apply_n_times ~n:9 step level0 in
  (Map.find_exn top 'T').(3).(1)
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
