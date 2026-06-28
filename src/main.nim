import std/[times, strutils, monotimes]
import raylib as rl
import board
import render

const
  MinStepMs = 20
  MaxStepMs = 1000
  DefaultStepMs = 120

var
  grid = Board()
  generation = 0
  stepMs = DefaultStepMs
  paused = false
  lastStep = getMonoTime()
  needStep = false
  running = true

proc scheduleStep() =
  needStep = true
  lastStep = getMonoTime()

proc doStep() =
  grid.step()
  inc generation
  needStep = false
  lastStep = getMonoTime()

proc reset(newSeed = true) =
  grid.clear()
  generation = 0
  if newSeed:
    grid.randomize(0.28)
  lastStep = getMonoTime()

proc init() =
  rl.InitWindow(ScreenW.cint, ScreenH.cint, "nimcell - Conway's Game of Life")
  rl.SetTargetFPS(60)
  reset()

proc handleInput() =
  let mouse = rl.GetMousePosition()
  let (cx, cy) = screenToCell(mouse.x.int, mouse.y.int)

  if rl.IsMouseButtonPressed(rl.MOUSE_LEFT_BUTTON) and cx >= 0:
    grid.toggleCell(cx, cy)

  if rl.IsKeyPressed(rl.KEY_SPACE):
    paused = not paused
  if rl.IsKeyPressed(rl.KEY_N):
    doStep()
  if rl.IsKeyPressed(rl.KEY_R):
    reset(newSeed = true)
  if rl.IsKeyPressed(rl.KEY_C):
    grid.clear()
    generation = 0
  # '+' = 43 (faster), '-' = 45 (slower)
  if rl.IsKeyPressed(43) or rl.IsKeyPressed(61):
    stepMs = max(MinStepMs, stepMs - 20)
  if rl.IsKeyPressed(45):
    stepMs = min(MaxStepMs, stepMs + 20)
  if rl.IsKeyPressed(rl.KEY_ESCAPE):
    running = false

proc tick() =
  if not paused and not needStep:
    let now = getMonoTime()
    if (now - lastStep).inMilliseconds >= stepMs:
      doStep()

proc draw() =
  rl.BeginDrawing()
  drawBoard(grid)
  drawHud(generation, grid.aliveCount(), paused, stepMs)
  rl.EndDrawing()

init()
while running and not rl.WindowShouldClose():
  handleInput()
  tick()
  draw()
rl.CloseWindow()
