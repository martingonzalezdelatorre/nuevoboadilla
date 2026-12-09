using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Banquillo.Api.Migrations
{
    /// <inheritdoc />
    public partial class Categorias : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "categories",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uniqueidentifier", nullable: false, defaultValueSql: "NEWID()"),
                    name = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
                    football = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_categories", x => x.id);
                    table.UniqueConstraint("uq_categories_name", x => x.name);
                    table.CheckConstraint("ck_categories_football", "football IN (7, 11)");
                });

            migrationBuilder.InsertData(
                table: "categories",
                columns: new[] { "id", "football", "name" },
                values: new object[,]
                {
                    { new Guid("c0000000-0000-0000-0000-000000000001"), 7, "Chupetín" },
                    { new Guid("c0000000-0000-0000-0000-000000000002"), 7, "Prebenjamín" },
                    { new Guid("c0000000-0000-0000-0000-000000000003"), 7, "Benjamín" },
                    { new Guid("c0000000-0000-0000-0000-000000000004"), 7, "Alevín" },
                    { new Guid("c0000000-0000-0000-0000-000000000005"), 11, "Infantil" },
                    { new Guid("c0000000-0000-0000-0000-000000000006"), 11, "Cadete" },
                    { new Guid("c0000000-0000-0000-0000-000000000007"), 11, "Juvenil" }
                });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "categories");
        }
    }
}
