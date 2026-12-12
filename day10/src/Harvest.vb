Imports System.Numerics
Imports Pos = System.ValueTuple(Of Integer, Integer)

Public Class Region
    Public ReadOnly Property Open As New HashSet(Of Pos)
    Public ReadOnly Property Robots As New List(Of Pos)
    Public ReadOnly Property Shelters As New List(Of Pos)
End Class

Public Module Harvest

    Public Function Parse(text As String) As List(Of Region)
        Return text.Replace(vbCr, "") _
                   .Split(vbLf & vbLf, StringSplitOptions.RemoveEmptyEntries Or StringSplitOptions.TrimEntries) _
                   .Select(AddressOf ParseRegion) _
                   .ToList()
    End Function

    Private Function ParseRegion(block As String) As Region
        Dim region As New Region()
        For Each line In block.Split(vbLf).Select(Function(tiles, row) (tiles, row))
            For col = 0 To line.tiles.Length - 1
                Dim p As Pos = (line.row, col)
                Select Case line.tiles(col)
                    Case "#"c : Continue For
                    Case "@"c : region.Robots.Add(p)
                    Case "S"c : region.Shelters.Add(p)
                End Select
                region.Open.Add(p)
            Next
        Next
        Return region
    End Function

    Public Function Distances(open As HashSet(Of Pos), start As Pos) As Dictionary(Of Pos, Integer)
        Dim steps As New Dictionary(Of Pos, Integer) From {{start, 0}}
        Dim queue As New Queue(Of Pos)({start})
        While queue.Count > 0
            Dim here = queue.Dequeue()
            For Each neighbour In Neighbours(here)
                If open.Contains(neighbour) AndAlso steps.TryAdd(neighbour, steps(here) + 1) Then queue.Enqueue(neighbour)
            Next
        End While
        Return steps
    End Function

    ' Up, down, left, right.
    Friend ReadOnly Directions As Pos() = {(-1, 0), (1, 0), (0, -1), (0, 1)}

    Friend Function Shift(p As Pos, direction As Pos) As Pos
        Return (p.Item1 + direction.Item1, p.Item2 + direction.Item2)
    End Function

    Private Function Neighbours(p As Pos) As IEnumerable(Of Pos)
        Return Directions.Select(Function(d) Shift(p, d))
    End Function

    ''' <summary>Nothing if some robot can't get a shelter of its own.</summary>
    Public Function FewestInstructions(region As Region) As Integer?
        Dim reach = region.Robots.Select(Function(robot) Distances(region.Open, robot)).ToList()
        Dim shelters = region.Shelters
        Dim robotsFor = Function(mask As Integer) BitOperations.PopCount(CUInt(mask))

        Dim stepsTo = Function(robot As Integer, shelter As Integer) As Integer?
                          Dim steps As Integer
                          If reach(robot).TryGetValue(shelters(shelter), steps) Then Return steps
                          Return Nothing
                      End Function

        ' best(mask): the first robotsFor(mask) robots fill exactly the shelters in mask.
        Dim masks = Enumerable.Range(0, 1 << shelters.Count)
        Dim best(masks.Count - 1) As Integer?
        best(0) = 0
        For Each mask In masks.Skip(1).Where(Function(m) robotsFor(m) <= reach.Count)
            best(mask) = Enumerable.Range(0, shelters.Count) _
                                   .Where(Function(s) (mask >> s And 1) = 1) _
                                   .Select(Function(s) best(mask Xor 1 << s) + stepsTo(robotsFor(mask) - 1, s)) _
                                   .Min()
        Next

        Return masks.Where(Function(m) robotsFor(m) = reach.Count).Select(Function(m) best(m)).Min()
    End Function

    Public Function HarvestCode(regions As IEnumerable(Of Region), fewest As Func(Of Region, Integer?)) As Long?
        Return regions.Aggregate(CType(1L, Long?), Function(code, region) code * fewest(region))
    End Function

End Module
