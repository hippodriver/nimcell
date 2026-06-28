import raylib as rl
import board

const
  CellSize* = 12
  Margin = 16
  HudHeight = 40
  ScreenW* = GridSize * CellSize
  ScreenH* = ScreenW + HudHeight

  ColorAlive*: rl.Color = rl.Color(r: 0.cuchar, g: 228.cuchar, b: 48.cuchar, a: 255.cuchar)
  ColorDead*: rl.Color = rl.Color(r: 18.cuchar, g: 18.cuchar, b: 26.cuchar, a: 255.cuchar)
  ColorGrid*: rl.Color = rl.Color(r: 32.cuchar, g: 32.cuchar, b: 40.cuchar, a: 255.cuchar)
  ColorHud*: rl.Color = rl.Color(r: 12.cuchar, g: 12.cuchar, b: 18.cuchar, a: 255.cuchar)
  ColorHudText*: rl.Color = rl.Color(r: 200.cuchar, g: 200.cuchar, b: 200.cuchar, a: 255.cuchar)

proc drawBoard*(b: Board) =
  rl.ClearBackground(ColorDead)
  rl.DrawRectangle(0, 0, ScreenW.cint, HudHeight.cint, ColorHud)
  for y in 0 ..< GridSize:
    for x in 0 ..< GridSize:
      if b.getAlive(x, y):
        let px = (x * CellSize).cint
        let py = (y * CellSize + HudHeight).cint
        rl.DrawRectangle(px, py, CellSize.cint - 1, CellSize.cint - 1, ColorAlive)

proc drawHud*(generation: int; population: int; paused: bool; speed: int) =
  let status = if paused: "PAUSED" else: "RUNNING"
  let text = "Gen: " & $generation & "  Pop: " & $population &
             "  Speed: " & $speed & "ms  [" & status & "]"
  rl.DrawText(text.cstring, Margin.cint, 12.cint, 20.cint, ColorHudText)

  let help = "SPACE pause  N step  R randomize  C clear  +/- speed  CLICK toggle  ESC quit"
  let helpW = rl.MeasureText(help.cstring, 14.cint)
  rl.DrawText(help.cstring, (ScreenW - helpW - Margin).cint,
              (HudHeight - 16).cint, 14.cint, ColorHudText)

proc screenToCell*(mx, my: int): (int, int) =
  let x = mx div CellSize
  let y = (my - HudHeight) div CellSize
  if x < 0 or x >= GridSize or y < 0 or y >= GridSize:
    return (-1, -1)
  (x, y)
