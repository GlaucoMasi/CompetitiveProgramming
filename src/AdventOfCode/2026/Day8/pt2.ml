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
  let start = start + 100_000_000_000_000 in
  let seed_len = String.length seed in
  let length_after n = seed_len + (n * (n + 1) / 2) in
  let step_of p =
    let rec search lo hi =
      if lo = hi
      then lo
      else (
        let mid = (lo + hi) / 2 in
        if length_after mid >= p then search lo mid else search (mid + 1) hi)
    in
    search 1 (Float.to_int (Float.sqrt (2. *. Float.of_int p)) + 1)
  in
  let rec source p =
    if p <= seed_len
    then p
    else (
      let n = step_of p in
      let k = p - length_after (n - 1) in
      source ((2 * n) - k))
  in
  String.init len ~f:(fun i -> seed.[source (start + i) - 1])
;;

let () = In_channel.input_lines stdin |> parse |> solve |> printf "%s\n"
