import org.apache.spark.sql.Dataset

class MainboardSuite extends munit.FunSuite {
  private lazy val spark = Mainboard.session()

  override def afterAll(): Unit = spark.stop()

  private def deduced(board: String*): Dataset[Cell] = {
    import spark.implicits._
    Mainboard.deduce(Mainboard.parse(board.toDS()))
  }

  private def repaired(board: String*): Dataset[Cell] = {
    import spark.implicits._
    Mainboard.deduce(Mainboard.parse(board.toDS()), Mainboard.chainWalls)
  }

  private val firstExample = Seq("...#..", "......", "F...F.", "L..7..", "......", "...#..")

  test("first example deduces the walkthrough board") {
    // given
    val board = firstExample

    // when
    val cells = deduced(board: _*).collect().toSeq

    // then
    assertEquals(Mainboard.render(cells), "F-7#F7\nL.....\nF..JF.\nL..7..\nF.....\nL-J#LJ")
  }

  test("first example print time") {
    // given
    val board = firstExample

    // when
    val time = Mainboard.printTime(deduced(board: _*))

    // then
    assertEquals(time, 290521L)
  }

  test("undamaged ring print time") {
    // given
    val board = Seq("F-7", "|#|", "L-J")

    // when
    val time = Mainboard.printTime(deduced(board: _*))

    // then
    assertEquals(time, 50104L)
  }

  test("larger example") {
    // given
    val board = Seq(
      "..........", ".|.F..|...", "..|....-..", "...L.F-..J", "L...#...-.",
      ".....-...|", "..7#L..|..", "|.........", "..||..-.-.", ".........."
    )

    // when
    val cells = deduced(board: _*)

    // then
    assertEquals(Mainboard.render(cells.collect().toSeq), Seq(
      "F7F-.....7", "|||F..|L..", "..||FJL-..", "...LJF-..J", "L..7#L..-7",
      "F..JF-.F7|", "|F7#L..|||", "|||F...JLJ", "||||..---7", "LJLJL----J"
    ).mkString("\n"))
    assertEquals(Mainboard.printTime(cells), 1853455L)
  }

  test("a damaged corner with edges to the north and west must be F") {
    // given
    val corner = Cell(0, 0, Traces.damaged)

    // when
    val narrowed = corner.narrow(Seq(Message(0, 0, "E", Traces.damaged), Message(0, 0, "S", Traces.damaged)))

    // then
    assertEquals(narrowed.candidates, "F")
  }

  test("a known trace never changes") {
    // given
    val trace = Cell(3, 3, "J")

    // when
    val narrowed = trace.narrow(Seq.empty)

    // then
    assertEquals(narrowed, trace)
  }

  test("first example repairs into a single loop") {
    // given
    val board = firstExample

    // when
    val cells = repaired(board: _*)

    // then
    assertEquals(Mainboard.render(cells.collect().toSeq), "F-7#F7\nL7|FJ|\nFJLJFJ\nL7F7L7\nFJ|L7|\nL-J#LJ")
    assertEquals(Mainboard.printTime(cells), 662985L)
  }

  test("larger example repairs into a single loop") {
    // given
    val board = Seq(
      "..........", ".|.F..|...", "..|....-..", "...L.F-..J", "L...#...-.",
      ".....-...|", "..7#L..|..", "|.........", "..||..-.-.", ".........."
    )

    // when
    val cells = repaired(board: _*)

    // then
    assertEquals(Mainboard.render(cells.collect().toSeq), Seq(
      "F7F-7F7F-7", "|||FJ||L7|", "||||FJL-J|", "|LJLJF---J", "L--7#L---7",
      "F--JF-7F7|", "|F7#L7||||", "|||F7|LJLJ", "|||||L---7", "LJLJL----J"
    ).mkString("\n"))
    assertEquals(Mainboard.printTime(cells), 2663193L)
  }

  test("chain ends next to each other get a wall") {
    // given
    val cells = Seq(Cell(0, 0, "F"), Cell(0, 1, "7"), Cell(1, 0, "|L"), Cell(1, 1, "|J"), Cell(2, 0, Traces.damaged))

    // when
    val walls = Loops.walls(cells)

    // then
    assertEquals(walls.toSet, Set(Message(1, 0, "E", Traces.wall), Message(1, 1, "W", Traces.wall)))
  }

  test("a closed loop over every cell gets no wall") {
    // given
    val cells = Seq(Cell(0, 0, "F"), Cell(0, 1, "7"), Cell(1, 0, "|L"), Cell(1, 1, "|J"))

    // when
    val walls = Loops.walls(cells)

    // then
    assertEquals(walls, Seq.empty)
  }

  test("two linked cells are not walled off from each other") {
    // given
    val cells = Seq(Cell(1, 1, "-F"), Cell(1, 2, "7J")) ++
      Seq((0, 1), (0, 2), (2, 1), (2, 2)).map { case (r, c) => Cell(r, c, Traces.damaged) }

    // when
    val walls = Loops.walls(cells)

    // then
    assertEquals(walls, Seq.empty)
  }
}
