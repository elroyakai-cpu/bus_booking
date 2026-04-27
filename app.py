"""
app.py — application factory.

Usage
-----
    Development:  flask --app app run --debug
    Production:   gunicorn "app:create_app('production')"
    Tests:        from app import create_app; app = create_app("testing")
"""

from __future__ import annotations
import os

from flask import Flask, redirect, url_for, jsonify, render_template
from flask_mysqldb import MySQL
from flask_wtf.csrf import CSRFProtect

from config import config_by_name

# ── Extension singletons — bound to the app inside create_app() ──
mysql = MySQL()
csrf  = CSRFProtect()


# ─────────────────────────────────────────────────────────────
# Factory
# ─────────────────────────────────────────────────────────────

def create_app(config_name: str | None = None) -> Flask:
    """
    Create and fully configure a Flask application instance.

    Parameters
    ----------
    config_name:
        'development' | 'testing' | 'production' | 'default'
        Falls back to the FLASK_ENV env-var, then 'default'.
    """
    if config_name is None:
        config_name = os.environ.get("FLASK_ENV", "default")

    app = Flask(
        __name__,
        template_folder="templates",
        static_folder="static",
    )

    # 1. Configuration
    app.config.from_object(config_by_name[config_name])

    # 2. Extensions
    _init_extensions(app)

    # 3. Jinja2 globals / context processors
    _register_context_processors(app)

    # 4. Blueprints
    _register_blueprints(app)

    # 5. Error handlers
    _register_error_handlers(app)

    # 6. Shell context (lets `flask shell` auto-import helpers)
    _register_shell_context(app)

    # 7. Top-level routes (root redirect + dev helpers)
    _register_root_routes(app)

    return app


# ─────────────────────────────────────────────────────────────
# Private setup helpers
# ─────────────────────────────────────────────────────────────

def _init_extensions(app: Flask) -> None:
    """Bind all Flask extensions to the app instance."""
    mysql.init_app(app)
    csrf.init_app(app)


def _register_context_processors(app: Flask) -> None:
    """Inject shared variables into every Jinja2 template."""
    from utils.context_processors import inject_session_user
    app.context_processor(inject_session_user)


def _register_blueprints(app: Flask) -> None:
    """
    Import and register every blueprint.

    Imports are intentionally *inside* this function so that
    blueprint modules can safely import `mysql` / `csrf` from
    this file without triggering a circular import at module level.
    """
    from blueprints.auth      import auth_bp
    from blueprints.admin     import admin_bp
    from blueprints.operator  import operator_bp
    from blueprints.passenger import passenger_bp
    from blueprints.driver    import driver_bp

    app.register_blueprint(auth_bp,       url_prefix="/auth")
    app.register_blueprint(admin_bp,      url_prefix="/admin")
    app.register_blueprint(operator_bp,   url_prefix="/operator")
    app.register_blueprint(passenger_bp,  url_prefix="/passenger")
    app.register_blueprint(driver_bp,     url_prefix="/driver")


def _register_error_handlers(app: Flask) -> None:
    """Return friendly HTML pages for the most common HTTP errors."""

    @app.errorhandler(400)
    def bad_request(e):
        return render_template("errors/400.html", error=e), 400

    @app.errorhandler(403)
    def forbidden(e):
        return render_template("errors/403.html", error=e), 403

    @app.errorhandler(404)
    def not_found(e):
        return render_template("errors/404.html", error=e), 404

    @app.errorhandler(500)
    def server_error(e):
        app.logger.exception("Unhandled server error: %s", e)
        return render_template("errors/500.html", error=e), 500


def _register_shell_context(app: Flask) -> None:
    """Make useful objects available in `flask shell` without importing."""
    from utils.db import query_db, query_one, execute_db

    @app.shell_context_processor
    def make_shell_context():
        return {
            "mysql":      mysql,
            "query_db":   query_db,
            "query_one":  query_one,
            "execute_db": execute_db,
        }


def _register_root_routes(app: Flask) -> None:
    """Root redirect and development-only utility routes."""

    @app.route("/")
    def index():
        """Send visitors straight to the login page."""
        return redirect(url_for("auth.login"))

    @app.route("/ping-db")
    def ping_db():
        """
        Quick connectivity check — verifies DB connection and lists tables.
        Hit http://localhost:5000/ping-db after `flask run` to confirm setup.
        """
        from utils.db import query_db, query_one
        ping   = query_one("SELECT 1 AS ok")
        tables = query_db(
            "SELECT table_name "
            "FROM information_schema.tables "
            "WHERE table_schema = DATABASE() "
            "ORDER BY table_name"
        )
        return jsonify({
            "status":      "ok",
            "ping":        ping,
            "tables":      [t["table_name"] for t in tables],
            "table_count": len(tables),
        })


# ─────────────────────────────────────────────────────────────
# Direct-run entry point  (`python app.py`)
# ─────────────────────────────────────────────────────────────

if __name__ == "__main__":
    _app = create_app("development")
    _app.run(host="0.0.0.0", port=5000, debug=True)
