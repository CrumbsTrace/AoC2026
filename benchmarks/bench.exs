Benchee.run(
  %{
    # "Day01" => fn -> Aoc2026.Day01.run("inputs/day01.txt") end,
    # "Day02" => fn -> Aoc2026.Day02.run("inputs/day02.txt") end,
    # "Day03" => fn -> Aoc2026.Day03.run("inputs/day03.txt") end,
    # "Day04" => fn -> Aoc2026.Day04.run("inputs/day04.txt") end,
    # "Day05" => fn -> Aoc2026.Day05.run("inputs/day05.txt") end,
    "Day06" => fn -> Aoc2026.Day06.run("inputs/day06.txt") end,
    # "Day07" => fn -> Aoc2026.Day07.run("inputs/day07.txt") end,
    # "Day08" => fn -> Aoc2026.Day08.run("inputs/day08.txt") end,
    # "Day09" => fn -> Aoc2026.Day09.run("inputs/day09.txt") end,
    # "Day10" => fn -> Aoc2026.Day10.run("inputs/day10.txt") end,
    # "Day11" => fn -> Aoc2026.Day11.run("inputs/day11.txt") end,
    # "Day12" => fn -> Aoc2026.Day12.run("inputs/day12.txt") end,
  }, memory_time: 2, exclude_outliers: true)

# Benchee.run(
#   %{
#     "All days" => fn ->
#       Aoc2026.Day01.run("inputs/day01.txt")
#       Aoc2026.Day02.run("inputs/day02.txt")
#       Aoc2026.Day03.run("inputs/day03.txt")
#       Aoc2026.Day04.run("inputs/day04.txt")
#       Aoc2026.Day05.run("inputs/day05.txt")
#       Aoc2026.Day06.run("inputs/day06.txt")
#       # Aoc2026.Day07.run("inputs/day07.txt")
#       # Aoc2026.Day08.run("inputs/day08.txt")
#       # Aoc2026.Day09.run("inputs/day09.txt")
#       # Aoc2026.Day10.run("inputs/day10.txt")
#       # Aoc2026.Day11.run("inputs/day11.txt")
#       # Aoc2026.Day12.run("inputs/day12.txt")
#     end,
#   }, warmup: 2, time: 20, memory_time: 1)
