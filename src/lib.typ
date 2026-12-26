/// Storyboards, shot lists and empty storyboard pages, all from the same list of shots.

#let _labels = (
  shot: "Shot", camera: "Camera", seconds: "s", length: "Length", start: "Start",
  action: "Action", sound: "Sound", title: "Title", total: "Running time",
)
#let _soft = luma(110)
#let _rule = 0.4pt + luma(170)

/// The label of a field: from `labels`, else its own name with a capital letter.
#let _label(labels, key) = {
  let known = _labels + labels
  known.at(key, default: upper(key.first()) + key.slice(1).replace("-", " "))
}

/// Seconds as minutes and seconds: 75 -> "1:15".
#let _clock(seconds) = {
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
  let action = if rest.pos().len() == 1 { (action: rest.pos().first()) } else { (:) }
  (picture: picture, camera: camera, seconds: seconds, number: number, notes: action + rest.named())
}

/// The running time of all shots in seconds.
#let total-seconds(..shots) = shots.pos().map(one => if one.seconds == none { 0 } else { one.seconds }).sum(default: 0)

#let _frame(one, width, height, stroke, thirds) = block(width: width, height: height, stroke: stroke, clip: true, {
  if one.picture != none {
    set image(width: 100%, height: 100%, fit: "cover")
    align(center + horizon, one.picture)
  }
  if thirds {
    for part in (100% / 3, 200% / 3) {
      place(top + left, line(start: (part, 0%), end: (part, 100%), stroke: _rule))
      place(top + left, line(start: (0%, part), end: (100%, part), stroke: _rule))
    }
  }
})

#let _strip(one, index, labels) = {
  let has = one.camera != none or one.seconds != none or one.picture != none or one.notes.len() > 0
  let grey = text.with(fill: _soft)
  grid(
    columns: (auto, 1fr, auto),
    column-gutter: 0.9em,
    if has or one.number != auto { strong[#_label(labels, "shot") #if one.number == auto { index } else { one.number }] } else { grey(_label(labels, "shot")) },
    if one.camera != none { one.camera } else if not has { grey(_label(labels, "camera")) },
    if one.seconds != none [#one.seconds #_label(labels, "seconds")] else if not has { grey(_label(labels, "length")) },
  )
}

/// The notes under a frame. A field without text becomes ruled lines to write on.
#let _notes(one, fields, lines, labels) = {
  let own = one.notes.keys().filter(key => key not in fields)
  for key in fields + own {
    let words = one.notes.at(key, default: none)
    let name = text(fill: _soft, size: 0.88em, _label(labels, key))
    if words != none {
      block(above: 0.7em, below: 0pt, [#name#h(0.6em)#words])
    } else {
      for row in range(lines) {
        block(above: 0pt, below: 0pt, height: 1.75em, width: 100%, align(bottom, grid(
          columns: (auto, 1fr),
          column-gutter: if row == 0 { 0.6em } else { 0pt },
          if row == 0 { name },
          align(bottom, line(length: 100%, stroke: _rule)),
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
/// - fields (array): the notes every shot has. Without text they become ruled lines.
/// - lines (int): ruled lines for a field without text.
/// - thirds (bool): thin lines for the rule of thirds.
/// - gutter (length): space between two frames.
/// - stroke (stroke): the line around a frame.
/// - labels (dictionary): your own words, for example `(shot: "Plano", action: "Acción")`.
#let board(
  title: none, ratio: 16 / 9, columns: 2, rows: auto, fields: ("action", "sound"), lines: 1, thirds: false,
  gutter: 1.6em, stroke: 0.6pt + luma(60), labels: (:), ..shots,
) = layout(size => {
  let shots = shots.pos()
  let gap = measure(h(gutter)).width
  let wide = (size.width - gap * (columns - 1)) / columns
  let parts = if rows == auto { (shots,) } else { shots.chunks(columns * rows) }
  for (page, part) in parts.enumerate() {
    let first = if page == 0 { 0 } else { page * columns * rows }
    let head = if title != none or parts.len() > 1 {
      block(below: 1.1em, width: 100%, grid(columns: (1fr, auto), text(size: 1.35em, strong(title)), if parts.len() > 1 { text(fill: _soft)[#(page + 1) / #parts.len()] }))
    }
    let cells = part.enumerate().map(((at, one)) => (strip: _strip(one, first + at + 1, labels), notes: _notes(one, fields, lines, labels), one: one))
    let width = wide
    if rows != auto {
      let tall(body) = measure(width: wide, body).height
      let words = calc.max(0pt, ..cells.map(cell => tall(cell.strip) + tall(cell.notes)))
      let free = size.height - tall(head) - 2em.to-absolute()
      width = calc.min(wide, ratio * calc.max(1cm, free / rows - words - 2.1em.to-absolute()))
    }
    if page > 0 { colbreak() }
    head
    grid(
      columns: (1fr,) * columns, column-gutter: gutter, row-gutter: 1.5em,
      ..cells.map(cell => block(breakable: false, width: 100%, {
        block(below: 0.45em, cell.strip)
        block(above: 0pt, below: 0.2em, _frame(cell.one, width, width / ratio, stroke, thirds))
        cell.notes
      })),
    )
  }
})

/// A page to draw on: empty frames and ruled lines. It takes the same settings as `board`.
#let empty-board(columns: 2, rows: 3, lines: 2, ..settings) = board(
  columns: columns, rows: rows, lines: lines, ..settings, ..range(columns * rows).map(_ => shot()),
)

/// The same shots as a table with start times, for the day of the shoot.
#let shot-list(labels: (:), ..shots) = {
  let shots = shots.pos()
  let own = shots.map(one => one.notes.keys()).flatten().dedup()
  let name = key => text(fill: _soft, size: 0.88em, _label(labels, key))
  let start = 0
  let rows = ()
  for (at, one) in shots.enumerate() {
    rows += (
      strong[#if one.number == auto { at + 1 } else { one.number }],
      _clock(start),
      if one.seconds != none [#one.seconds #_label(labels, "seconds")],
      one.camera,
      ..own.map(key => one.notes.at(key, default: none)),
    )
    if one.seconds != none { start += one.seconds }
  }
  table(
    columns: (auto, auto, auto, 1fr) + own.map(key => if key == "action" { 2fr } else { 1fr }),
    stroke: (x, y) => (bottom: _rule), inset: (x: 0.5em, y: 0.6em), align: left,
    table.header(..("shot", "start", "length", "camera", ..own).map(name)),
    ..rows,
  )
  align(right, text(fill: _soft)[#_label(labels, "total"): #_clock(start)])
}
