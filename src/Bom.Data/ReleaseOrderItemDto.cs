namespace Bom.Data;

public class ReleaseOrderItemDto
{
    public int Id { get; set; }
    public int ReleaseOrderId { get; set; }
    public string Action { get; set; } = string.Empty;  // Create | Update | Delete
    public int? TargetPartId { get; set; }
    public string? Name { get; set; }
    public string? PartNo { get; set; }
    public string? RawSpec { get; set; }
    public string? Material { get; set; }
    public string? CustomerVersion { get; set; }
    public int? Quantity { get; set; }
}
