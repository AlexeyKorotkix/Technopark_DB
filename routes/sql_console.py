# -*- coding: utf-8 -*-
"""
SQL-консоль — доступна только администраторам.
"""

from flask import Blueprint, render_template, request, flash, redirect, url_for
from flask_login import login_required, current_user
from database.db import execute_query

sql_console_bp = Blueprint('sql_console', __name__, url_prefix='/sql')


@sql_console_bp.route('/', methods=['GET', 'POST'])
@login_required
def console():
    if current_user.role != 'admin':
        flash('SQL-консоль доступна только администраторам', 'warning')
        return redirect(url_for('dashboard.index'))

    query = ''
    results = None
    columns = None

    if request.method == 'POST':
        query = request.form.get('query', '').strip()

        query_upper = query.upper().strip()
        if not query_upper.startswith('SELECT') and not query_upper.startswith('SHOW') \
                and not query_upper.startswith('DESCRIBE') and not query_upper.startswith('PRAGMA'):
            flash('Разрешены только SELECT, SHOW, DESCRIBE и PRAGMA запросы', 'danger')
        else:
            forbidden = ['INSERT', 'UPDATE', 'DELETE', 'DROP', 'ALTER', 'CREATE', 'TRUNCATE', 'REPLACE']
            forbidden_found = False
            for word in forbidden:
                if word in query_upper:
                    flash(f'Обнаружено запрещённое ключевое слово: {word}', 'danger')
                    forbidden_found = True
                    break
            
            if not forbidden_found:
                try:
                    results = execute_query(query)
                    if results:
                        columns = list(results[0].keys())
                    else:
                        columns = []
                    flash(f'Запрос выполнен. Найдено записей: {len(results) if results else 0}', 'success')
                except Exception as e:
                    flash(f'Ошибка выполнения запроса: {e}', 'danger')

    return render_template(
        'sql_console.html',
        query=query,
        results=results,
        columns=columns
    )