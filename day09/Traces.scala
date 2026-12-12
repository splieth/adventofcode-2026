object Traces {
  val sides: Map[String, (Int, Int)] = Map("N" -> (-1, 0), "E" -> (0, 1), "S" -> (1, 0), "W" -> (0, -1))
  val opposite: Map[String, String] = Map("N" -> "S", "S" -> "N", "E" -> "W", "W" -> "E")

  // Edges, obstructions and walls count as '#', a shape that connects to nothing.
  val connections: Map[Char, String] =
    Map('|' -> "NS", '-' -> "EW", 'F' -> "SE", '7' -> "SW", 'L' -> "NE", 'J' -> "NW", '#' -> "")
  val printTimes: Map[Char, Long] = Map('|' -> 2L, '-' -> 3L, 'F' -> 5L, '7' -> 7L, 'L' -> 11L, 'J' -> 13L)
  val damaged = "|-F7LJ"
  val wall = "#"

  def candidates(tile: Char): String = if (tile == '.') damaged else tile.toString

  def connects(shape: Char, side: String): Boolean = connections(shape).contains(side)

  def fits(shape: Char, heard: Seq[Message]): Boolean =
    sides.keys.forall { side =>
      val neighbours = heard.filter(_.from == side).map(_.candidates)
      (if (neighbours.isEmpty) Seq(wall) else neighbours).forall {
        _.exists(n => connects(n, opposite(side)) == connects(shape, side))
      }
    }
}

case class Message(row: Int, col: Int, from: String, candidates: String)

case class Cell(row: Int, col: Int, candidates: String) {
  def position: (Int, Int) = (row, col)

  def known: Option[Char] = if (candidates.length == 1) candidates.headOption else None

  def certainly(side: String): Boolean = candidates.forall(Traces.connects(_, side))

  def neighbour(side: String): (Int, Int) = {
    val (dRow, dCol) = Traces.sides(side)
    (row + dRow, col + dCol)
  }

  def messages: Seq[Message] = Traces.sides.keys.toSeq.map { side =>
    val (r, c) = neighbour(side)
    Message(r, c, Traces.opposite(side), candidates)
  }

  def narrow(heard: Seq[Message]): Cell =
    if (known.isDefined) this else copy(candidates = candidates.filter(Traces.fits(_, heard)))

  def printTime: Long = known.fold(0L)(Traces.printTimes(_) * (1L + row + 1000L * col))
}
