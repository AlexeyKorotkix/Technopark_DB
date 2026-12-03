# -*- coding: utf-8 -*-
"""
Пакет маршрутов (Blueprints).
"""

from .auth import auth_bp
from .dashboard import dashboard_bp
from .laboratories import laboratories_bp
from .rooms import rooms_bp
from .equipment import equipment_bp
from .residents import residents_bp
from .usage import usage_bp
from .sql_console import sql_console_bp


def register_blueprints(app):
    """Регистрирует все Blueprint'ы в Flask-приложении."""
    app.register_blueprint(auth_bp)
    app.register_blueprint(dashboard_bp)
    app.register_blueprint(laboratories_bp)
    app.register_blueprint(rooms_bp)
    app.register_blueprint(equipment_bp)
    app.register_blueprint(residents_bp)
    app.register_blueprint(usage_bp)
    app.register_blueprint(sql_console_bp)