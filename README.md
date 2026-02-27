# SeekASitter – Database Management Systems Final Project

This project was developed as part of my Database Management Systems course.  
The goal was to design and implement a fully relational database for a service-booking platform similar to a sitter marketplace.

The system manages customers, staff members, administrators, bookings, availability, and service history.

## Overview

The database supports a platform where customers can book services such as:

- Babysitting  
- Eldercare  
- Petsitting  
- Housesitting  

Staff availability, booking status, and historical records are maintained with proper relational constraints.

## Interface Preview

<p align="center">
  <img src="login-page.png" width="700">
</p>

## Database Design

The schema was built in MySQL (MariaDB) and includes the following core entities:

- `Customer`
- `Staff`
- `Administrator`
- `Appointment`
- `Availability`
- `PreviousBookings`

### Key Design Features

- Primary keys for all core entities
- Foreign key constraints with `ON DELETE CASCADE` and `ON UPDATE CASCADE`
- ENUM types for controlled attributes (e.g., `Status`, `ServiceType`, `Gender`)
- Composite uniqueness constraint for staff availability (`staff_ID`, `available_date`)
- Separation of current bookings (`Appointment`) and historical records (`PreviousBookings`)
- Administrative approval system (`approved_by` in Staff referencing Administrator)

## Relationships

- An **Appointment** links:
  - Customer → `Cus_ID`
  - Staff → `Staff_ID`
  - Customer Address (enforced via foreign key)

- **Availability** enforces valid booking dates per staff member

- **PreviousBookings** maintains service history with completion/cancellation tracking

This structure ensures referential integrity and prevents orphaned records.

## Data Integrity & Constraints

- Unique email constraints for administrators
- Auto-incrementing primary keys
- Foreign key enforcement across dependent tables
- Cascading updates and deletions
- ENUM-based domain restrictions for service types and statuses

## Concepts Applied

- Relational schema design
- Entity–Relationship modeling
- Normalization principles
- Foreign key relationships
- Data integrity enforcement
- Indexing and performance considerations

## How to Run My Project

1. Import the SQL file into MySQL / MariaDB:
2. The database `FinalProject` will be created automatically.
3. All tables, constraints, and sample data will be initialized.

---
Thanks!
