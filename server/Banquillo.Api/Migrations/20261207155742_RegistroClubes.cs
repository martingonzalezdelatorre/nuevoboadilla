using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Banquillo.Api.Migrations
{
    /// <inheritdoc />
    public partial class RegistroClubes : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_users_role",
                table: "users");

            migrationBuilder.AddColumn<DateTimeOffset>(
                name: "privacy_accepted_at",
                table: "clubs",
                type: "datetimeoffset(3)",
                precision: 3,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "status",
                table: "clubs",
                type: "nvarchar(20)",
                maxLength: 20,
                nullable: false,
                defaultValue: "active");

            migrationBuilder.AddCheckConstraint(
                name: "ck_users_role",
                table: "users",
                sql: "role IN (N'admin', N'club_admin', N'coordinator', N'trainer')");

            migrationBuilder.AddCheckConstraint(
                name: "ck_clubs_status",
                table: "clubs",
                sql: "status IN (N'pending', N'active')");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_users_role",
                table: "users");

            migrationBuilder.DropCheckConstraint(
                name: "ck_clubs_status",
                table: "clubs");

            migrationBuilder.DropColumn(
                name: "privacy_accepted_at",
                table: "clubs");

            migrationBuilder.DropColumn(
                name: "status",
                table: "clubs");

            migrationBuilder.AddCheckConstraint(
                name: "ck_users_role",
                table: "users",
                sql: "role IN (N'admin', N'coordinator', N'trainer')");
        }
    }
}
