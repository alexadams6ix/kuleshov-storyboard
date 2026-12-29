#import "@preview/kuleshov-storyboard:0.1.0": board, empty-board, shot, shot-list, total-seconds
#set page(paper: "a4", margin: 1.6cm)
#set text(size: 9pt)

// numbers of one's own, fields of one's own, other words, thirds, a drawing instead of an image
#let film = (
  shot(number: "12A", camera: [Primer plano], seconds: 2.5, picture: circle(radius: 1cm, fill: orange), luz: [Sol bajo])[#lorem(40)],
  shot(number: "12B")[Corto],
  shot(picture: rect(width: 100%, height: 100%, fill: blue.lighten(60%))),
  shot(),
)
#assert.eq(total-seconds(..film), 2.5)
#assert.eq(total-seconds(), 0)
#let words = (shot: "Plano", camera: "Cámara", length: "Duración", action: "Acción", sound: "Sonido", start: "Inicio", total: "Duración total")
#board(title: [Otras palabras], labels: words, thirds: true, columns: 3, ratio: 1, ..film)
#v(1cm)
#shot-list(labels: words, ..film)

// frames that follow the page: vertical, cinema, more shots than fit on one page
#pagebreak()
#empty-board(title: [9:16], ratio: 9 / 16, columns: 4, rows: 2)
#pagebreak()
#set page(flipped: true)
#board(title: [2.39:1 on two pages], ratio: 2.39, columns: 2, rows: 2, ..range(5).map(n => shot(seconds: 61)[Shot #n]))
#pagebreak()
// inside a narrow block
#block(width: 6cm, board(columns: 1, ratio: 4 / 3, fields: (), shot(camera: "Wide")[Only one])) 

// names in any script, empty fields, a table that runs from right to left
#pagebreak()
#board(shot(照明: [低], sound: "")[歩く], shot(éclair: [Doux], sound: [])[Rue])
#[
  #set text(dir: rtl, lang: "ar")
  #shot-list(shot(إضاءة: [1], seconds: 5)[2])
]

// as many rows as asked for fit on a page, and a tall frame stays on it
#pagebreak()
#context [#metadata(here().page())<five>]
#board(title: [Five rows], rows: 5, ..range(10).map(_ => shot(sound: [Rain])[Rain falls.]))
#context [#metadata(here().page())<five>]
#context assert.eq(..query(<five>).map(mark => mark.value))
#pagebreak()
#context [#metadata(here().page())<tall>]
#board(columns: 1, ratio: 9 / 16, shot()[A phone video])
#context [#metadata(here().page())<tall>]
#context assert.eq(..query(<tall>).map(mark => mark.value))
