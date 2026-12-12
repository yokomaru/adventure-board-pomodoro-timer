require 'adventure_board'
GC.start

SIZE = 16
POMODORO_SETS = 1
POMODORO_TIME = 25 * 1000
BREAK_TIME = 5 * 1000

POMODORO_INTERVAL = POMODORO_TIME / (SIZE * SIZE)
BREAK_INTERVAL = BREAK_TIME / (SIZE * SIZE)

matrix = AdventureBoard.matrix
buttons = AdventureBoard.buttons
speaker = AdventureBoard.speaker

matrix.clear
matrix.show
speaker.reset

def start_timer(matrix, speaker, buttons)
  POMODORO_SETS.times do |set|
    matrix.clear_drawing
    matrix.pen = 0xC0
    matrix.draw_text((set + 1).to_s, 4, 0)
    matrix.blit
    matrix.show

    sleep_ms 5000

    matrix.clear
    matrix.show

    speaker.play_mml("@0 v8 t180 o5 l32 c g")

    SIZE.times do |i|
      SIZE.times do |j|
        return if buttons.pressed?(:b)

        sleep_ms POMODORO_INTERVAL
        matrix.set(j + 1, SIZE - i, 0xC0)
        matrix.show
      end
    end

    speaker.play_mml("@1 v10 t100 o5 l8 c")

    SIZE.times do |i|
      SIZE.times do |j|
        return if buttons.pressed?(:b)

        sleep_ms BREAK_INTERVAL
        matrix.set(SIZE - j, i + 1, 0)
        matrix.show
      end
    end
  end

  speaker.play_mml("@1 v10 t120 o5 c8 e8 g8 >c2")
end

while true
  buttons.each_press do |name|
    if name == :a
      start_timer(matrix, speaker, buttons)
      matrix.clear
      matrix.show
    end
  end

  sleep_ms 30
end
