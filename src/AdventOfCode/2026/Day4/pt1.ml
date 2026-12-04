open Base
open Stdio

let parse lines = lines

let has_period s p =
  let seen = Array.create ~len:(String.length s) '?' in
  String.for_alli s ~f:(fun i ch ->
    let k = i % p in
    if Char.equal ch '?'
    then true
    else if Char.equal seen.(k) '?'
    then (
      seen.(k) <- ch;
      true)
    else Char.equal seen.(k) ch)
;;

let min_period s =
  List.range 1 (String.length s) ~stop:`inclusive |> List.find_exn ~f:(has_period s)
;;

let solve input = List.sum (module Int) input ~f:min_period
let () = In_channel.input_lines stdin |> parse |> solve |> printf "%d\n"
