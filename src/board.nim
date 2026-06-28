import std/[random, strformat]

const
  GridSize* = 50
  TotalCells* = GridSize * GridSize

type
  Board* = object
    cells: array[TotalCells, bool]

proc indexOf(x, y: int): int {.inline.} =
  ((y mod GridSize) + GridSize) mod GridSize * GridSize +
    ((x mod GridSize) + GridSize) mod GridSize

proc rawIndex(x, y: int): int {.inline.} =
  y * GridSize + x

proc getAlive*(b: Board; x, y: int): bool {.inline.} =
  b.cells[indexOf(x, y)]

proc setCell*(b: var Board; x, y: int; alive: bool) {.inline.} =
  b.cells[rawIndex(x, y)] = alive

proc toggleCell*(b: var Board; x, y: int) {.inline.} =
  let i = rawIndex(x, y)
  b.cells[i] = not b.cells[i]

proc countNeighbors(b: Board; x, y: int): int =
  result = 0
  for dy in -1 .. 1:
    for dx in -1 .. 1:
      if dx == 0 and dy == 0: continue
      if b.getAlive(x + dx, y + dy): inc result

proc step*(b: var Board) =
  var next: array[TotalCells, bool]
  for y in 0 ..< GridSize:
    for x in 0 ..< GridSize:
      let n = b.countNeighbors(x, y)
      let i = rawIndex(x, y)
      let alive = b.cells[i]
      next[i] = if alive: n == 2 or n == 3 else: n == 3
  b.cells = next

proc clear*(b: var Board) =
  for i in 0 ..< TotalCells:
    b.cells[i] = false

proc randomize*(b: var Board; density = 0.25) =
  for i in 0 ..< TotalCells:
    b.cells[i] = rand(1.0) < density

proc seedGlider*(b: var Board; ox, oy: int) =
  b.setCell(ox + 1, oy, true)
  b.setCell(ox + 2, oy + 1, true)
  b.setCell(ox, oy + 2, true)
  b.setCell(ox + 1, oy + 2, true)
  b.setCell(ox + 2, oy + 2, true)

proc aliveCount*(b: Board): int =
  for c in b.cells:
    if c: inc result

when isMainModule:
  var b = Board()
  b.randomize(0.3)
  echo &"initial alive: {b.aliveCount()}"
  for gen in 1 .. 5:
    b.step()
    echo &"gen {gen}: {b.aliveCount()} alive"
