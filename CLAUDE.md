# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

NTwoStyle API is an ASP.NET Core 10 REST API for managing a clothing retail business. It handles product inventory, sales, pricing, client management, and user permissions. The architecture is built on:
- **Framework**: ASP.NET Core 10 with C#
- **Database**: SQL Server 2022
- **Primary Pattern**: Service-based architecture with Stored Procedures (SPs) as the core business logic layer
- **Authentication**: JWT-based token authentication
- **ORM**: Entity Framework Core 7 (minimal usage - primarily used for migrations and schema mapping)

## Key Architecture Patterns

### Stored Procedure-Driven Design
The API is fundamentally SP-driven. **All business logic lives in SQL Server Stored Procedures**, not C#:
- Single entry point SP: `SP_admin` handles most authenticated operations (delegates to other SPs based on parameters)
- Each domain (Products, Sales, Clients, etc.) has its own SP like `SP_Product`, `SP_Catalogo`
- SPs return JSON directly, making them self-contained business units
- Controllers are thin wrappers that receive DTOs, serialize them to JSON, pass to SPs via `ServiceData`, and return the SP response

### Core Flow: Request → DTO → ServiceData → SP → JSON → Response
1. Controller receives request with DTO
2. Controller calls `IServiceData.SPServices(payload, spName, process, extraParam, httpContext, typeSP)`
3. `ServiceData` extracts user ID from JWT, opens SQL connection, executes SP with JSON-serialized payload
4. SP executes business logic, returns JSON result with `error`, `message`, and `result` fields
5. Controller returns SP response directly to client

### Authentication & Authorization
- **Login**: `SP_IniciarSesion` SP authenticates credentials and returns user data
- **JWT Token**: Generated in `LoginController` with `uid` (user ID) claim
- **Protected Endpoints**: `[Authorize]` attribute requires valid JWT token
- **User Context**: `JWTHelper.GetUidFromJwtToken()` extracts user ID from Bearer token for audit trails and permission checks

### Database Schema
Tables are organized by prefix:
- `CT_*` = Catalog tables (Brand, Color, Size, ProductType, ProductMaterial, ProductStatus, ClientType, User, Role, Module)
- `Product` = Product inventory
- `Sale`, `SaleDetail` = Sales transactions
- `InventoryMovement`, `BT_InventoryMovement` = Inventory tracking with user audit
- `Client` = Customer management
- `ProductPrice` = Pricing tiers by client type
- `Log` = Audit trail for SP operations

### Entity Framework Integration
EF Core is used minimally—primarily for migrations and DbContext mapping:
- `ApplicationDbContext` in `Migraciones/ApplicationDbContext.cs` defines table mappings and relationships
- Foreign keys are explicitly configured (Product → Brand, Color, Material, Type, Size; Sale → Client; etc.)
- Migrations are tracked in `Migrations/` directory
- No LINQ queries—all queries are executed via SPs

## Project Structure

```
├── Controllers/
│   ├── Admin/
│   │   ├── ProductController.cs         # Handles product CRUD, image uploads, PDF exports
│   │   ├── SaleController.cs            # Sales and invoice operations
│   │   ├── InventoryMovement.cs         # Stock adjustments
│   │   ├── BrandController.cs           # Catalog (Brand, Color, Size, etc.)
│   │   ├── ClientController.cs          # Customer management
│   │   ├── UserController.cs            # User management
│   │   ├── LoginController.cs           # Authentication
│   │   └── [Other catalog controllers]
│   ├── BaseAdminController.cs           # Base class: [ApiController], route: api/admin/[controller]
│   └── BaseInventoryController.cs       # Base class: [ApiController], route: api/inventory/[controller]
├── Services/
│   ├── IServiceData.cs                  # Interface for SP execution
│   └── ServiceData.cs                   # Executes SPs: SP_admin (authenticated) and SP_IniciarSesion (login)
├── Dtos/Request/                        # 25+ DTOs for API payloads
│   ├── ProductDto.cs                    # Product CRUD payloads
│   ├── SaleDto.cs                       # Sale creation/updates
│   ├── ClientDto.cs                     # Client payloads
│   ├── LoginDto.cs                      # Credentials
│   ├── PaginaSearchDto.cs               # Pagination & search
│   └── [Others]
├── Migraciones/
│   └── ApplicationDbContext.cs          # EF Core context, table mappings, relationships
├── Migrations/                          # EF Core migration history
│   ├── 20250223020605_InitialCreate.cs
│   └── 20250223020712_AddStoredProceduresAndFunctions.cs
├── Extensions/
│   └── ApplicationServiceExtensions.cs  # CORS, JWT configuration
├── Helpers/
│   ├── JWT.cs                           # JWT configuration options
│   └── JWTHelper.cs                     # Token claim extraction
├── Reports/
│   ├── ReporteInventarioPdf.cs          # Inventory PDF generation (admin view)
│   ├── ReporteInventarioPdfCliente.cs   # Inventory PDF (client-facing)
│   ├── FacturaPdf.cs                    # Invoice PDF generation
│   └── [Other report generators]
├── Program.cs                           # Startup configuration
├── appsettings.json                     # Configuration (connection string, JWT key)
├── appsettings.Development.json         # Dev-specific overrides
├── APIProcedimientos.csproj             # Project file, dependencies
├── Dockerfile                           # Docker build image (multi-stage)
├── docker-compose.yml                   # Local dev: SQL Server + API + Nginx
├── sql-init/
│   └── NTwoStyleDB.sql                  # Database schema and SPs
└── uploads/                             # Product images, uploaded files
```

## Common Development Commands

### Build & Run
```bash
# Restore dependencies
dotnet restore

# Build the project (Debug)
dotnet build

# Build for release
dotnet build -c Release

# Run locally (requires SQL Server connection configured in appsettings.json)
dotnet run

# Watch mode (auto-rebuild on changes)
dotnet watch run
```

### Database Management
```bash
# Add a new migration (after changing ApplicationDbContext)
dotnet ef migrations add <MigrationName>

# Update database to latest migration
dotnet ef database update

# Drop and recreate database
dotnet ef database drop --force
dotnet ef database update

# Generate migration from existing schema (if needed)
dotnet ef migrations add <MigrationName> --force
```

### Docker Workflow
```bash
# Build Docker image
docker build -t ntwostyle-api .

# Run with docker-compose (SQL Server + API + Nginx)
docker-compose up -d

# Tear down all services
docker-compose down

# View logs
docker-compose logs -f api
```

### Testing & Debugging
- **No unit test project exists**—integration testing is done via API calls
- Use **Swagger UI** (http://localhost:5000/swagger) in development to test endpoints
- JWT tokens required for most endpoints—login first to obtain a token, then include `Authorization: Bearer <token>` header

## Critical Implementation Details

### Adding a New CRUD Endpoint
1. **Create DTO** in `Dtos/Request/` for the payload (e.g., `TechnicianDto.cs`)
2. **Create/Update SP** in SQL Server (pattern: `SP_<Entity>` with processes like `<entity>.create`, `<entity>.edit`, `<entity>.delete`, `<entity>.list`)
3. **Create Controller** in `Controllers/Admin/` inheriting from `BaseAdminController`
4. **Implement methods** that call `_serviceData.SPServices(payload, spName, "entity.operation", tableName, HttpContext, "SPServices")`
5. **Register in Program.cs** if using a custom service interface (usually not needed)

### Pagination & Search
- Query parameter `pagina` (page number) is passed to `SP_Paginacion` for paginated results
- Search filters are passed in the DTO and handled in the SP
- Response includes `Rows` (total records), `Paginas` (total pages), and `result` array

### Image Handling (ProductController Example)
- Files uploaded via `[FromForm] IFormFile image_path`
- Saved to `uploads/products/` directory with GUID prefix for uniqueness
- Relative path stored in database for later retrieval
- Old images are deleted when products are updated
- Routes configured in `Program.cs` with `UseStaticFiles` to serve from `/uploads`

### PDF Generation
- Uses **QuestPDF 2025.7.0** library
- Report classes in `Reports/` folder implement custom PDF layouts
- Endpoints typically named `export-pdf` or `<entity>-pdf`
- PDFs generated from SP-returned data, with images loaded from disk

### Permissions & Multi-Tenancy
- `permisos.json` contains role-based permission mappings
- User ID extracted from JWT determines which operations are allowed
- Audit logging via Log table (SP inserts entries with user context)

## Configuration & Environment

### appsettings.json
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Data Source=localhost,1433;Initial Catalog=NTwoStyleDB;User ID=...;Password=...;Encrypt=False;"
  },
  "JWT": {
    "Key": "alASshSljhasQIWEUXP1234567890abcdef12",  // Must be kept secret
    "Issuer": "",  // Currently empty (not validated)
    "Audience": ""  // Currently empty (not validated)
  }
}
```

### Environment Variables
- `DB_CONNECTION_STRING` (optional): Overrides appsettings connection string in Docker
- `ASPNETCORE_URLS`: Set to `http://+:80` in Docker for Nginx routing

## Known Patterns & Conventions

### SP Response Format
All SPs return JSON in this standard format:
```json
{
  "error": 0,  // 0 = success, non-zero = failure code
  "message": "",  // User-friendly error or success message
  "result": { ... }  // Data payload (paginated list, single record, or null)
}
```

### DTO Naming
- `*Dto` = Create payloads
- `*UpdateDto` / `*EditDto` = Update payloads
- `*List` / `*Search` = Query/list payloads with pagination
- `*Report` = Response models for PDF export
- `ItemId` = Simple single-ID payload for GET/DELETE by ID

### Error Handling
- Controllers check if `SPServices` returns null → return `Unauthorized()`
- SPs return error codes in the `error` field (not HTTP status codes)
- Exceptions in C# are caught and returned as JSON with details

## Deployment

The `docker-compose.yml` sets up SQL Server 2022 on port 1433, the API on port 80, and Nginx as a reverse proxy. The environment variable `DB_CONNECTION_STRING` overrides the appsettings connection string at runtime.
