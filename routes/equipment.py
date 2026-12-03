# -*- coding: utf-8 -*-
"""
Модуль для работы с оборудованием.
Поддерживает фильтрацию, поиск, сортировку, пагинацию и изображения через URL.
"""

from flask import Blueprint, render_template, request, redirect, url_for, flash, current_app
from flask_login import login_required, current_user
from database.db import execute_query, execute_insert, execute_update

equipment_bp = Blueprint('equipment', __name__, url_prefix='/equipment')


def check_viewer():
    """Проверка прав: viewer не может изменять данные."""
    if current_user.role == 'viewer':
        flash('У вас нет прав для изменения данных (режим только для чтения)', 'warning')
        return True
    return False


@equipment_bp.route('/')
@login_required
def list_equipment():
    """Список оборудования с фильтрацией, поиском и пагинацией."""
    category = request.args.get('category', '').strip()
    status = request.args.get('status', '').strip()
    laboratory = request.args.get('laboratory', '').strip()
    search = request.args.get('search', '').strip()
    sort_by = request.args.get('sort_by', 'name')
    page = request.args.get('page', 1, type=int)
    per_page = current_app.config['ITEMS_PER_PAGE']

    base_query = """
        SELECT e.*, l.name AS laboratory_name, r.name AS room_name
        FROM equipment e
        LEFT JOIN laboratories l ON e.laboratory_id = l.id
        LEFT JOIN rooms r ON e.room_id = r.id
        WHERE 1=1
    """
    params = []

    if category:
        base_query += " AND e.category = ?"
        params.append(category)
    if status:
        base_query += " AND e.status = ?"
        params.append(status)
    if laboratory:
        base_query += " AND l.name LIKE ?"
        params.append(f'%{laboratory}%')
    if search:
        base_query += " AND (e.name LIKE ? OR e.serial_number LIKE ?)"
        params.extend([f'%{search}%', f'%{search}%'])

    allowed_sorts = {
        'name': 'e.name',
        'category': 'e.category',
        'status': 'e.status',
        'purchase_date': 'e.purchase_date',
        'laboratory': 'l.name'
    }
    order_col = allowed_sorts.get(sort_by, 'e.name')
    base_query += f" ORDER BY {order_col}"

    count_query = f"SELECT COUNT(*) AS cnt FROM ({base_query}) AS t"
    total = execute_query(count_query, params)[0]['cnt']

    offset = (page - 1) * per_page
    base_query += " LIMIT ? OFFSET ?"
    params.extend([per_page, offset])

    equipment_list = execute_query(base_query, params)

    categories = execute_query("SELECT DISTINCT category FROM equipment WHERE category IS NOT NULL ORDER BY category")
    laboratories = execute_query("SELECT id, name FROM laboratories ORDER BY name")

    total_pages = (total + per_page - 1) // per_page if total > 0 else 1

    return render_template(
        'equipment/list.html',
        equipment_list=equipment_list,
        categories=categories,
        laboratories=laboratories,
        filters={
            'category': category,
            'status': status,
            'laboratory': laboratory,
            'search': search,
            'sort_by': sort_by
        },
        pagination={
            'page': page,
            'per_page': per_page,
            'total': total,
            'total_pages': total_pages
        }
    )


@equipment_bp.route('/<int:id>')
@login_required
def view_equipment(id):
    """Детальный просмотр оборудования с вкладками: информация, история, источники."""
    eq = execute_query("""
        SELECT e.*, l.name AS laboratory_name, r.name AS room_name
        FROM equipment e
        LEFT JOIN laboratories l ON e.laboratory_id = l.id
        LEFT JOIN rooms r ON e.room_id = r.id
        WHERE e.id = ?
    """, (id,))

    if not eq:
        flash('Оборудование не найдено', 'warning')
        return redirect(url_for('equipment.list_equipment'))

    usage_history = execute_query("""
        SELECT eu.*, r.full_name AS resident_name
        FROM equipment_usage eu
        LEFT JOIN residents r ON eu.resident_id = r.id
        WHERE eu.equipment_id = ?
        ORDER BY eu.start_datetime DESC
        LIMIT 20
    """, (id,))

    # Получаем источники информации для этого оборудования
    sources = execute_query("""
        SELECT * FROM equipment_sources
        WHERE equipment_id = ?
        ORDER BY added_at DESC
    """, (id,))

    return render_template(
        'equipment/view.html',
        equipment=eq[0],
        usage_history=usage_history,
        sources=sources
    )


@equipment_bp.route('/add', methods=['GET', 'POST'])
@login_required
def add_equipment():
    """Добавление новой единицы оборудования."""
    if check_viewer():
        return redirect(url_for('equipment.list_equipment'))

    laboratories = execute_query("SELECT id, name FROM laboratories ORDER BY name")
    rooms = execute_query("""
        SELECT r.id, r.name, l.name AS laboratory_name
        FROM rooms r
        LEFT JOIN laboratories l ON r.laboratory_id = l.id
        ORDER BY l.name, r.name
    """)

    if request.method == 'POST':
        data = {
            'name': request.form.get('name', '').strip(),
            'category': request.form.get('category', '').strip(),
            'serial_number': request.form.get('serial_number', '').strip(),
            'manufacturer': request.form.get('manufacturer', '').strip(),
            'purchase_date': request.form.get('purchase_date') or None,
            'purchase_price': request.form.get('purchase_price') or None,
            'status': request.form.get('status', 'available'),
            'room_id': request.form.get('room_id', type=int),
            'laboratory_id': request.form.get('laboratory_id', type=int),
            'notes': request.form.get('notes', '').strip(),
            'image_url': request.form.get('image_url', '').strip()
        }

        if not data['name']:
            flash('Название оборудования обязательно', 'danger')
            return render_template(
                'equipment/form.html', equipment=data, laboratories=laboratories,
                rooms=rooms, action='add'
            )

        try:
            execute_insert("""
                INSERT INTO equipment 
                (name, category, serial_number, manufacturer, purchase_date, 
                 purchase_price, status, room_id, laboratory_id, notes, image_url)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """, (
                data['name'], data['category'] or None,
                data['serial_number'] or None, data['manufacturer'] or None,
                data['purchase_date'], data['purchase_price'],
                data['status'], data['room_id'], data['laboratory_id'],
                data['notes'] or None, data['image_url'] or None
            ))
            flash('Оборудование успешно добавлено', 'success')
            return redirect(url_for('equipment.list_equipment'))
        except Exception as e:
            flash(f'Ошибка при добавлении: {e}', 'danger')

    return render_template(
        'equipment/form.html', equipment=None, laboratories=laboratories,
        rooms=rooms, action='add'
    )


@equipment_bp.route('/edit/<int:id>', methods=['GET', 'POST'])
@login_required
def edit_equipment(id):
    """Редактирование оборудования."""
    if check_viewer():
        return redirect(url_for('equipment.list_equipment'))

    eq = execute_query("SELECT * FROM equipment WHERE id = ?", (id,))
    if not eq:
        flash('Оборудование не найдено', 'warning')
        return redirect(url_for('equipment.list_equipment'))
    eq = eq[0]

    laboratories = execute_query("SELECT id, name FROM laboratories ORDER BY name")
    rooms = execute_query("""
        SELECT r.id, r.name, l.name AS laboratory_name
        FROM rooms r
        LEFT JOIN laboratories l ON r.laboratory_id = l.id
        ORDER BY l.name, r.name
    """)

    if request.method == 'POST':
        data = {
            'name': request.form.get('name', '').strip(),
            'category': request.form.get('category', '').strip(),
            'serial_number': request.form.get('serial_number', '').strip(),
            'manufacturer': request.form.get('manufacturer', '').strip(),
            'purchase_date': request.form.get('purchase_date') or None,
            'purchase_price': request.form.get('purchase_price') or None,
            'status': request.form.get('status', 'available'),
            'room_id': request.form.get('room_id', type=int),
            'laboratory_id': request.form.get('laboratory_id', type=int),
            'notes': request.form.get('notes', '').strip(),
            'image_url': request.form.get('image_url', '').strip()
        }

        if not data['name']:
            flash('Название оборудования обязательно', 'danger')
            return render_template(
                'equipment/form.html', equipment=data, laboratories=laboratories,
                rooms=rooms, action='edit'
            )

        try:
            execute_update("""
                UPDATE equipment 
                SET name=?, category=?, serial_number=?, manufacturer=?,
                    purchase_date=?, purchase_price=?, status=?,
                    room_id=?, laboratory_id=?, notes=?, image_url=?
                WHERE id=?
            """, (
                data['name'], data['category'] or None,
                data['serial_number'] or None, data['manufacturer'] or None,
                data['purchase_date'], data['purchase_price'],
                data['status'], data['room_id'], data['laboratory_id'],
                data['notes'] or None, data['image_url'] or None, id
            ))
            flash('Оборудование успешно обновлено', 'success')
            return redirect(url_for('equipment.list_equipment'))
        except Exception as e:
            flash(f'Ошибка при обновлении: {e}', 'danger')

    return render_template(
        'equipment/form.html', equipment=eq, laboratories=laboratories,
        rooms=rooms, action='edit'
    )


@equipment_bp.route('/delete/<int:id>', methods=['POST'])
@login_required
def delete_equipment(id):
    """Удаление оборудования."""
    if check_viewer():
        return redirect(url_for('equipment.list_equipment'))
    try:
        execute_update("DELETE FROM equipment WHERE id = ?", (id,))
        flash('Оборудование успешно удалено', 'success')
    except Exception as e:
        flash(f'Не удалось удалить: {e}', 'danger')
    return redirect(url_for('equipment.list_equipment'))
    # =====================================================================
# МАРШРУТЫ ДЛЯ ИСТОЧНИКОВ ИНФОРМАЦИИ
# =====================================================================

@equipment_bp.route('/<int:id>/sources/add', methods=['GET', 'POST'])
@login_required
def add_source(id):
    """Добавление источника к оборудованию."""
    if check_viewer():
        return redirect(url_for('equipment.view_equipment', id=id))

    eq = execute_query("SELECT id, name FROM equipment WHERE id = ?", (id,))
    if not eq:
        flash('Оборудование не найдено', 'warning')
        return redirect(url_for('equipment.list_equipment'))

    if request.method == 'POST':
        title = request.form.get('title', '').strip()
        url = request.form.get('url', '').strip()
        description = request.form.get('description', '').strip()
        source_type = request.form.get('source_type', 'article')

        if not title or not url:
            flash('Название и URL обязательны', 'danger')
            return render_template('equipment/source_form.html',
                                   equipment=eq[0], source=None, action='add')

        try:
            execute_insert("""
                INSERT INTO equipment_sources (equipment_id, title, url, description, source_type)
                VALUES (?, ?, ?, ?, ?)
            """, (id, title, url, description or None, source_type))
            flash('Источник успешно добавлен', 'success')
            return redirect(url_for('equipment.view_equipment', id=id) + '#sources')
        except Exception as e:
            flash(f'Ошибка при добавлении: {e}', 'danger')

    return render_template('equipment/source_form.html',
                           equipment=eq[0], source=None, action='add')


@equipment_bp.route('/<int:id>/sources/edit/<int:source_id>', methods=['GET', 'POST'])
@login_required
def edit_source(id, source_id):
    """Редактирование источника."""
    if check_viewer():
        return redirect(url_for('equipment.view_equipment', id=id))

    source = execute_query(
        "SELECT * FROM equipment_sources WHERE id = ? AND equipment_id = ?",
        (source_id, id)
    )
    if not source:
        flash('Источник не найден', 'warning')
        return redirect(url_for('equipment.view_equipment', id=id))
    source = source[0]

    eq = execute_query("SELECT id, name FROM equipment WHERE id = ?", (id,))

    if request.method == 'POST':
        title = request.form.get('title', '').strip()
        url = request.form.get('url', '').strip()
        description = request.form.get('description', '').strip()
        source_type = request.form.get('source_type', 'article')

        if not title or not url:
            flash('Название и URL обязательны', 'danger')
            return render_template('equipment/source_form.html',
                                   equipment=eq[0], source=source, action='edit')

        try:
            execute_update("""
                UPDATE equipment_sources 
                SET title=?, url=?, description=?, source_type=?
                WHERE id=?
            """, (title, url, description or None, source_type, source_id))
            flash('Источник успешно обновлён', 'success')
            return redirect(url_for('equipment.view_equipment', id=id) + '#sources')
        except Exception as e:
            flash(f'Ошибка при обновлении: {e}', 'danger')

    return render_template('equipment/source_form.html',
                           equipment=eq[0], source=source, action='edit')


@equipment_bp.route('/<int:id>/sources/delete/<int:source_id>', methods=['POST'])
@login_required
def delete_source(id, source_id):
    """Удаление источника."""
    if check_viewer():
        return redirect(url_for('equipment.view_equipment', id=id))
    try:
        execute_update(
            "DELETE FROM equipment_sources WHERE id = ? AND equipment_id = ?",
            (source_id, id)
        )
        flash('Источник удалён', 'success')
    except Exception as e:
        flash(f'Ошибка: {e}', 'danger')
    return redirect(url_for('equipment.view_equipment', id=id) + '#sources')