#import "@preview/kuleshov-storyboard:0.1.0": board, empty-board, shot, shot-list

#set document(title: "The paper boat")
#set page(paper: "a4", margin: 1.6cm)
#set text(font: "Libertinus Serif", size: 9.5pt)

// Every shot stands here once. The storyboard and the shot list below both read this list.
#let film = (
  shot(picture: image("sketches/1-street.svg", alt: "An empty street in the rain. One window is lit."), camera: "Wide shot", seconds: 5, sound: [Rain on roofs])[Rain falls on an empty street. One window is lit.],
  shot(picture: image("sketches/2-window.svg", alt: "A paper boat on a window sill, rain behind the glass."), camera: "Medium shot", seconds: 4, sound: [Rain, muffled])[A paper boat stands on the window sill.],
  shot(picture: image("sketches/3-gutter.svg", alt: "The boat lies on the water beside the curb."), camera: "Medium shot, from above", seconds: 5, sound: [Water, a child laughs])[Outside, the boat is set on the water by the curb.],
  shot(picture: image("sketches/4-race.svg", alt: "The boat races along the street, seen from low down."), camera: "Low angle, tracking", seconds: 6, sound: [Fast strings begin])[The boat races along the street.],
  shot(picture: image("sketches/5-drain.svg", alt: "The boat tips over the edge of a drain."), camera: "Close-up", seconds: 3, sound: [Strings stop])[The drain. The boat tips over the edge.],
  shot(picture: image("sketches/6-river.svg", alt: "A wide, calm river in the sun with the small boat on it."), camera: "Very wide shot", seconds: 8, sound: [Birds])[A calm river in the sun. The boat floats into the picture.],
)

#board(title: [The paper boat], columns: 2, rows: 3, ..film)

#v(1fr)
#shot-list(..film)

// A page to draw on. Try `ratio: 9 / 16, columns: 4, rows: 2` for a vertical video.
#pagebreak()
#empty-board(title: [Title], rows: 3)
