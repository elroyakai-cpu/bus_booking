"""
wsgi.py — production entry point for Gunicorn.

Usage:
    gunicorn "wsgi:app" -w 4 -b 0.0.0.0:8000 \
        --worker-class sync \
        --timeout 120 \
        --access-logfile - \
        --error-logfile -
"""

import os
from app import create_app

# Gunicorn looks for a module-level `app` callable.
app = create_app(os.environ.get("FLASK_ENV", "production"))
