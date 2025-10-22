namespace Bom.Data;

public class MoldPartDto
{
    public int Id { get; set; }
    public int MoldId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string PartNo { get; set; } = string.Empty;
    public string RawSpec { get; set; } = string.Empty;
    public string Material { get; set; } = string.Empty;
    public string CustomerVersion { get; set; } = string.Empty;
    public int SystemVersion { get; set; }
    public int Quantity { get; set; }
    public bool IsDeleted { get; set; }

    // From MoldPartSpecs join
    public bool IsCylinder { get; set; }
    public string OrderedDimension { get; set; } = string.Empty;  // CSV string
}
