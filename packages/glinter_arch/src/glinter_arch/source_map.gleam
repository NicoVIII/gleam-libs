/// Maps SHA-1 hashes of Gleam source files to their relative paths within a
/// directory. Allows callers to look up a file's path from its content alone,
/// without knowing the original filename — used by lint rules that receive
/// parsed source but need to report a file location.
import gleam/crypto
import gleam/dict
import gleam/list
import gleam/string
import simplifile

pub opaque type T {
  T(dict.Dict(BitArray, String))
}

fn hash_from_source(source: String) -> BitArray {
  crypto.hash(crypto.Sha1, <<source:utf8>>)
}

fn path_to_entry(
  path: String,
  dir: String,
) -> Result(#(BitArray, String), Nil) {
  case simplifile.read(path) {
    Ok(source) -> {
      let relative = string.drop_start(path, string.length(dir) + 1)
      // files are pre-filtered to .gleam, so drop_end(6) is safe
      let module_name = string.drop_end(relative, 6)
      Ok(#(hash_from_source(source), module_name))
    }
    Error(_) -> Error(Nil)
  }
}

pub fn build_source_map(dir: String) -> T {
  case simplifile.get_files(dir) {
    // nolint: thrown_away_error -- hides an unreadable directory, see #2
    Error(_) -> dict.new()
    Ok(files) ->
      files
      |> list.filter(fn(f) { string.ends_with(f, ".gleam") })
      |> list.filter_map(path_to_entry(_, dir))
      |> list.fold(dict.new(), fn(acc, entry) {
        let #(hash, path) = entry
        case dict.has_key(acc, hash) {
          // nolint: avoid_panic -- crashes on two equal files, see #2
          True -> panic as { "Source map hash collision: " <> path }
          False -> dict.insert(acc, hash, path)
        }
      })
  }
  |> T
}

pub fn get(map: T, source: String) -> Result(String, Nil) {
  let T(entries) = map
  hash_from_source(source)
  |> dict.get(entries, _)
}
