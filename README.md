# Equipment Booking – SAP RAP Managed Business Object

[![abaplint](https://github.com/scourges1/abap-rap-equipment-booking/actions/workflows/abaplint.yml/badge.svg)](https://github.com/scourges1/abap-rap-equipment-booking/actions/workflows/abaplint.yml)
![SAP S/4HANA 2023](https://img.shields.io/badge/SAP%20S%2F4HANA-2023-0FAAFF)
![RAP](https://img.shields.io/badge/ABAP-RAP-blue)
![License: MIT](https://img.shields.io/badge/License-MIT-green)

A small **Fiori Elements app** built with the **ABAP RESTful Application Programming Model (RAP)** on SAP S/4HANA 2023.
Employees book company equipment (laptops, monitors, headsets) for a period of time and return it afterwards.

## Business scenario

An IT department lends equipment to employees. Each booking records:

- **what** is booked (equipment name and type),
- **who** books it (employee),
- **when** (from / to date),
- the **status**: `B` = Booked, `R` = Returned.

## Features

| Feature | RAP concept | Implementation |
|---|---|---|
| Create, change and delete bookings | Managed business object | `ZHK_R_BOOKING` (behavior definition) |
| Technical key generated automatically | Managed early numbering (UUID) | `field ( numbering : managed )` |
| Admin fields filled automatically | `@Semantics` annotations | `ZHK_R_Booking` |
| Concurrent changes detected | ETag, lock master | `etag master LocalLastChangedAt` |
| Booking number and initial status | Determination on modify | `setInitialValues` |
| End date must not be before start date | Validation on save | `validateDates` |
| Return equipment with one click | Instance action | `returnEquipment` (status `B` → `R`) |
| List report and object page | Fiori Elements UI annotations | Metadata extension `ZHK_C_BOOKING` |
| Automated tests | ABAP Unit, EML, ABAP SQL test double | `ZTC_HK_BOOKING` |

## Architecture

```
ZHK_BOOKING                    database table
└── ZHK_R_Booking              root view entity
    ├── ZHK_R_BOOKING          behavior definition (managed, strict mode 2)
    │   └── ZBP_HK_R_BOOKING   behavior implementation
    └── ZHK_C_Booking          projection view
        ├── ZHK_C_BOOKING      projection behavior
        ├── ZHK_C_BOOKING      metadata extension (UI)
        └── ZHK_UI_BOOKING     service definition
            └── ZHK_UI_BOOKING_O4   service binding (OData V4 - UI)
```

| Object | Type | Purpose |
|---|---|---|
| `ZHK_BOOKING` | Database table | Persistence with UUID key and RAP admin fields |
| `ZHK_R_Booking` | Root view entity | Data model of the business object |
| `ZHK_C_Booking` | Projection view | Service-specific projection with search |
| `ZHK_C_BOOKING` | Metadata extension | Fiori Elements UI annotations |
| `ZHK_R_BOOKING` | Behavior definition | Managed CRUD, determination, validation, action |
| `ZBP_HK_R_BOOKING` | Class | Behavior implementation (authorization, numbering, validation, action) |
| `ZHK_C_BOOKING` | Behavior definition | Projection behavior |
| `ZHK_UI_BOOKING` | Service definition | Exposes the projection as `Booking` |
| `ZCL_HK_BOOKING_DEMO_DATA` | Class | Console app: resets the table to five demo bookings |
| `ZCL_HK_BOOKING_EML_DEMO` | Class | Console app: creates a booking via EML |
| `ZCL_HK_BOOKING_RETURN_DEMO` | Class | Console app: executes the return action via EML |
| `ZTC_HK_BOOKING` | Test class | ABAP Unit tests |

## Testing

`ZTC_HK_BOOKING` contains three ABAP Unit tests written in *Given / When / Then* style:

| Test | Checks |
|---|---|
| `create_sets_number_and_status` | A new booking gets booking number `00000001` and status `B` |
| `invalid_dates_are_rejected` | Saving fails when the end date is before the start date |
| `return_sets_status_returned` | The action `returnEquipment` sets the status to `R` |

The tests use EML against the business object and the ABAP SQL test double framework (`cl_osql_test_environment`) for `ZHK_BOOKING`, so they never change real data.
Run them in ADT with **Ctrl+Shift+F10**.

## Design notes

- **Managed implementation**: the RAP framework handles persistence; only business logic is hand-written.
- **Strict mode 2** enforces current RAP best practices.
- **Booking number**: for this demo the next number is `MAX + 1`. A production app would use a number range object to avoid duplicates under concurrent load.
- **Authorization**: global authorization grants all operations for demo purposes; a real app would check authorization objects.
- The service binding `ZHK_UI_BOOKING_O4` is created in ADT (OData V4 - UI) and is not part of this repository.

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
