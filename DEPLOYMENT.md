# BusGo — Deployment Guide

## Pre-launch checklist

### Security
- [ ] `SECRET_KEY` is a random 32-byte string (`python3 -c "import secrets; print(secrets.token_hex(32))"`)
- [ ] `.env` is **not** committed to version control (check `.gitignore`)
- [ ] `FLASK_ENV=production` is set in the server environment
- [ ] `DEBUG=False` (automatic when `FLASK_ENV=production`)
- [ ] `SESSION_COOKIE_SECURE=True` (set in `ProductionConfig`)
- [ ] HTTPS is configured in Nginx and redirects HTTP→HTTPS

### Database
- [ ] App user has SELECT/INSERT/UPDATE/DELETE only (run `db_user_setup.sql`)
- [ ] Database is not exposed on a public port (bind to 127.0.0.1)
- [ ] MariaDB `bind-address = 127.0.0.1` in `/etc/mysql/my.cnf`
- [ ] Regular backups scheduled (e.g. `mysqldump` via cron)

### Input validation
- [ ] All WTForms validators in place on every form
- [ ] CSRF protection enabled globally (`WTF_CSRF_ENABLED=True`)
- [ ] Parameterised queries used everywhere (no string interpolation in SQL)

### File uploads / QR codes
- [ ] `static/qr/` is writable by the `www-data` user
- [ ] QR directory is outside the web root or protected from direct listing
- [ ] Consider serving QR files via Nginx `internal` directive

### Error handling
- [ ] Custom 400/403/404/500 pages are in place
- [ ] `app.logger` is configured to write to a log file
- [ ] Sentry or similar error tracking is configured (optional)

### Performance
- [ ] Nginx serves `/static/` directly (bypasses Flask)
- [ ] Gzip is enabled in Nginx for text/css/js responses
- [ ] Gunicorn runs with at least `2 × CPU_cores + 1` workers

## Quick start (Ubuntu 22.04)

```bash
# 1. Clone and set up
git clone <your-repo> /var/www/bus_booking
cd /var/www/bus_booking
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# 2. Configure environment
cp .env.example .env      # edit with your real credentials
nano .env

# 3. Database
mysql -u root -p < db_user_setup.sql
mysql -u root -p < db_setup.sql
# Optional demo data:
# mysql -u bus_user -p online_bus_ticket_booking_system < db_seed.sql

# 4. Create log directory
sudo mkdir -p /var/log/busgo
sudo chown www-data:www-data /var/log/busgo

# 5. Start with systemd
sudo cp busgo.service /etc/systemd/system/
# Edit paths inside busgo.service first!
sudo systemctl daemon-reload
sudo systemctl enable --now busgo

# 6. Configure Nginx
sudo cp nginx.conf /etc/nginx/sites-available/bus_booking
# Edit server_name and alias paths!
sudo ln -s /etc/nginx/sites-available/bus_booking \
           /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx

# 7. SSL (Let's Encrypt)
sudo certbot --nginx -d your-domain.com
```

## Gunicorn run command (manual)

```bash
source venv/bin/activate
gunicorn "wsgi:app" \
  --workers 4 \
  --worker-class sync \
  --bind unix:/tmp/busgo.sock \
  --timeout 120 \
  --access-logfile /var/log/busgo/access.log \
  --error-logfile  /var/log/busgo/error.log
```

## Health check

```bash
curl http://localhost/ping-db
# Expected: {"status":"ok","table_count":9,...}
```
