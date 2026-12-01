let lines = In_channel.input_all stdin |> String.trim |> String.split_on_char '\n'

let () =
  let ans = List.length lines in
  Printf.printf "%d\n" ans
