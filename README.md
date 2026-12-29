# kuleshov-storyboard

Write each shot of a film once. This package draws the storyboard from it, the shot list with start times, and empty
pages to sketch on.

![A storyboard page with six drawn frames about a paper boat, and the shot list with start times below](docs/pages.png)

```typ no-run
#import "@preview/kuleshov-storyboard:0.1.0": board, empty-board, shot, shot-list

#let film = (
  shot(
    picture: image("street.jpg"),
    camera: "Wide shot",
    seconds: 5,
    sound: [Rain on roofs],
  )[Rain falls on an empty street. One window is lit.],
  shot(camera: "Close-up", seconds: 3)[The drain. The boat tips over the edge.],
)

#board(title: [The paper boat], ..film)
#shot-list(..film)
```

To start from a finished example, use the template: `typst init @preview/kuleshov-storyboard`.

## A shot

`shot(…)[what happens]` takes these settings. All of them can be left out.

| Setting | What it is |
|---|---|
| `picture` | an image or any drawing. An image fills the frame and is cropped to it. |
| `camera` | distance and movement, for example `"Low angle, tracking"` |
| `seconds` | how long the shot stays on screen |
| `number` | a number of your own, for example `"12A"`. Without it the shots are counted. |
| `sound` | the sound |
| any other name | becomes a field of its own: `light: [Low sun]` prints "Light" and the text |

## A storyboard

`board(..shots)` puts the frames in columns, with the notes below. A field without text becomes ruled lines, so you can
print a half-filled board and finish it by hand.

| Setting | Default | What it does |
|---|---|---|
| `title` | none | printed above the frames |
| `ratio` | `16 / 9` | width divided by height: `9 / 16` for a phone, `2.39` for a wide screen |
| `columns` | `2` | frames side by side |
| `rows` | `auto` | with a number, the frames shrink until that many rows fit on a page. Without one, a frame is never higher than the page. |
| `fields` | `("action", "sound")` | the notes every shot has |
| `lines` | `1` | ruled lines for a field without text |
| `thirds` | `false` | thin lines for the rule of thirds |
| `gutter` | `1.6em` | space between two columns |
| `stroke` | a thin dark line | the line around a frame |
| `labels` | English | your own words: `(shot: "Plano", action: "Acción", sound: "Sonido")` |

`empty-board(columns: 4, rows: 2, ratio: 9 / 16)` is a page of empty frames. It takes the same settings, but `rows` has to
be a number.

## A shot list

`shot-list(..shots)` prints the same shots as a table with start times and the running time. `total-seconds(..shots)`
gives the running time as a number.

## The name

Around 1920 the film teacher Lev Kuleshov cut the same face next to different pictures, and the audience saw a different
feeling in it each time. The order of the shots makes the meaning. A storyboard is that order on paper.

## Licence

The code is under the MIT licence. Everything in the template, drawings included, is under MIT-0: change it and use it
without naming anybody. Written with AI assistance and tested with Typst 0.13, 0.14 and 0.15.
