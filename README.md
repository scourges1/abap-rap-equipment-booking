# Equipment Booking – SAP RAP Managed Business Object

[![abaplint](https://github.com/scourges1/abap-rap-equipment-booking/actions/workflows/abaplint.yml/badge.svg)](https://github.com/scourges1/abap-rap-equipment-booking/actions/workflows/abaplint.yml)
![SAP S/4HANA 2023](https://img.shields.io/badge/SAP%20S%2F4HANA-2023-0FAAFF)
![RAP](https://img.shields.io/badge/ABAP-RAP-blue)
![License: MIT](https://img.shields.io/badge/License-MIT-green)

A small **Fiori Elements app** built with the **ABAP RESTful Application Programming Model (RAP)** on SAP S/4HANA 2023.
Employees book company equipment (laptops, monitors, headsets) for a period of time and return it afterwards.

> **Status:** work in progress. The roadmap below shows what is already implemented.

## Business scenario

An IT department lends equipment to employees. Each booking records:

- **what** is booked (equipment name and type),
- **who** books it (employee),
- **when** (from / to date),
- the **status**: `B` = Booked, `R` = Returned.

## Architecture

| Layer | Object | Purpose |
|---|---|---|
| Database table | `ZHK_BOOKING` | Persistence with UUID key and RAP admin fields |
| Root view entity | `ZHK_R_BOOKING` | Data model of the business object |
| Projection view | `ZHK_C_BOOKING` | Service-specific projection |
| Metadata extension | `ZHK_C_BOOKING` | Fiori Elements UI annotations |
| Behavior definition | `ZHK_R_BOOKING` | Managed CRUD, validation, determination, action |
| Service definition / binding | `ZHK_UI_BOOKING` / `ZHK_UI_BOOKING_O4` | OData V4 UI service |

## Roadmap

- [x] Database table with UUID key and admin fields
- [x] Demo data generator
- [x] CDS root view entity and projection
- [x] UI annotations (metadata extension)
- [x] Managed behavior definition and OData V4 service
- [x] Validation (date range) and determination (initial status, booking number)
- [x] Action `returnEquipment`
- [x] ABAP Unit tests using EML
- [ ] Screenshots

## Installation

1. Install [abapGit](https://abapgit.org) on an SAP S/4HANA 2023 (or newer) system.
2. Create a package, e.g. `ZHK_EQUIPMENT_BOOKING`.
3. Link this repository with the package and pull.
4. Activate all objects.

## License

[MIT](LICENSE)
