package main

import "deps:toml"
import "deps:toml/dates"

main :: proc() {
  section, err1 := toml.parse_file("deps/toml/example.toml", context.temp_allocator)
  default, err2 := toml.parse(#load("deps/toml/example.toml"), "example.toml", context.temp_allocator)

  if toml.print_error(err2) do return
  toml.print_error(err1)

  toml.print_table(section)

  inf := toml.get_f64(section, "infinity") or_else toml.get_f64_panic(default, "infinity")
  num := toml.get(i64, section, "num") or_else 5

  str  := toml.get(string, section, "multiline_str") or_else "bad"
  date := toml.get_date(section, "letsnot", "k", "l", "m", "n") or_else dates.Date {}
  list := toml.get_panic(^toml.List, section, "o", "p")
}
