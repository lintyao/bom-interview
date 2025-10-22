using Bom.Data;
using Microsoft.Data.SqlClient;
using System.Data;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// SMELL: Registering raw IDbConnection (no abstraction, tight coupling to SQL Server)
builder.Services.AddScoped<IDbConnection>(sp =>
    new SqlConnection(builder.Configuration.GetConnectionString("DefaultConnection")));

builder.Services.AddScoped<BomRepository>();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

// Legacy endpoints demonstrating anti-patterns

app.MapGet("/legacy/molds/{moldId}/parts/current", (int moldId, BomRepository repo) =>
{
    var parts = repo.GetCurrentParts(moldId);
    return Results.Ok(parts);
})
.WithName("GetCurrentParts")
.WithOpenApi();

app.MapPost("/legacy/release-orders/{id}/apply", (int id, BomRepository repo) =>
{
    repo.ApplyReleaseOrder(id);
    return Results.Ok(new { message = "Release order applied via stored procedure" });
})
.WithName("ApplyReleaseOrder")
.WithOpenApi();

app.MapPost("/legacy/spec/parse", (ParseSpecRequest request, BomRepository repo) =>
{
    var spec = repo.ParseSpec(request.Raw);
    return Results.Ok(spec);
})
.WithName("ParseSpec")
.WithOpenApi();

app.MapPost("/legacy/quick-bump", (QuickBumpRequest request, BomRepository repo) =>
{
    repo.QuickBumpVersion(request.MoldId, request.PartNo);
    return Results.Ok(new { message = "Version bumped without release order (AUDIT BYPASS!)" });
})
.WithName("QuickBumpVersion")
.WithOpenApi();

app.Run();

// Request models
record ParseSpecRequest(string Raw);
record QuickBumpRequest(int MoldId, string PartNo);
