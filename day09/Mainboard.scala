import org.apache.spark.sql.{Dataset, SparkSession}

object Mainboard {
  def session(): SparkSession =
    SparkSession.builder()
      .appName("peaceful-parlor")
      .master("local[*]")
      .config("spark.ui.enabled", "false")
      .config("spark.sql.shuffle.partitions", "8")
      .getOrCreate()

  def parse(lines: Dataset[String]): Dataset[Cell] = {
    import lines.sparkSession.implicits._
    lines.rdd.zipWithIndex().flatMap { case (line, row) =>
      line.zipWithIndex.collect { case (tile, col) if tile != '#' => Cell(row.toInt, col, Traces.candidates(tile)) }
    }.toDS()
  }

  type Walls = Dataset[Cell] => Dataset[Message]

  def noWalls: Walls = cells => {
    import cells.sparkSession.implicits._
    cells.sparkSession.emptyDataset[Message]
  }

  // Following a wire is the one thing Spark can't spread out, so the driver does it.
  def chainWalls: Walls = cells => {
    import cells.sparkSession.implicits._
    Loops.walls(cells.collect().toSeq).toDS()
  }

  def round(cells: Dataset[Cell], walls: Walls): Dataset[Cell] = {
    import cells.sparkSession.implicits._
    val messages = cells.flatMap(_.messages).union(walls(cells))
    cells.groupByKey(_.position)
      .cogroup(messages.groupByKey(m => (m.row, m.col))) { (_, cell, heard) =>
        cell.map(_.narrow(heard.toSeq))
      }
  }

  private def open(cells: Dataset[Cell]): Long = {
    import cells.sparkSession.implicits._
    cells.map(_.candidates.length.toLong).reduce(_ + _)
  }

  // Dataset.localCheckpoint keeps the size estimate, which cogroup squares every round.
  // Going through the RDD starts each round with a fresh one.
  private def checkpoint(cells: Dataset[Cell]): Dataset[Cell] = {
    import cells.sparkSession.implicits._
    cells.rdd.localCheckpoint().toDS()
  }

  def deduce(cells: Dataset[Cell], walls: Walls = noWalls): Dataset[Cell] =
    Iterator.iterate(cells)(c => checkpoint(round(c, walls)))
      .map(c => c -> open(c))
      .sliding(2)
      .collectFirst { case Seq((_, before), (settled, after)) if before == after => settled }
      .get

  def printTime(cells: Dataset[Cell]): Long = {
    import cells.sparkSession.implicits._
    cells.map(_.printTime).reduce(_ + _)
  }

  def render(cells: Seq[Cell]): String = {
    val byPosition = cells.map(c => (c.row, c.col) -> c).toMap
    (0 to cells.map(_.row).max).map { r =>
      (0 to cells.map(_.col).max).map { c =>
        byPosition.get((r, c)).fold('#')(_.known.getOrElse('.'))
      }.mkString
    }.mkString("\n")
  }

  def main(args: Array[String]): Unit = {
    val spark = session()
    try {
      val cells = checkpoint(parse(spark.read.textFile(args.headOption.getOrElse("input.txt"))))
      println(s"Part 1: ${printTime(deduce(cells))}")
      println(s"Part 2: ${printTime(deduce(cells, chainWalls))}")
    } finally spark.stop()
  }
}
