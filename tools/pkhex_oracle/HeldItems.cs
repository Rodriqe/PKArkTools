using System.Text.Json;
using PKHeX.Core;

/// Objetos que PKHeX deja llevar equipados en cada contexto (`ItemRestrictions.IsHeldItemAllowed`):
/// el legalizador de pkcore solo ofrece estos (el resto da «objeto no publicado»).
static class HeldItems
{
    public static int Run(string outPath)
    {
        var res = new SortedDictionary<string, int[]>();
        foreach (var ctx in new[] { EntityContext.Gen2, EntityContext.Gen3, EntityContext.Gen4, EntityContext.Gen5, EntityContext.Gen6,
                                    EntityContext.Gen7, EntityContext.Gen8, EntityContext.Gen8b, EntityContext.Gen9, EntityContext.Gen9a })
        {
            var ok = new List<int>();
            for (var i = 1; i < 3000; i++)
                if (ItemRestrictions.IsHeldItemAllowed(i, ctx)) ok.Add(i);
            res[ctx.ToString()] = [.. ok];
        }
        File.WriteAllText(outPath, JsonSerializer.Serialize(res));
        foreach (var kv in res) Console.WriteLine($"{kv.Key}: {kv.Value.Length}");
        return 0;
    }
}
