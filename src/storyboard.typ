#let english = (
  shot: "Shot", camera: "Camera", seconds: "s", length: "Length", start: "Start",
  action: "Action", sound: "Sound", title: "Title", total: "Running time",
)
#let soft = luma(110)
#let ruled = 0.4pt + luma(170)

/// The label of a field: from `labels`, else its own name with a capital letter.
#let label-of(labels, key) = {
  let known = english + labels
  let letters = key.clusters()
  if key in known { known.at(key) } else { upper(letters.first(default: "")) + letters.slice(calc.min(1, letters.len())).join(default: "").replace("-", " ") }
}

/// A field that is there but empty is a field without text.
#let blank(words) = words == none or words == "" or words == []

/// Seconds as minutes and seconds: 75 -> "1:15".
#let clock(seconds) = {
  let whole = int(calc.round(seconds))
  let rest = calc.rem(whole, 60)
  str(calc.div-euclid(whole, 60)) + ":" + if rest < 10 { "0" } + str(rest)
}

/// One shot. It returns data only: `board` and `shot-list` draw it.
///
/// - picture (content): what fills the frame, for example `image("one.jpg")` or a drawing. An image is cropped to the frame.
/// - camera (content): distance and movement, for example "Close-up, slow push in".
/// - seconds (int, float): how long the shot stays on screen.
/// - number (auto, content): a number of your own, for example "12A".
/// - rest: the action as the last argument, and any field of your own by name, for example `sound: [Rain]` or `light: [Low sun]`.
#let shot(picture: none, camera: none, seconds: none, number: auto, ..rest) = {
  assert(rest.pos().len() <= 1, message: "a shot takes one text, the action; give other notes a name, such as sound: [Rain]")
  assert(type(picture) != str, message: "a picture is an image, not its path: image(\"" + repr(picture).trim("\"") + "\")")
  assert(seconds == none or (type(seconds) in (int, float) and seconds >= 0), message: "seconds is a number from 0 up")
  let action = if rest.pos().len() == 1 { (action: rest.pos().first()) } else { (:) }
  (picture: picture, camera: camera, seconds: seconds, number: number, notes: action + rest.named())
}

/// The running time of all shots in seconds.
#let total-seconds(..shots) = shots.pos().map(one => if one.seconds == none { 0 } else { one.seconds }).sum(default: 0)

#let draw-frame(one, width, height, stroke, thirds) = block(width: width, height: height, stroke: stroke, clip: true, {
  if one.picture != none {
    set image(width: 100%, height: 100%, fit: "cover")
    align(center + horizon, one.picture)
  }
  if thirds {
    for part in (100% / 3, 200% / 3) {
      place(top + left, line(start: (part, 0%), end: (part, 100%), stroke: ruled))
      place(top + left, line(start: (0%, part), end: (100%, part), stroke: ruled))
    }
  }
})

#let draw-strip(one, index, labels) = {
  let has = one.camera != none or one.seconds != none or one.picture != none or one.notes.len() > 0
  let grey = text.with(fill: soft)
  grid(
    columns: (auto, 1fr, auto),
    column-gutter: 0.9em,
    if has or one.number != auto { strong[#label-of(labels, "shot") #if one.number == auto { index } else { one.number }] } else { grey(label-of(labels, "shot")) },
    if one.camera != none { one.camera } else if not has { grey(label-of(labels, "camera")) },
    if one.seconds != none [#one.seconds #label-of(labels, "seconds")] else if not has { grey(label-of(labels, "length")) },
  )
}

/// The notes under a frame. A field without text becomes ruled lines to write on.
#let draw-notes(one, fields, lines, labels) = {
  let own = one.notes.keys().filter(key => key not in fields)
  for key in fields + own {
    let words = one.notes.at(key, default: none)
    let name = text(fill: soft, size: 0.88em, label-of(labels, key))
    if not blank(words) {
      block(above: 0.7em, below: 0pt, [#name#h(0.6em)#words])
    } else {
      for row in range(lines) {
        block(above: 0pt, below: 0pt, height: 1.75em, width: 100%, align(bottom, grid(
          columns: (auto, 1fr),
          column-gutter: if row == 0 { 0.6em } else { 0pt },
          if row == 0 { name },
          align(bottom, line(length: 100%, stroke: ruled)),
        )))
      }
    }
  }
}

/// A storyboard: numbered frames in columns, with the notes under each frame.
///
/// - title (content): printed above the frames.
/// - ratio (float): width divided by height, for example `16/9`, `9/16`, `1` or `2.39`.
/// - columns (int): frames side by side.
/// - rows (auto, int): with a number, the frames shrink until that many rows fit on a page, and every page starts with the title.
///   Without one, a frame is as wide as its column, but never higher than the page.
/// - fields (array): the notes every shot has. Without text they become ruled lines.
/// - lines (int): ruled lines for a field without text.
/// - thirds (bool): thin lines for the rule of thirds.
/// - gutter (length): space between two columns.
/// - stroke (stroke): the line around a frame.
/// - labels (dictionary): your own words, for example `(shot: "Plano", action: "Acción")`.
#let board(
  title: none, ratio: 16 / 9, columns: 2, rows: auto, fields: ("action", "sound"), lines: 1, thirds: false,
  gutter: 1.6em, stroke: 0.6pt + luma(60), labels: (:), ..shots,
) = layout(size => {
  assert(type(columns) == int and columns > 0, message: "columns is a whole number from 1 up")
  assert(rows == auto or (type(rows) == int and rows > 0), message: "rows is auto or a whole number from 1 up")
  assert(ratio > 0, message: "ratio is width divided by height, for example 16 / 9")
  let shots = shots.pos()
  let gap = measure(h(gutter)).width
  let wide = (size.width - gap * (columns - 1)) / columns
  let parts = if rows == auto or shots.len() == 0 { (shots,) } else { shots.chunks(columns * rows) }
  for (page, part) in parts.enumerate() {
    let first = if page == 0 { 0 } else { page * columns * rows }
    let head = if title != none or parts.len() > 1 {
      block(below: 1.1em, width: 100%, grid(columns: (1fr, auto), text(size: 1.35em, strong(title)), if parts.len() > 1 { text(fill: soft)[#(page + 1) / #parts.len()] }))
    }
    let cells = part.enumerate().map(((at, one)) => (strip: draw-strip(one, first + at + 1, labels), notes: draw-notes(one, fields, lines, labels), one: one))
    // What stands around the frames: 1.1em below the title, 1.5em between two rows, 1.2em inside a row.
    let words = calc.max(0pt, ..cells.map(cell => measure(width: wide, cell.strip).height + measure(width: wide, cell.notes).height))
    let count = if rows == auto { 1 } else { rows }
    let head-height = if head == none or rows == auto { 0pt } else { measure(width: size.width, head).height + 1.1em.to-absolute() }
    let free = size.height - head-height - (count - 1) * 1.5em.to-absolute()
    let height = free / count - 1.2em.to-absolute() - if rows == auto { 3em.to-absolute() } else { words }
    let width = calc.min(wide, ratio * calc.max(1cm, height))
    if page > 0 { colbreak() }
    head
    grid(
      columns: (1fr,) * columns, column-gutter: gutter, row-gutter: 1.5em,
      ..cells.map(cell => block(breakable: false, width: 100%, {
        block(below: 0.45em, cell.strip)
        block(above: 0pt, below: 0.2em, draw-frame(cell.one, width, width / ratio, stroke, thirds))
        cell.notes
      })),
    )
  }
})

/// A page to draw on: empty frames and ruled lines. It takes the same settings as `board`.
#let empty-board(columns: 2, rows: 3, lines: 2, ..settings) = {
  assert(type(rows) == int and rows > 0, message: "an empty board needs a number of rows")
  board(columns: columns, rows: rows, lines: lines, ..settings, ..range(columns * rows).map(_ => shot()))
}

/// The same shots as a table with start times, for the day of the shoot.
#let shot-list(labels: (:), ..shots) = {
  let shots = shots.pos()
  let own = shots.map(one => one.notes.keys()).flatten().dedup()
  let name = key => text(fill: soft, size: 0.88em, label-of(labels, key))
  let passed = 0
  let rows = ()
  for (at, one) in shots.enumerate() {
    rows += (
      strong[#if one.number == auto { at + 1 } else { one.number }],
      clock(passed),
      if one.seconds != none [#one.seconds #label-of(labels, "seconds")],
      one.camera,
      ..own.map(key => one.notes.at(key, default: none)),
    )
    if one.seconds != none { passed += one.seconds }
  }
  table(
    columns: (auto, auto, auto, 1fr) + own.map(key => if key == "action" { 2fr } else { 1fr }),
    stroke: (x, y) => (bottom: ruled), inset: (x: 0.5em, y: 0.6em), align: start,
    table.header(..("shot", "start", "length", "camera", ..own).map(name)),
    ..rows,
  )
  align(end, text(fill: soft)[#label-of(labels, "total"): #clock(passed)])
}
