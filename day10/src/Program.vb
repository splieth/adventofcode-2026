Imports System.IO

Module Program
    Sub Main(args As String())
        Dim regions = Parse(File.ReadAllText(If(args.FirstOrDefault(), "input.txt")))
        Console.WriteLine("Part 1: " & If(HarvestCode(regions)?.ToString(), "some robot stays out in the cold"))
    End Sub
End Module
