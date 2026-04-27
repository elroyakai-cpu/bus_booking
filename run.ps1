# Bus Booking System Deployment Script
# =====================================
# Usage:
#   .\run.ps1                    # Show menu
#   .\run.ps1 -mode local        # Run locally
#   .\run.ps1 -mode docker       # Run with Docker
#   .\run.ps1 -mode setup        # Setup database
#   .\run.ps1 -mode seed         # Seed default users

param(
    [string]$mode = ""
)

function Show-Banner {
    Write-Host @"
╔════════════════════════════════════════════════════════════╗
║                BUS BOOKING SYSTEM                          ║
║              Deployment & Setup Script                     ║
╚════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Cyan
}

function Show-Menu {
    Write-Host "`n" -NoNewline
    Write-Host "Select deployment mode:" -ForegroundColor Yellow
    Write-Host "1. Run Locally (Flask development server)" -ForegroundColor Green
    Write-Host "2. Run with Docker Compose" -ForegroundColor Green
    Write-Host "3. Setup Database (MySQL)" -ForegroundColor Green
    Write-Host "4. Seed Default Users" -ForegroundColor Green
    Write-Host "5. Stop Docker Services" -ForegroundColor Green
    Write-Host "6. View phpMyAdmin (Docker only)" -ForegroundColor Green
    Write-Host "0. Exit" -ForegroundColor Gray
    Write-Host ""
}

function Run-Locally {
    Write-Host "`n[LOCAL MODE]" -ForegroundColor Cyan
    Write-Host "Starting Flask development server..." -ForegroundColor Yellow
    Write-Host "App will be available at: http://127.0.0.1:5000" -ForegroundColor Green
    Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow
    Write-Host ""
    
    # Activate virtual environment if it exists
    if (Test-Path "venvvenv\Scripts\Activate.ps1") {
        Write-Host "Activating virtual environment..." -ForegroundColor Yellow
        & "venvvenv\Scripts\Activate.ps1"
    }
    
    # Run Flask
    python -m flask --app app run --debug
}

function Run-Docker {
    Write-Host "`n[DOCKER MODE]" -ForegroundColor Cyan
    Write-Host "Starting Docker containers..." -ForegroundColor Yellow
    
    # Check if Docker is installed
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
        Write-Host "ERROR: Docker is not installed!" -ForegroundColor Red
        Write-Host "Please install Docker from https://www.docker.com/products/docker-desktop" -ForegroundColor Red
        return
    }
    
    # Start containers
    Write-Host "Building and starting containers..." -ForegroundColor Yellow
    docker-compose up -d
    
    # Wait for services to be ready
    Write-Host "Waiting for services to start..." -ForegroundColor Yellow
    Start-Sleep -Seconds 5
    
    Write-Host "`n✓ Services started successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "  Application:  http://localhost:5000" -ForegroundColor Cyan
    Write-Host "  phpMyAdmin:   http://localhost:8080" -ForegroundColor Cyan
    Write-Host "  Database:     localhost:3306" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  phpMyAdmin Credentials:" -ForegroundColor Yellow
    Write-Host "    Username: root" -ForegroundColor White
    Write-Host "    Password: root_password_change_me" -ForegroundColor White
    Write-Host ""
    Write-Host "Stop containers: docker-compose down" -ForegroundColor Yellow
    Write-Host "View logs: docker-compose logs -f" -ForegroundColor Yellow
}

function Setup-Database {
    Write-Host "`n[DATABASE SETUP]" -ForegroundColor Cyan
    Write-Host "Setting up database..." -ForegroundColor Yellow
    
    # Check if MySQL is running
    $mysqlRunning = $false
    
    # Try different MySQL commands
    if (Get-Command mysql -ErrorAction SilentlyContinue) {
        Write-Host "MySQL found in PATH" -ForegroundColor Yellow
        $mysqlRunning = $true
    }
    
    if ($mysqlRunning) {
        Write-Host "Running database setup scripts..." -ForegroundColor Yellow
        mysql -u root -p < db_setup.sql
        Write-Host "✓ Database setup completed!" -ForegroundColor Green
    } else {
        Write-Host "ERROR: MySQL client not found in PATH" -ForegroundColor Red
        Write-Host "Please ensure MySQL is installed and added to PATH" -ForegroundColor Red
        Write-Host "Or run 'docker-compose up' to use Docker's MySQL" -ForegroundColor Yellow
    }
}

function Seed-Users {
    Write-Host "`n[SEED DEFAULT USERS]" -ForegroundColor Cyan
    Write-Host "Adding default users to database..." -ForegroundColor Yellow
    Write-Host ""
    
    # Activate virtual environment if it exists
    if (Test-Path "venvvenv\Scripts\Activate.ps1") {
        Write-Host "Activating virtual environment..." -ForegroundColor Yellow
        & "venvvenv\Scripts\Activate.ps1"
    }
    
    # Run seeding script
    python seed_users.py
}

function Stop-Docker {
    Write-Host "`n[STOPPING DOCKER SERVICES]" -ForegroundColor Cyan
    
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
        Write-Host "ERROR: Docker is not installed!" -ForegroundColor Red
        return
    }
    
    Write-Host "Stopping containers..." -ForegroundColor Yellow
    docker-compose down
    Write-Host "✓ Containers stopped!" -ForegroundColor Green
}

function Open-PhpMyAdmin {
    Write-Host "`n[PHPMYADMIN]" -ForegroundColor Cyan
    $url = "http://localhost:8080"
    Write-Host "Opening phpMyAdmin at $url" -ForegroundColor Yellow
    Start-Process $url
    Write-Host "✓ Opening in default browser..." -ForegroundColor Green
}

function Exit-Script {
    Write-Host "`nExiting..." -ForegroundColor Yellow
    exit
}

# Main Script Logic
Show-Banner

if ($mode -eq "") {
    # Interactive mode
    while ($true) {
        Show-Menu
        $choice = Read-Host "Enter your choice (0-6)"
        Write-Host ""
        
        switch ($choice) {
            "1" { Run-Locally; break }
            "2" { Run-Docker }
            "3" { Setup-Database }
            "4" { Seed-Users }
            "5" { Stop-Docker }
            "6" { Open-PhpMyAdmin }
            "0" { Exit-Script }
            default { 
                Write-Host "Invalid choice! Please try again." -ForegroundColor Red
            }
        }
    }
} else {
    # Non-interactive mode
    switch ($mode.ToLower()) {
        "local" { Run-Locally }
        "docker" { Run-Docker }
        "setup" { Setup-Database }
        "seed" { Seed-Users }
        "stop" { Stop-Docker }
        "phpmyadmin" { Open-PhpMyAdmin }
        default {
            Write-Host "Unknown mode: $mode" -ForegroundColor Red
            Write-Host "Supported modes: local, docker, setup, seed, stop, phpmyadmin" -ForegroundColor Yellow
        }
    }
}
