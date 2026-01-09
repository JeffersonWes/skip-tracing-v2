from flask import Flask, render_template, request, jsonify, redirect, Response
import requests
import json
import uuid
import io

app = Flask(__name__)
# Minimal config
BACKEND_URL = "http://localhost:8080/api"

@app.route('/')
def index():
    return render_template('index.html')

# Bulk Lookup Routes
@app.route('/bulk')
def bulk_lookup():
    return render_template('bulk_lookup.html')

@app.route('/bulk/process', methods=['POST'])
def bulk_process():
    """Process bulk lookup request and return Excel file."""
    try:
        data = request.json
        
        # Call Go backend bulk process API
        resp = requests.post(f"{BACKEND_URL}/bulk/process", json=data)
        
        if resp.status_code != 200:
            return jsonify({"error": resp.text}), resp.status_code
        
        results = resp.json()
        
        # Generate Excel output using openpyxl
        from openpyxl import Workbook
        from openpyxl.styles import Font, PatternFill
        
        wb = Workbook()
        ws = wb.active
        ws.title = "Bulk Lookup Results"
        
        # Define headers based on selected features
        features = data.get('features', [])
        base_headers = ['Name', 'Phone', 'DOB', 'Email', 'Location', 'PAN']
        
        feature_headers = {
            'lpg': ['LPG_Consumer_ID', 'LPG_Name', 'LPG_Address', 'LPG_Provider', 'LPG_Status'],
            'upi': ['UPI_ID', 'UPI_Holder', 'UPI_Bank', 'UPI_IFSC'],
            'address': ['Addr_Address', 'Addr_City', 'Addr_State', 'Addr_Pincode'],
            'employment': ['Emp_UAN', 'Emp_Name', 'Emp_Employer', 'Emp_Status'],
            'skip_tracing': ['Skip_CurrAddr', 'Skip_PrevAddr', 'Skip_Court', 'Skip_EmpHistory'],
            'social_handles': ['Social_Facebook', 'Social_Instagram', 'Social_LinkedIn', 'Social_Twitter'],
            'pan_mobile': ['PAN_Number', 'PAN_Name', 'PAN_DOB', 'PAN_Mobile']
        }
        
        # Build header row
        headers = base_headers.copy()
        for feat in features:
            if feat in feature_headers:
                headers.extend(feature_headers[feat])
        
        # Write headers with styling
        header_fill = PatternFill(start_color="4F81BD", end_color="4F81BD", fill_type="solid")
        header_font = Font(color="FFFFFF", bold=True)
        for col, header in enumerate(headers, 1):
            cell = ws.cell(row=1, column=col, value=header)
            cell.fill = header_fill
            cell.font = header_font
        
        # Write data rows
        error_fill = PatternFill(start_color="FFC7CE", end_color="FFC7CE", fill_type="solid")
        
        for row_idx, result in enumerate(results, 2):
            inp = result.get('input', {})
            res = result.get('results', {})
            errs = result.get('errors', {})
            
            # Base columns
            ws.cell(row=row_idx, column=1, value=inp.get('name', ''))
            ws.cell(row=row_idx, column=2, value=inp.get('phone', ''))
            ws.cell(row=row_idx, column=3, value=inp.get('dob', ''))
            ws.cell(row=row_idx, column=4, value=inp.get('email', ''))
            ws.cell(row=row_idx, column=5, value=inp.get('location', ''))
            ws.cell(row=row_idx, column=6, value=inp.get('pan', ''))
            
            col = 7
            for feat in features:
                if feat in feature_headers:
                    if feat in errs:
                        # Write error message and fill red
                        for _ in feature_headers[feat]:
                            cell = ws.cell(row=row_idx, column=col, value=errs[feat])
                            cell.fill = error_fill
                            col += 1
                    elif feat in res:
                        data_map = res[feat]
                        if feat == 'lpg':
                            ws.cell(row=row_idx, column=col, value=data_map.get('consumer_id', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('name', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('address', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('provider', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('status', '')); col += 1
                        elif feat == 'upi':
                            ws.cell(row=row_idx, column=col, value=data_map.get('upi_id', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('account_holder_name', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('bank_name', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('ifsc_code', '')); col += 1
                        elif feat == 'address':
                            ws.cell(row=row_idx, column=col, value=data_map.get('address', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('city', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('state', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('pincode', '')); col += 1
                        elif feat == 'employment':
                            ws.cell(row=row_idx, column=col, value=data_map.get('uan', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('member_name', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('employer_name', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('status', '')); col += 1
                        elif feat == 'skip_tracing':
                            ws.cell(row=row_idx, column=col, value=data_map.get('current_address', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('previous_address', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('court_record', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('employment_history', '')); col += 1
                        elif feat == 'social_handles':
                            ws.cell(row=row_idx, column=col, value=data_map.get('facebook', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('instagram', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('linkedin', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('twitter', '')); col += 1
                        elif feat == 'pan_mobile':
                            ws.cell(row=row_idx, column=col, value=data_map.get('pan', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('full_name', '')); col += 1
                            ws.cell(row=row_idx, column=col, value=str(data_map.get('dob', ''))); col += 1
                            ws.cell(row=row_idx, column=col, value=data_map.get('linked_mobile', '')); col += 1
                    else:
                        for _ in feature_headers[feat]:
                            ws.cell(row=row_idx, column=col, value='No data'); col += 1
        
        # Save to bytes
        output = io.BytesIO()
        wb.save(output)
        output.seek(0)
        
        return Response(
            output.getvalue(),
            mimetype='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            headers={'Content-Disposition': 'attachment; filename=bulk_lookup_results.xlsx'}
        )
        
    except Exception as e:
        return jsonify({"error": str(e)}), 500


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
