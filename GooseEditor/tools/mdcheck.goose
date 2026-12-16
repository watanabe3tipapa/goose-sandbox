// mdcheck.goose -- offline Markdown checker for documents exported
// from Goose Editor (and compatible .md / .qmd / .mdv sources).
//
//   goose run GooseEditor/tools/mdcheck.goose -- --in doc.md --out report.json
//
// It reports the heading outline, basic line-based statistics, and
// structural issues (unclosed code fences, front matter, or :::
// containers) as one JSON report. YAML front matter (used by Quarto
// .qmd exports and .mdv files) is skipped, and ::: container
// delimiters are counted instead of being read as prose. The exit
// status is non-zero when issues are found (the report is still
// written first).

import std;
import os;
import json;

fn skip_spaces(line: u8[:]) -> i64 {
  var pos = 0;
  var started = false;
  for j in 0..line.len {
    let b = line[j];
    if !started && (b == ' ' || b == '\t') {
      pos = j + 1;
    } else {
      started = true;
    }
  }
  return pos;
}

fn is_fence(line: u8[:], start: i64) -> bool {
  if start + 3 > line.len { return false; }
  let a = line[start];
  let b = line[start + 1];
  let c = line[start + 2];
  return a == b && b == c && (a == '`' || a == '~');
}

fn is_container(line: u8[:], start: i64) -> bool {
  if start + 3 > line.len { return false; }
  return line[start] == ':' && line[start + 1] == ':' && line[start + 2] == ':';
}

fn heading_level(line: u8[:], start: i64) -> i64 {
  var level = 0;
  var i = start;
  while i < line.len && line[i] == '#' {
    level++;
    i++;
  }
  if level == 0 || level > 6 { return 0; }
  if i < line.len && line[i] != ' ' && line[i] != '\t' { return 0; }
  return level;
}

fn is_hr(line: u8[:], start: i64) -> bool {
  var marker: u8 = 0;
  var count = 0;
  for j in start..line.len {
    let b = line[j];
    if b == ' ' || b == '\t' { continue; }
    if b != '-' && b != '*' && b != '_' { return false; }
    if marker == 0 { marker = b; }
    if b != marker { return false; }
    count++;
  }
  return count >= 3;
}

fn is_list(line: u8[:], start: i64) -> bool {
  if start >= line.len { return false; }
  let b = line[start];
  if b == '-' || b == '*' || b == '+' {
    return start + 1 >= line.len || line[start + 1] == ' ' || line[start + 1] == '\t';
  }
  if b >= '0' && b <= '9' {
    var i = start;
    while i < line.len && line[i] >= '0' && line[i] <= '9' { i++; }
    if i < line.len && (line[i] == '.' || line[i] == ')') {
      return i + 1 >= line.len || line[i + 1] == ' ' || line[i + 1] == '\t';
    }
  }
  return false;
}

// Approximate inlineToPlain: drop code/emphasis markers and link
// targets, keeping link text. Byte-based; UTF-8 bytes pass through.
fn plain_text(line: u8[:]) -> u8[>..] {
  var out: u8[>..] = [];
  var i = 0;
  while i < line.len {
    let b = line[i];
    if b == '`' || b == '*' || b == '_' || b == '~' {
      i++;
    } else if b == '[' {
      i++;
      while i < line.len && line[i] != ']' {
        out.push(line[i]);
        i++;
      }
      if i < line.len { i++; }
      if i < line.len && line[i] == '(' {
        while i < line.len && line[i] != ')' { i++; }
        if i < line.len { i++; }
      }
    } else {
      out.push(b);
      i++;
    }
  }
  return out;
}

// Copy at most max_chars Unicode characters (counting UTF-8 lead
// bytes) from s into a fresh builder.
fn take_chars(s: u8[:], max_chars: i64) -> u8[>..] {
  var out: u8[>..] = [];
  var chars = 0;
  var i = 0;
  while i < s.len {
    let b = s[i] as i64;
    let is_lead = b < 128 || b >= 192;
    if is_lead {
      if chars >= max_chars { break; }
      chars++;
    }
    out.push(s[i]);
    i++;
  }
  return out;
}

fn basename(path: u8[:]) -> u8[:] {
  var last = -1;
  for j in 0..path.len {
    if path[j] == '/' { last = j; }
  }
  if last >= 0 { return path[last + 1..]; }
  return path;
}

fn main() {
  var in_path: u8[>..] = [];
  in_path.append("GooseEditor/tools/fixtures/sample.md");
  var out_path: u8[>..] = [];
  out_path.append("mdcheck-report.json");

  let argv = args();
  for i in 1..argv.len {
    if argv[i] == "--in" && i + 1 < argv.len {
      in_path = [];
      in_path.append(argv[i + 1]);
    } else if argv[i] == "--out" && i + 1 < argv.len {
      out_path = [];
      out_path.append(argv[i + 1]);
    }
  }

  var text: u8[>..] = [];
  if !read_file(in_path, text) { abort("cannot read input file"); }

  let parts = split(text, '\n');
  var total_lines = 0;
  if text.len > 0 { total_lines = parts.len; }

  var out: u8[>..] = [];
  out.push('{');
  json::format_key(out, "tool");
  json::format_string(out, "goose-mdcheck");
  out.push(',');
  json::format_key(out, "input");
  json::format_string(out, basename(in_path));
  out.push(',');

  var in_front = false;
  var front_seen = false;
  var in_fence = false;
  var fence_line = 0;
  var headings = 0;
  var lists = 0;
  var quotes = 0;
  var hrs = 0;
  var fence_delims = 0;
  var containers = 0;
  var container_depth = 0;
  var container_line = 0;
  var issue_count = 0;
  var heading_title: u8[>..] = [];
  var have_heading_title = false;
  var fm_title: u8[>..] = [];
  var have_fm_title = false;
  var para_title: u8[>..] = [];
  var have_para_title = false;

  json::format_key(out, "outline");
  out.push('[');
  var first_outline = true;

  for line, idx in parts {
    let lineno = idx + 1;
    let t = trim(line);
    if in_front {
      if t == "---" || t == "..." {
        in_front = false;
      } else if !have_fm_title && starts_with(t, "title:") {
        var v = trim(t[6..]);
        if v.len >= 2 && v[0] == '"' && v[v.len - 1] == '"' {
          v = v[1..v.len - 1];
        } else if v.len >= 2 && v[0] == '\'' && v[v.len - 1] == '\'' {
          v = v[1..v.len - 1];
        }
        var ci = 0;
        var ccount = 0;
        while ci < v.len && ccount < 48 {
          let bv = v[ci] as i64;
          if bv < 128 || bv >= 192 { ccount++; }
          if ccount <= 48 { fm_title.push(v[ci]); }
          ci++;
        }
        have_fm_title = true;
      }
    } else if idx == 0 && t == "---" {
      in_front = true;
      front_seen = true;
    } else {
      let start = skip_spaces(line);
      if in_fence {
        if is_fence(line, start) {
          in_fence = false;
          fence_delims++;
        }
      } else if is_fence(line, start) {
        in_fence = true;
        fence_line = lineno;
        fence_delims++;
      } else if is_container(line, start) {
        let rest = trim(line[start + 3..]);
        if rest.len == 0 {
          if container_depth > 0 { container_depth--; }
        } else {
          container_depth++;
          containers++;
          container_line = lineno;
        }
      } else {
        let level = heading_level(line, start);
        if level > 0 {
          headings++;
          let htext = plain_text(trim(line[start + level..]));
          if !first_outline { out.push(','); }
          first_outline = false;
          out.push('{');
          json::format_key(out, "level");
          json::format_int(out, level);
          out.push(',');
          json::format_key(out, "text");
          json::format_string(out, htext);
          out.push(',');
          json::format_key(out, "line");
          json::format_int(out, lineno);
          out.push('}');
          if !have_heading_title {
            heading_title = take_chars(htext, 48);
            have_heading_title = true;
          }
        } else if t.len == 0 {
          // blank line
        } else if is_hr(line, start) {
          hrs++;
        } else if is_list(line, start) {
          lists++;
        } else if line[start] == '>' {
          quotes++;
        } else if !have_para_title {
          para_title = take_chars(plain_text(t), 48);
          have_para_title = true;
        }
      }
    }
  }

  out.push(']');
  out.push(',');

  json::format_key(out, "statistics");
  out.push('{');
  json::format_key(out, "lines");
  json::format_int(out, total_lines);
  out.push(',');
  json::format_key(out, "bytes");
  json::format_int(out, text.len);
  out.push(',');
  json::format_key(out, "headings");
  json::format_int(out, headings);
  out.push(',');
  json::format_key(out, "lists");
  json::format_int(out, lists);
  out.push(',');
  json::format_key(out, "quotes");
  json::format_int(out, quotes);
  out.push(',');
  json::format_key(out, "hrs");
  json::format_int(out, hrs);
  out.push(',');
  json::format_key(out, "fence_delimiters");
  json::format_int(out, fence_delims);
  out.push(',');
  json::format_key(out, "containers");
  json::format_int(out, containers);
  out.push(',');
  json::format_key(out, "front_matter");
  if front_seen { out.append("true"); } else { out.append("false"); }
  out.push('}');
  out.push(',');

  json::format_key(out, "title");
  if have_heading_title {
    json::format_string(out, heading_title);
  } else if have_fm_title {
    json::format_string(out, fm_title);
  } else if have_para_title {
    json::format_string(out, para_title);
  } else {
    json::format_string(out, "");
  }
  out.push(',');

  json::format_key(out, "issues");
  out.push('[');
  var first_issue = true;
  if in_front {
    issue_count++;
    out.push('{');
    json::format_key(out, "kind");
    json::format_string(out, "unclosed-front-matter");
    out.push(',');
    json::format_key(out, "line");
    json::format_int(out, 1);
    out.push('}');
    first_issue = false;
  }
  if in_fence {
    issue_count++;
    if !first_issue { out.push(','); }
    first_issue = false;
    out.push('{');
    json::format_key(out, "kind");
    json::format_string(out, "unclosed-fence");
    out.push(',');
    json::format_key(out, "line");
    json::format_int(out, fence_line);
    out.push('}');
  }
  if container_depth > 0 {
    issue_count++;
    if !first_issue { out.push(','); }
    out.push('{');
    json::format_key(out, "kind");
    json::format_string(out, "unclosed-container");
    out.push(',');
    json::format_key(out, "line");
    json::format_int(out, container_line);
    out.push('}');
  }
  out.push(']');
  out.push('}');

  out.push('\n');
  if !write_file(out_path, out) { abort("cannot write output file"); }
  print("wrote ", out_path, " (", out.len, " bytes) issues=", issue_count);
  if issue_count > 0 { abort("mdcheck found issues"); }
}
