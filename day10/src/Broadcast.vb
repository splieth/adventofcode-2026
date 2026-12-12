Imports Pos = System.ValueTuple(Of Integer, Integer)

''' <summary>One robot alone in its walled-off part of the region.</summary>
Public Class Maze
    Public ReadOnly Property Size As Integer
    Public ReadOnly Property Start As Integer
    Public ReadOnly Property IsShelter As Boolean()
    ''' <summary>Moves(direction)(cell): where the robot ends up after that instruction.</summary>
    Public ReadOnly Property Moves As Integer()()
    ''' <summary>Origins(direction)(cell): every cell that instruction moves onto this one.</summary>
    Public ReadOnly Property Origins As List(Of Integer)()()

    Public Sub New(region As Region, robot As Pos)
        Dim cells = Distances(region.Open, robot).Keys.ToList()
        If cells.Where(AddressOf region.Robots.Contains).Count() > 1 Then
            Throw New NotSupportedException("Robots sharing a maze could bump into each other.")
        End If
        Dim index = cells.Select(Function(p, i) (p, i)).ToDictionary(Function(x) x.p, Function(x) x.i)
        Dim target = Function(p As Pos, d As Pos)
                         Dim moved As Integer
                         Return If(index.TryGetValue(Shift(p, d), moved), moved, index(p))
                     End Function

        Size = cells.Count
        Start = index(robot)
        IsShelter = cells.Select(AddressOf region.Shelters.Contains).ToArray()
        Moves = Directions.Select(Function(d) cells.Select(Function(p) target(p, d)).ToArray()).ToArray()
        Origins = Moves.Select(Function(move)
                                   Dim origins = Enumerable.Range(0, Size).Select(Function(c) New List(Of Integer)).ToArray()
                                   For cell = 0 To Size - 1
                                       origins(move(cell)).Add(cell)
                                   Next
                                   Return origins
                               End Function).ToArray()
    End Sub

    Public Function Shelters() As IEnumerable(Of Integer)
        Return Enumerable.Range(0, Size).Where(Function(c) IsShelter(c))
    End Function
End Class

''' <summary>Exact broadcasts left for a few robots, from every combination of their positions.</summary>
Public Class PatternDatabase
    Private ReadOnly members As Integer()
    Private ReadOnly mazes As Maze()
    Private ReadOnly steps As Integer()

    Public Sub New(all As IList(Of Maze), members As Integer())
        Me.members = members
        mazes = members.Select(Function(i) all(i)).ToArray()
        steps = Enumerable.Repeat(-1, mazes.Aggregate(1, Function(n, m) n * m.Size)).ToArray()

        Dim queue As New Queue(Of Integer)
        For Each home In Combinations(mazes.Select(Function(m) m.Shelters()))
            steps(Encode(home)) = 0
            queue.Enqueue(Encode(home))
        Next
        While queue.Count > 0
            Dim key = queue.Dequeue()
            Dim here = Decode(key)
            For Each d In Enumerable.Range(0, Directions.Length)
                For Each before In Combinations(mazes.Select(Function(m, i) m.Origins(d)(here(i))))
                    Dim earlier = Encode(before)
                    If steps(earlier) < 0 Then
                        steps(earlier) = steps(key) + 1
                        queue.Enqueue(earlier)
                    End If
                Next
            Next
        End While
    End Sub

    ''' <summary>Nothing if these robots can never be in their shelters at the same time.</summary>
    Public Function Lookup(state As Integer()) As Integer?
        Dim found = steps(Encode(members.Select(Function(i) state(i))))
        If found < 0 Then Return Nothing
        Return found
    End Function

    Private Function Encode(cells As IEnumerable(Of Integer)) As Integer
        Return cells.Zip(mazes).Aggregate(0, Function(key, x) key * x.Second.Size + x.First)
    End Function

    Private Function Decode(key As Integer) As Integer()
        Dim cells(mazes.Length - 1) As Integer
        For i = mazes.Length - 1 To 0 Step -1
            cells(i) = key Mod mazes(i).Size
            key \= mazes(i).Size
        Next
        Return cells
    End Function

    Private Shared Function Combinations(choices As IEnumerable(Of IEnumerable(Of Integer))) As IEnumerable(Of Integer())
        Dim seed As IEnumerable(Of Integer()) = {Array.Empty(Of Integer)()}
        Return choices.Aggregate(seed, Function(prefixes, options) prefixes.SelectMany(Function(prefix) options.Select(Function(o) prefix.Append(o).ToArray())))
    End Function
End Class

Public Module Broadcast
    Private Const DatabaseSize = 3

    ''' <summary>A* over all robot positions at once, guided by the hardest few robots.</summary>
    Public Function FewestBroadcasts(region As Region) As Integer?
        Dim mazes = region.Robots.Select(Function(robot) New Maze(region, robot)).ToArray()
        Dim databases = Subsets(mazes.Length, Math.Min(DatabaseSize, mazes.Length)) _
                            .Select(Function(members) New PatternDatabase(mazes, members)) _
                            .ToList()
        Dim estimate = Function(state As Integer()) As Integer?
                           Dim guesses = databases.Select(Function(db) db.Lookup(state)).ToList()
                           Return If(guesses.All(Function(g) g.HasValue), guesses.Max(), Nothing)
                       End Function
        Dim key = Function(state As Integer()) state.Zip(mazes).Aggregate(0L, Function(k, x) k * x.Second.Size + x.First)

        Dim start = mazes.Select(Function(m) m.Start).ToArray()
        Dim spent As New Dictionary(Of Long, Integer) From {{key(start), 0}}
        Dim frontier As New PriorityQueue(Of Integer(), Integer)
        If estimate(start).HasValue Then frontier.Enqueue(start, estimate(start).Value)

        While frontier.Count > 0
            Dim here = frontier.Dequeue()
            Dim sofar = spent(key(here))
            If here.Select(Function(cell, i) mazes(i).IsShelter(cell)).All(Function(home) home) Then Return sofar
            For Each move In Enumerable.Range(0, Directions.Length)
                Dim there = here.Select(Function(cell, i) mazes(i).Moves(move)(cell)).ToArray()
                Dim left = estimate(there)
                Dim known As Integer
                If Not left.HasValue OrElse (spent.TryGetValue(key(there), known) AndAlso known <= sofar + 1) Then Continue For
                spent(key(there)) = sofar + 1
                frontier.Enqueue(there, sofar + 1 + left.Value)
            Next
        End While
        Return Nothing
    End Function

    Private Function Subsets(count As Integer, size As Integer) As IEnumerable(Of Integer())
        If size = 0 Then Return {Array.Empty(Of Integer)()}
        Return Enumerable.Range(0, count).SelectMany(
            Function(first) Subsets(count - first - 1, size - 1).Select(
                Function(rest) rest.Select(Function(r) r + first + 1).Prepend(first).ToArray()))
    End Function
End Module
