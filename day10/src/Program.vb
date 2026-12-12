Imports System.IO

Module Program
    Sub Main(args As String())
        Dim regions = Parse(File.ReadAllText(If(args.FirstOrDefault(), "input.txt")))
        Console.WriteLine("Part 1: " & Describe(HarvestCode(regions, AddressOf FewestInstructions)))
        Console.WriteLine("Part 2: " & Describe(HarvestCode(regions, AddressOf FewestBroadcasts)))
    End Sub

    Private Function Describe(code As Long?) As String
        Return If(code?.ToString(), "some robot stays out in the cold")
    End Function
End Module
