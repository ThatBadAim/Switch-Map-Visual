using System;
using System.IO;
using SwitchVisualMap.Services;

class Program
{
    static void Main()
    {
        string content = File.ReadAllText("status_output_debug.txt");
        var parser = new DellPortParser();
        var ports = parser.ParseStatus(content);
        Console.WriteLine($"Parsed {ports.Count} ports.");
        foreach (var port in ports)
        {
            Console.WriteLine($"Port: {port.PortName}, Status: {port.Status}, Speed: {port.Speed}");
        }
    }
}
