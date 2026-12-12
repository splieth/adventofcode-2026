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
        Dim code = HarvestCode(regions)

        ' then
        Assert.Equal(48384L, code)
    End Sub
End Class
