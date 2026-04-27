"""
config.py — application configuration classes.

All sensitive values are loaded from the .env file via python-dotenv.
Never hard-code credentials here.
"""

import os
from datetime import timedelta
from dotenv import load_dotenv

load_dotenv()


class Config:
    """Base configuration shared by all environments."""

    # ── Flask core ────────────────────────────────────────────
    SECRET_KEY: str = os.environ.get("SECRET_KEY", "fallback-dev-key-change-me")

    # ── Session ───────────────────────────────────────────────
    PERMANENT_SESSION_LIFETIME = timedelta(hours=2)
    SESSION_COOKIE_HTTPONLY: bool = True
    SESSION_COOKIE_SAMESITE: str  = "Lax"

    # ── Flask-MySQLdb ─────────────────────────────────────────
    MYSQL_HOST: str        = os.environ.get("MYSQL_HOST",     "127.0.0.1")
    MYSQL_USER: str        = os.environ.get("MYSQL_USER",     "root")
    MYSQL_PASSWORD: str    = os.environ.get("MYSQL_PASSWORD", "")
    MYSQL_DB: str          = os.environ.get("MYSQL_DB",       "online_bus_ticket_booking_system")
    MYSQL_CURSORCLASS: str = "DictCursor"

    # ── WTForms / CSRF ────────────────────────────────────────
    WTF_CSRF_ENABLED: bool    = True
    WTF_CSRF_TIME_LIMIT: int  = 3600   # token valid for 1 hour


class DevelopmentConfig(Config):
    DEBUG: bool   = True
    TESTING: bool = False


class TestingConfig(Config):
    TESTING: bool          = True
    WTF_CSRF_ENABLED: bool = False
    MYSQL_DB: str          = os.environ.get("TEST_DB", "bus_booking_test")


class ProductionConfig(Config):
    DEBUG: bool                = False
    TESTING: bool              = False
    SESSION_COOKIE_SECURE: bool = True


config_by_name: dict = {
    "development": DevelopmentConfig,
    "testing":     TestingConfig,
    "production":  ProductionConfig,
    "default":     DevelopmentConfig,
}
