Imports System.IO
Imports IcyExpanse
Imports Xunit

Public Class HarvestTests
    Private ReadOnly example As String = File.ReadAllText("example.txt")

    <Fact>
    Public Sub SplitsRegionsOnBlankLines()
        ' given
        Dim text = example

        ' when
        Dim regions = Parse(text)

        ' then
        Assert.Equal({3, 4, 3}, regions.Select(Function(r) r.Robots.Count))
    End Sub

    <Fact>
    Public Sub WalksAroundCrystals()
        ' given
        Dim region = Parse("#####" & vbLf & "#@#S#" & vbLf & "#...#" & vbLf & "#####").Single()

        ' when
        Dim steps = Distances(region.Open, region.Robots.Single())

        ' then
        Assert.Equal(4, steps(region.Shelters.Single()))
    End Sub

    <Fact>
    Public Sub SolvesEachExampleRegion()
        ' given
        Dim regions = Parse(example)

        ' when
        Dim fewest = regions.Select(AddressOf FewestInstructions)

        ' then
        Assert.Equal(New Integer?() {28, 36, 48}, fewest)
    End Sub

    <Fact>
    Public Sub LeavesTheFartherShelterEmpty()
        ' given
        Dim region = Parse("#######" & vbLf & "#S@..S#" & vbLf & "#######").Single()

        ' when
        Dim fewest = FewestInstructions(region)

        ' then
        Assert.Equal(1, fewest)
    End Sub

    <Fact>
    Public Sub GivesUpWhenAShelterIsWalledOff()
        ' given
        Dim region = Parse("#####" & vbLf & "#@#S#" & vbLf & "#####").Single()

        ' when
        Dim fewest = FewestInstructions(region)

        ' then
        Assert.Null(fewest)
    End Sub

    <Fact>
    Public Sub GivesUpWithMoreRobotsThanShelters()
        ' given
        Dim region = Parse("#####" & vbLf & "#@@S#" & vbLf & "#####").Single()

        ' when
        Dim fewest = FewestInstructions(region)

        ' then
        Assert.Null(fewest)
    End Sub

    <Fact>
    Public Sub MultipliesTheExampleRegions()
        ' given
        Dim regions = Parse(example)

        ' when
        Dim code = HarvestCode(regions, AddressOf FewestInstructions)

        ' then
        Assert.Equal(48384L, code)
    End Sub
    <Fact>
    Public Sub BroadcastsToEachExampleRegion()
        ' given
        Dim regions = Parse(example)

        ' when
        Dim fewest = regions.Select(AddressOf FewestBroadcasts)

        ' then
        Assert.Equal(New Integer?() {21, 16, 34}, fewest)
    End Sub

    <Fact>
    Public Sub MultipliesTheExampleBroadcasts()
        ' given
        Dim regions = Parse(example)

        ' when
        Dim code = HarvestCode(regions, AddressOf FewestBroadcasts)

        ' then
        Assert.Equal(11424L, code)
    End Sub

    <Fact>
    Public Sub RobotsAgainstAWallWaitForTheOthers()
        ' given
        Dim region = Parse("#########" & vbLf & "#@.S#@..#" & vbLf & "#####..S#" & vbLf & "#########").Single()

        ' when
        Dim fewest = FewestBroadcasts(region)

        ' then
        Assert.Equal(3, fewest)
    End Sub

    <Fact>
    Public Sub GivesUpWhenTheRobotsCanNeverLineUp()
        ' given
        Dim region = Parse("#########" & vbLf & "#S.@#@.S#" & vbLf & "#########").Single()

        ' when
        Dim fewest = FewestBroadcasts(region)

        ' then
        Assert.Null(fewest)
    End Sub

    <Fact>
    Public Sub RefusesRobotsThatShareAMaze()
        ' given
        Dim region = Parse("######" & vbLf & "#@@SS#" & vbLf & "######").Single()

        ' when
        Dim broadcasting = Sub() FewestBroadcasts(region)

        ' then
        Assert.Throws(Of NotSupportedException)(broadcasting)
    End Sub
End Class
