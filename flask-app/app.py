from flask import Flask, render_template, request, jsonify, redirect
import requests
import json
import uuid

app = Flask(__name__)
# Minimal config
BACKEND_URL = "http://localhost:8080/api"

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/mobile/lpg')
def mobile_lpg():
    return render_template('mobile_lpg.html')

# API Proxy for Feature 1
@app.route('/proxy/mobile/lpg', methods=['POST'])
def proxy_mobile_lpg():
    return proxy_generic('mobile/lpg')

@app.route('/proxy/mobile/prefill', methods=['POST'])
def proxy_mobile_prefill():
    return proxy_generic('mobile/prefill')

@app.route('/proxy/mobile/employment', methods=['POST'])
def proxy_mobile_employment():
    return proxy_generic('mobile/employment')

@app.route('/proxy/mobile/address', methods=['POST'])
def proxy_mobile_address():
    return proxy_generic('mobile/address')

@app.route('/proxy/mobile/upi', methods=['POST'])
def proxy_mobile_upi():
    return proxy_generic('mobile/upi')

@app.route('/proxy/pan/mobile', methods=['POST'])
def proxy_pan_mobile():
    return proxy_generic('pan/mobile')

@app.route('/proxy/mobile/skip-tracing', methods=['POST'])
def proxy_mobile_skip_tracing():
    return proxy_generic('mobile/skip-tracing')

def proxy_generic(endpoint):
    data = request.json
    if 'check_id' not in data:
        data['check_id'] = str(uuid.uuid4())
    
    try:
        resp = requests.post(f"{BACKEND_URL}/{endpoint}", json=data)
        return (resp.content, resp.status_code, resp.headers.items())
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route('/mobile/prefill')
def mobile_prefill():
    return render_template('mobile_prefill.html')

@app.route('/mobile/employment')
def mobile_employment():
    return render_template('mobile_employment.html')

@app.route('/mobile/address')
def mobile_address():
    return render_template('mobile_address.html')

@app.route('/mobile/upi')
def mobile_upi():
    return render_template('mobile_upi.html')

@app.route('/pan/mobile')
def pan_mobile():
    return render_template('pan_mobile.html')

@app.route('/mobile/skip-tracing')
def mobile_skip_tracing():
    return render_template('mobile_skip_tracing.html')

@app.route('/proxy/social/handles', methods=['POST'])
def proxy_social_handles():
    return proxy_generic('social/handles')

@app.route('/social/handles')
def social_handles():
    return render_template('social_handles.html')

@app.route('/admin')
def admin_dashboard():
    # Redirect to users list as main dashboard
    return redirect('/admin/users')

@app.route('/admin/users')
def admin_users():
    return render_template('admin_users.html')

@app.route('/admin/users/<int:user_id>')
def admin_user_detail(user_id):
    return render_template('admin_user_detail.html')

# Admin API Proxies
@app.route('/proxy/admin/users', methods=['GET', 'POST'])
def proxy_admin_users():
    if request.method == 'GET':
        resp = requests.get(f"{BACKEND_URL}/admin/users")
    else:
        resp = requests.post(f"{BACKEND_URL}/admin/users", json=request.json)
    return (resp.content, resp.status_code, resp.headers.items())

@app.route('/proxy/admin/users/<int:user_id>', methods=['GET', 'PUT', 'DELETE'])
def proxy_admin_user_detail(user_id):
    url = f"{BACKEND_URL}/admin/users/{user_id}"
    if request.method == 'GET':
        resp = requests.get(url)
    elif request.method == 'PUT':
        resp = requests.put(url, json=request.json)
    elif request.method == 'DELETE':
        resp = requests.delete(url)
    return (resp.content, resp.status_code, resp.headers.items())

@app.route('/proxy/admin/users/<int:user_id>/<feature>', methods=['GET', 'POST'])
@app.route('/proxy/admin/users/<int:user_id>/<feature>/<int:record_id>', methods=['PUT', 'DELETE'])
def proxy_admin_feature(user_id, feature, record_id=None):
    if record_id:
        url = f"{BACKEND_URL}/admin/users/{user_id}/{feature}/{record_id}"
    else:
        url = f"{BACKEND_URL}/admin/users/{user_id}/{feature}"
    
    if request.method == 'GET':
        resp = requests.get(url)
    elif request.method == 'POST':
        resp = requests.post(url, json=request.json)
    elif request.method == 'PUT':
        resp = requests.put(url, json=request.json)
    elif request.method == 'DELETE':
        resp = requests.delete(url)
    return (resp.content, resp.status_code, resp.headers.items())

if __name__ == '__main__':
    app.run(debug=True, port=5000)
