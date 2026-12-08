open Base
open Stdio

let value line = String.lsplit2_exn line ~on:':' |> snd |> String.strip

let parse lines =
  match lines with
  | [ seed; start; len ] ->
    value seed, Int.of_string (value start), Int.of_string (value len)
  | _ -> failwith "expected 3 lines"
;;

let solve (seed, start, len) =
  let buf = Buffer.create (start + len) in
  Buffer.add_string buf seed;
  let rec extend n =
    if Buffer.length buf < start + len - 1
    then (
      Buffer.To_string.sub buf ~pos:(n - 1) ~len:n |> String.rev |> Buffer.add_string buf;
      extend (n + 1))
  in
  extend 1;
  Buffer.To_string.sub buf ~pos:(start - 1) ~len
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%s\n"
