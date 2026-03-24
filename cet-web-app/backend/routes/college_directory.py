# routes/college_directory.py

from flask import Blueprint, jsonify, request
import json
import os

college_directory_bp = Blueprint('college_directory', __name__)

_colleges_cache = None

def find_file(filename):
    search_dirs = [
        '.',
        'data',
        'backend',
        'backend/data',
        os.path.join(os.path.dirname(__file__), '..'),
        os.path.join(os.path.dirname(__file__), '..', 'data'),
    ]
    for directory in search_dirs:
        filepath = os.path.join(directory, filename)
        if os.path.exists(filepath):
            return os.path.abspath(filepath)
    return None

def load_college_data():
    global _colleges_cache
    if _colleges_cache is not None:
        return _colleges_cache

    json_path = find_file('colleges_directory.json')
    if not json_path:
        print("❌ colleges_directory.json not found!")
        return None

    with open(json_path, 'r', encoding='utf-8') as f:
        _colleges_cache = json.load(f)

    print(f"✅ Loaded colleges_directory.json: {len(_colleges_cache['colleges'])} colleges")
    return _colleges_cache


@college_directory_bp.route('/colleges/directory', methods=['GET'])
def get_college_directory():
    try:
        data = load_college_data()
        if not data:
            return jsonify({'error': 'College data not available', 'colleges': [], 'cities': [], 'branches': []}), 500

        colleges = data['colleges']
        cities   = data['cities']
        branches = data['branches']

        # Optional filters
        city_filter   = request.args.get('city', '').strip()
        type_filter   = request.args.get('type', '').strip()
        search_filter = request.args.get('search', '').strip().lower()

        if city_filter:
            colleges = [c for c in colleges if c.get('City', '').lower() == city_filter.lower()]
        if type_filter:
            colleges = [c for c in colleges if c.get('type', '').lower() == type_filter.lower()]
        if search_filter:
            colleges = [c for c in colleges if
                        search_filter in c.get('College Name', '').lower() or
                        search_filter in c.get('City', '').lower() or
                        search_filter in str(c.get('College Code', '')).lower()]

        return jsonify({
            'success': True,
            'colleges': colleges,
            'cities': cities,
            'branches': branches,
            'total': len(colleges),
        })

    except Exception as e:
        print(f"❌ /colleges/directory error: {e}")
        return jsonify({'error': str(e), 'colleges': [], 'cities': [], 'branches': []}), 500


@college_directory_bp.route('/colleges/cities', methods=['GET'])
def get_cities():
    try:
        data = load_college_data()
        cities = data['cities'] if data else []
        return jsonify({'success': True, 'cities': cities})
    except Exception as e:
        return jsonify({'error': str(e), 'cities': []}), 500


@college_directory_bp.route('/colleges/branches', methods=['GET'])
def get_branches():
    try:
        data = load_college_data()
        branches = data['branches'] if data else []
        return jsonify({'success': True, 'branches': branches})
    except Exception as e:
        return jsonify({'error': str(e), 'branches': []}), 500