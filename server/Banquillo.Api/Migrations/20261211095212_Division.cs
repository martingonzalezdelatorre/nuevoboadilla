using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Banquillo.Api.Migrations
{
    /// <inheritdoc />
    public partial class Division : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "division",
                table: "teams",
                type: "nvarchar(100)",
                maxLength: 100,
                nullable: false,
                defaultValue: "");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "division",
                table: "teams");
        }
    }
}
