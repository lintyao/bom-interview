namespace Bom.Data;

public class ReleaseOrderDto
{
    public int Id { get; set; }
    public int MoldId { get; set; }
    public string ReleaseReason { get; set; } = string.Empty;
    public string ReleasedBy { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; }
}
