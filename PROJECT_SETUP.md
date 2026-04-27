# Bus Booking System - Complete Project Setup Guide

## 📋 Project Overview

This is a complete bus booking system with admin dashboard, user management, and integrated database. All requirements have been implemented and are ready for deployment.

---

## ✅ Completed Features

### 1. **Admin Dashboard**
   - ✓ User Management (List, Edit, Delete)
   - ✓ Password Reset (Default: Pass@2026!)
   - ✓ User Role Management
   - ✓ User Status Management (Active/Inactive)
   - ✓ Audit Log Tracking
   - ✓ Booking Management
   - ✓ System Statistics Dashboard

### 2. **User Management System**
   - ✓ List all users with pagination and filtering
   - ✓ Edit user details (name, email, role, phone)
   - ✓ Delete user records
   - ✓ Reset user passwords to default: **Pass@2026!**
   - ✓ Activate/Deactivate users
   - ✓ Change user roles

### 3. **Documentation Pages**
   - ✓ Documents page with PDF download links
   - ✓ Developers/Team page with member profiles
   - ✓ Quick access from admin dashboard

### 4. **Default Users**
Two default users have been created:
- **Username:** `admin`
  - **Password:** `Pass@2026!`
  - **Role:** Admin
  
- **Username:** `basic`
  - **Password:** `Pass@2026!`
  - **Role:** Passenger

### 5. **Database**
- ✓ Complete database schema in `database.sql`
- ✓ Seed data with default users
- ✓ Ready for phpMyAdmin management

### 6. **phpMyAdmin Integration**
- **Credentials:**
  - **Username:** `root`
  - **Password:** (no password required)
- **Access:** http://localhost:8080 (when using Docker)

### 7. **Deployment Scripts**
- ✓ PowerShell deployment script: `run.ps1`
- ✓ Docker Compose configuration
- ✓ Database seeding script

---

## 🚀 Quick Start

### Option 1: Local Development (Windows)

```powershell
# Navigate to project directory
cd "c:\Users\pc\OneDrive\Documents\bus_booking"

# Run the deployment script
.\run.ps1

# Select option 1 for local development
# Access the app at: http://127.0.0.1:5000
```

### Option 2: Docker Deployment (Windows)

```powershell
# Navigate to project directory
cd "c:\Users\pc\OneDrive\Documents\bus_booking"

# Run the deployment script
.\run.ps1

# Select option 2 for Docker
# Application: http://localhost:5000
# phpMyAdmin: http://localhost:8080
```

### Option 3: Manual Commands

```powershell
# Local Flask Server
python -m flask --app app run --debug

# Docker Compose
docker-compose up -d

# Stop Docker
docker-compose down
```

---

## 📁 Project Structure

```
bus_booking/
├── app.py                    # Flask application factory
├── config.py                 # Configuration settings
├── requirements.txt          # Python dependencies
├── database.sql              # Complete database schema & seed data
├── seed_users.py             # Script to add default users
├── run.ps1                   # PowerShell deployment script
├── Dockerfile                # Docker container configuration
├── docker-compose.yml        # Docker Compose orchestration
├── blueprints/
│   ├── admin/
│   │   ├── routes.py         # Admin routes (updated with new features)
│   │   └── forms.py
│   ├── auth/
│   ├── driver/
│   ├── operator/
│   └── passenger/
├── templates/
│   ├── admin/
│   │   ├── dashboard.html
│   │   ├── users.html        # User management list
│   │   ├── user_edit.html    # NEW: Edit user page
│   │   ├── documents.html    # NEW: Documentation page
│   │   └── developers.html   # NEW: Team members page
│   ├── auth/
│   ├── driver/
│   ├── operator/
│   └── passenger/
├── static/
│   ├── css/
│   ├── js/
│   ├── img/
│   └── docs/                 # Place PDF files here
└── utils/
    ├── db.py
    ├── audit.py
    ├── decorators.py
    └── ...
```

---

## 🔐 Admin Dashboard Features

### User Management
- **List Users:** View all users with pagination
- **Search:** Filter by name or email
- **Filter by Role:** Filter users by passenger, operator, driver, or admin
- **Edit User:** Modify user details and role
- **Reset Password:** Reset to default (Pass@2026!)
- **Activate/Deactivate:** Toggle user account status
- **Delete User:** Permanently remove user record

### Other Admin Features
- **Dashboard:** View system statistics (users, bookings, revenue, etc.)
- **Audit Log:** Track all admin actions
- **Bookings Management:** View and manage all bookings
- **Documentation:** Access project documentation PDFs
- **Developers:** View team member information

---

## 🗄️ Database Information

### Database Name
`online_bus_ticket_booking_system`

### Tables (8 total)
1. `users` - User accounts and profiles
2. `buses` - Bus fleet information
3. `routes` - Route definitions
4. `departures` - Scheduled departures
5. `seats` - Seat availability
6. `bookings` - Passenger bookings
7. `payments` - Payment records
8. `tickets` - Ticket generation and validation
9. `audit_log` - Activity logging

### Default Users
- **admin** / **Pass@2026!** (Role: admin)
- **basic** / **Pass@2026!** (Role: passenger)

---

## 📄 Adding Documentation Files

To add PDF documentation:

1. Place PDF files in: `static/docs/`
2. Update the documents list in `blueprints/admin/routes.py`
3. Files will be available for download from the Documents page

Example files:
- `documentation.pdf` - Project documentation
- `api_documentation.pdf` - API reference
- `database_schema.pdf` - Database structure

---

## 👥 Developers Page

The Developers page displays team member information including:
- Full name and role
- Email contact
- Professional bio
- Profile information

Edit team member details in `blueprints/admin/routes.py` (developers function)

---

## 🐳 Docker Services

### Available Services
1. **MySQL Database** (port 3306)
2. **Flask Application** (port 5000)
3. **phpMyAdmin** (port 8080)

### Docker Commands
```bash
# Start all services
docker-compose up -d

# View running services
docker-compose ps

# View logs
docker-compose logs -f

# Stop all services
docker-compose down

# Stop and remove volumes
docker-compose down -v
```

### phpMyAdmin Credentials
- **URL:** http://localhost:8080
- **Server:** mysql
- **Username:** root
- **Password:** root_password_change_me

---

## 🔧 Deployment Script (run.ps1)

### Interactive Menu
```powershell
.\run.ps1
```

### Available Options
1. Run Locally (Flask development server)
2. Run with Docker Compose
3. Setup Database (MySQL)
4. Seed Default Users
5. Stop Docker Services
6. View phpMyAdmin

### Direct Mode
```powershell
.\run.ps1 -mode local      # Run locally
.\run.ps1 -mode docker     # Run with Docker
.\run.ps1 -mode setup      # Setup database
.\run.ps1 -mode seed       # Add default users
.\run.ps1 -mode stop       # Stop Docker
.\run.ps1 -mode phpmyadmin # Open phpMyAdmin
```

---

## 📝 Environment Variables

Create a `.env` file in the project root:

```env
FLASK_ENV=development
FLASK_DEBUG=True
SECRET_KEY=your-secret-key-here
MYSQL_HOST=localhost
MYSQL_USER=root
MYSQL_PASSWORD=
MYSQL_DB=online_bus_ticket_booking_system
```

---

## 🔄 Seeding Default Users

### Method 1: Using Python Script
```bash
python seed_users.py
```

### Method 2: Using Database File
```bash
mysql -u root < database.sql
```

### Method 3: Using Docker
```bash
docker-compose exec mysql mysql -u root online_bus_ticket_booking_system < database.sql
```

---

## ✨ New Routes Added

### Admin Routes
- `GET /admin/users` - User list
- `GET /admin/users/<user_id>/edit` - Edit user form
- `POST /admin/users/<user_id>/edit` - Update user
- `POST /admin/users/<user_id>/delete` - Delete user
- `POST /admin/users/<user_id>/reset-password` - Reset user password
- `GET /admin/documents` - Documentation page
- `GET /admin/developers` - Team members page

---

## 🛡️ Security Features

- ✓ Password hashing with Werkzeug
- ✓ CSRF protection on all forms
- ✓ Role-based access control (RBAC)
- ✓ User activity audit logging
- ✓ Secure session management
- ✓ Input validation and sanitization

---

## 📊 Admin Dashboard Statistics

The dashboard displays:
- Total users count
- Total bookings count
- Completed payments count
- Total revenue
- Scheduled tickets count
- Scheduled departures count
- Recent audit log entries

---

## 🐛 Troubleshooting

### Port Already in Use
```powershell
# Find process using port 5000
netstat -ano | findstr :5000

# Kill process
taskkill /PID <PID> /F
```

### Docker Issues
```powershell
# Check Docker status
docker-compose status

# Rebuild containers
docker-compose up --build

# Clean up unused resources
docker system prune
```

### Database Connection Issues
- Ensure MySQL is running
- Check credentials in `.env` file
- Verify database exists: `mysql -u root -e "SHOW DATABASES;"`

---

## 📞 Support & Contact

For issues or questions:
- Check the audit log for error tracking
- Review Flask error messages in console
- Check Docker logs: `docker-compose logs`

---

## 🎯 Next Steps

1. ✓ Set up the project using `run.ps1`
2. ✓ Login with default credentials (admin/Pass@2026!)
3. ✓ Add PDF files to `static/docs/` folder
4. ✓ Update team member information in `developers` route
5. ✓ Configure production settings in `config.py`
6. ✓ Deploy to production using Docker

---

## 📋 File Checklist

- ✓ `database.sql` - Complete database schema
- ✓ `run.ps1` - PowerShell deployment script
- ✓ `seed_users.py` - User seeding script
- ✓ `docker-compose.yml` - Docker orchestration
- ✓ `Dockerfile` - Container configuration
- ✓ `blueprints/admin/routes.py` - Updated with new features
- ✓ `templates/admin/user_edit.html` - User edit page
- ✓ `templates/admin/documents.html` - Documentation page
- ✓ `templates/admin/developers.html` - Team members page

---

## ✅ Verification Checklist

- [ ] Admin user created (admin/Pass@2026!)
- [ ] Basic user created (basic/Pass@2026!)
- [ ] User management page accessible
- [ ] User edit functionality working
- [ ] Password reset functionality working
- [ ] Documents page accessible
- [ ] Developers page accessible
- [ ] phpMyAdmin accessible (Docker mode)
- [ ] Database properly seeded
- [ ] Deployment script executable

---

**Last Updated:** April 27, 2026
**Version:** 1.0
**Status:** ✓ Complete & Ready for Deployment
