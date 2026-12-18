using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Banquillo.Api.Migrations
{
    /// <inheritdoc />
    public partial class CuerpoTecnico : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "team_staff",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uniqueidentifier", nullable: false, defaultValueSql: "NEWID()"),
                    club_id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    team_id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    name = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    role = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_team_staff", x => x.id);
                    table.CheckConstraint("ck_team_staff_role", "role IN (N'coach', N'assistant', N'delegate')");
                    table.ForeignKey(
                        name: "fk_team_staff_team",
                        columns: x => new { x.club_id, x.team_id },
                        principalTable: "teams",
                        principalColumns: new[] { "club_id", "id" },
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "ix_team_staff_team",
                table: "team_staff",
                columns: new[] { "club_id", "team_id" });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "team_staff");
        }
    }
}
