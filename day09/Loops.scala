object Loops {
  /** Walls between the two ends of every chain that would close too early. */
  def walls(cells: Seq[Cell]): Seq[Message] = {
    val byPosition = cells.map(c => c.position -> c).toMap
    val links: Map[(Int, Int), Seq[(Int, Int)]] = cells.map { c =>
      c.position -> Traces.sides.keys.toSeq.filter { side =>
        byPosition.get(c.neighbour(side)).exists(n => c.certainly(side) || n.certainly(Traces.opposite(side)))
      }.map(c.neighbour)
    }.toMap

    @annotation.tailrec
    def walk(previous: (Int, Int), current: (Int, Int), length: Int): ((Int, Int), Int) =
      links(current).filterNot(_ == previous) match {
        case Seq(next) => walk(current, next, length + 1)
        case _ => (current, length)
      }

    val chainEnds = links.collect { case (end, Seq(next)) => end -> walk(end, next, 2) }
    for {
      (start, (end, length)) <- chainEnds.toSeq
      if length > 2 && length < cells.size
      side <- Traces.sides.keys
      if byPosition(start).neighbour(side) == end
    } yield Message(start._1, start._2, side, Traces.wall)
  }
}
