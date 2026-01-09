package admin

import (
	"encoding/json"
	"net/http"
	"skiptracing/db"
	"strconv"
	"strings"
)

// HandleFeatureAttachment handles GET/POST/PUT/DELETE for attaching features to a user
// Path: /api/admin/users/{id}/{feature} or /api/admin/users/{id}/{feature}/{record_id}
func HandleFeatureAttachment(w http.ResponseWriter, r *http.Request) {
	parts := strings.Split(r.URL.Path, "/")
	// /api/admin/users/{id}/{feature} -> parts: ["", "api", "admin", "users", "{id}", "{feature}"]
	// /api/admin/users/{id}/{feature}/{record_id} -> parts: ["", "api", "admin", "users", "{id}", "{feature}", "{record_id}"]
	if len(parts) < 6 {
		http.Error(w, "Invalid path", http.StatusBadRequest)
		return
	}
	userIDStr := parts[4]
	feature := parts[5]

	userID, err := strconv.Atoi(userIDStr)
	if err != nil {
		http.Error(w, "Invalid User ID", http.StatusBadRequest)
		return
	}

	// Check if record_id is present (for PUT/DELETE)
	var recordID int
	if len(parts) == 7 {
		recordID, _ = strconv.Atoi(parts[6])
	}

	switch r.Method {
	case http.MethodGet:
		getFeatureData(w, r, userID, feature)
	case http.MethodPost:
		addFeatureData(w, r, userID, feature)
	case http.MethodPut:
		updateFeatureData(w, r, userID, feature, recordID)
	case http.MethodDelete:
		deleteFeatureData(w, r, userID, feature, recordID)
	default:
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
	}
}

func getFeatureData(w http.ResponseWriter, r *http.Request, userID int, feature string) {
	var query string
	switch feature {
	case "lpg":
		query = "SELECT id, consumer_id, name, address, provider, status, distributor_code, distributor_name, distributor_contact FROM data_lpg_connections WHERE user_id = $1"
	case "upi":
		query = "SELECT id, upi_id, account_holder_name, account_type, ifsc_code, bank_name, bank_address FROM data_upi_accounts WHERE user_id = $1"
	case "employment":
		query = "SELECT id, uan, member_name, employer_name, employer_code, date_of_joining, status, last_contribution_month FROM data_employment_records WHERE user_id = $1"
	case "address":
		query = "SELECT id, address, city, state, pincode, reported_date, category FROM data_addresses WHERE user_id = $1"
	case "pan":
		query = "SELECT id, pan, full_name, dob, linked_mobile FROM data_pan_profiles WHERE user_id = $1"
	case "credit":
		query = "SELECT id, credit_score, alternate_mobiles, alternate_emails FROM data_mobile_profiles WHERE user_id = $1"
	case "skip_tracing":
		query = "SELECT id, current_address, previous_address, court_record, employment_history, phone_numbers, ecommerce_platforms, ecommerce_delivery_address FROM data_skip_tracing WHERE user_id = $1"
	case "social_handles":
		query = "SELECT id, name, dob, location, number, email, facebook, instagram, linkedin, twitter FROM data_social_handles WHERE user_id = $1"
	default:
		http.Error(w, "Unknown feature", http.StatusNotFound)
		return
	}

	rows, err := db.DB.Query(query, userID)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	defer rows.Close()

	results := scanFeatureRows(rows, feature)
	if results == nil {
		results = []map[string]interface{}{}
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(results)
}

func addFeatureData(w http.ResponseWriter, r *http.Request, userID int, feature string) {
	var req map[string]interface{}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		http.Error(w, "Invalid Body", http.StatusBadRequest)
		return
	}

	var query string
	var args []interface{}

	switch feature {
	case "lpg":
		query = `INSERT INTO data_lpg_connections (user_id, mobile, consumer_id, name, address, provider, status, distributor_code, distributor_name, distributor_contact)
		         VALUES ($1, (SELECT mobile FROM users WHERE id=$1), $2, $3, $4, $5, $6, $7, $8, $9)`
		args = []interface{}{userID, req["consumer_id"], req["name"], req["address"], req["provider"], req["status"], req["distributor_code"], req["distributor_name"], req["distributor_contact"]}
	case "upi":
		query = `INSERT INTO data_upi_accounts (user_id, mobile, upi_id, account_holder_name, account_type, ifsc_code, bank_name, bank_address)
		         VALUES ($1, (SELECT mobile FROM users WHERE id=$1), $2, $3, $4, $5, $6, $7)`
		args = []interface{}{userID, req["upi_id"], req["account_holder_name"], req["account_type"], req["ifsc_code"], req["bank_name"], req["bank_address"]}
	case "employment":
		query = `INSERT INTO data_employment_records (user_id, mobile, uan, member_name, employer_name, employer_code, date_of_joining, status, last_contribution_month)
		         VALUES ($1, (SELECT mobile FROM users WHERE id=$1), $2, $3, $4, $5, $6, $7, $8)`
		args = []interface{}{userID, req["uan"], req["member_name"], req["employer_name"], req["employer_code"], req["date_of_joining"], req["status"], req["last_contribution_month"]}
	case "address":
		query = `INSERT INTO data_addresses (user_id, address, city, state, pincode, reported_date, category)
		         VALUES ($1, $2, $3, $4, $5, $6, $7)`
		args = []interface{}{userID, req["address"], req["city"], req["state"], req["pincode"], req["reported_date"], req["category"]}
	case "pan":
		query = `INSERT INTO data_pan_profiles (user_id, pan, full_name, dob, linked_mobile)
		         VALUES ($1, $2, $3, $4, (SELECT mobile FROM users WHERE id=$1))`
		args = []interface{}{userID, req["pan"], req["full_name"], req["dob"]}
	case "credit":
		// Upsert for credit profile since it's typically one per user
		altMobiles, _ := json.Marshal(req["alternate_mobiles"])
		altEmails, _ := json.Marshal(req["alternate_emails"])
		query = `INSERT INTO data_mobile_profiles (user_id, mobile, credit_score, alternate_mobiles, alternate_emails)
		         VALUES ($1, (SELECT mobile FROM users WHERE id=$1), $2, $3, $4)
		         ON CONFLICT (mobile) DO UPDATE SET credit_score=$2, alternate_mobiles=$3, alternate_emails=$4`
		args = []interface{}{userID, req["credit_score"], string(altMobiles), string(altEmails)}
	case "skip_tracing":
		// Convert comma-separated strings to JSON arrays
		var phoneNumbersArr, ecommercePlatformsArr []string
		if phoneStr, ok := req["phone_numbers"].(string); ok && phoneStr != "" {
			for _, p := range strings.Split(phoneStr, ",") {
				phoneNumbersArr = append(phoneNumbersArr, strings.TrimSpace(p))
			}
		}
		if ecomStr, ok := req["ecommerce_platforms"].(string); ok && ecomStr != "" {
			for _, e := range strings.Split(ecomStr, ",") {
				ecommercePlatformsArr = append(ecommercePlatformsArr, strings.TrimSpace(e))
			}
		}
		phoneNumbers, _ := json.Marshal(phoneNumbersArr)
		ecommercePlatforms, _ := json.Marshal(ecommercePlatformsArr)
		query = `INSERT INTO data_skip_tracing (user_id, current_address, previous_address, court_record, employment_history, phone_numbers, ecommerce_platforms, ecommerce_delivery_address)
		         VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`
		args = []interface{}{userID, req["current_address"], req["previous_address"], req["court_record"], req["employment_history"], string(phoneNumbers), string(ecommercePlatforms), req["ecommerce_delivery_address"]}
	case "social_handles":
		query = `INSERT INTO data_social_handles (user_id, name, dob, location, number, email, facebook, instagram, linkedin, twitter)
		         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)`
		args = []interface{}{userID, req["name"], req["dob"], req["location"], req["number"], req["email"], req["facebook"], req["instagram"], req["linkedin"], req["twitter"]}
	default:
		http.Error(w, "Unknown feature", http.StatusNotFound)
		return
	}

	_, err := db.DB.Exec(query, args...)
	if err != nil {
		if strings.Contains(err.Error(), "duplicate key") {
			http.Error(w, "Record already exists (duplicate key)", http.StatusConflict)
			return
		}
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	w.WriteHeader(http.StatusCreated)
}

func updateFeatureData(w http.ResponseWriter, r *http.Request, userID int, feature string, recordID int) {
	if recordID == 0 {
		http.Error(w, "Record ID required for update", http.StatusBadRequest)
		return
	}

	var req map[string]interface{}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		http.Error(w, "Invalid Body", http.StatusBadRequest)
		return
	}

	var query string
	var args []interface{}

	switch feature {
	case "lpg":
		query = `UPDATE data_lpg_connections SET consumer_id=$1, name=$2, address=$3, provider=$4, status=$5, distributor_code=$6, distributor_name=$7, distributor_contact=$8 WHERE id=$9 AND user_id=$10`
		args = []interface{}{req["consumer_id"], req["name"], req["address"], req["provider"], req["status"], req["distributor_code"], req["distributor_name"], req["distributor_contact"], recordID, userID}
	case "upi":
		query = `UPDATE data_upi_accounts SET upi_id=$1, account_holder_name=$2, account_type=$3, ifsc_code=$4, bank_name=$5, bank_address=$6 WHERE id=$7 AND user_id=$8`
		args = []interface{}{req["upi_id"], req["account_holder_name"], req["account_type"], req["ifsc_code"], req["bank_name"], req["bank_address"], recordID, userID}
	case "employment":
		query = `UPDATE data_employment_records SET uan=$1, member_name=$2, employer_name=$3, employer_code=$4, date_of_joining=$5, status=$6, last_contribution_month=$7 WHERE id=$8 AND user_id=$9`
		args = []interface{}{req["uan"], req["member_name"], req["employer_name"], req["employer_code"], req["date_of_joining"], req["status"], req["last_contribution_month"], recordID, userID}
	case "address":
		query = `UPDATE data_addresses SET address=$1, city=$2, state=$3, pincode=$4, reported_date=$5, category=$6 WHERE id=$7 AND user_id=$8`
		args = []interface{}{req["address"], req["city"], req["state"], req["pincode"], req["reported_date"], req["category"], recordID, userID}
	case "pan":
		query = `UPDATE data_pan_profiles SET pan=$1, full_name=$2, dob=$3 WHERE id=$4 AND user_id=$5`
		args = []interface{}{req["pan"], req["full_name"], req["dob"], recordID, userID}
	case "credit":
		altMobiles, _ := json.Marshal(req["alternate_mobiles"])
		altEmails, _ := json.Marshal(req["alternate_emails"])
		query = `UPDATE data_mobile_profiles SET credit_score=$1, alternate_mobiles=$2, alternate_emails=$3 WHERE id=$4 AND user_id=$5`
		args = []interface{}{req["credit_score"], string(altMobiles), string(altEmails), recordID, userID}
	case "skip_tracing":
		// Convert comma-separated strings to JSON arrays
		var phoneNumbersArr, ecommercePlatformsArr []string
		if phoneStr, ok := req["phone_numbers"].(string); ok && phoneStr != "" {
			for _, p := range strings.Split(phoneStr, ",") {
				phoneNumbersArr = append(phoneNumbersArr, strings.TrimSpace(p))
			}
		}
		if ecomStr, ok := req["ecommerce_platforms"].(string); ok && ecomStr != "" {
			for _, e := range strings.Split(ecomStr, ",") {
				ecommercePlatformsArr = append(ecommercePlatformsArr, strings.TrimSpace(e))
			}
		}
		phoneNumbers, _ := json.Marshal(phoneNumbersArr)
		ecommercePlatforms, _ := json.Marshal(ecommercePlatformsArr)
		query = `UPDATE data_skip_tracing SET current_address=$1, previous_address=$2, court_record=$3, employment_history=$4, phone_numbers=$5, ecommerce_platforms=$6, ecommerce_delivery_address=$7, updated_at=CURRENT_TIMESTAMP WHERE id=$8 AND user_id=$9`
		args = []interface{}{req["current_address"], req["previous_address"], req["court_record"], req["employment_history"], string(phoneNumbers), string(ecommercePlatforms), req["ecommerce_delivery_address"], recordID, userID}
	case "social_handles":
		query = `UPDATE data_social_handles SET name=$1, dob=$2, location=$3, number=$4, email=$5, facebook=$6, instagram=$7, linkedin=$8, twitter=$9, updated_at=CURRENT_TIMESTAMP WHERE id=$10 AND user_id=$11`
		args = []interface{}{req["name"], req["dob"], req["location"], req["number"], req["email"], req["facebook"], req["instagram"], req["linkedin"], req["twitter"], recordID, userID}
	default:
		http.Error(w, "Unknown feature or update not supported", http.StatusNotFound)
		return
	}

	_, err := db.DB.Exec(query, args...)
	if err != nil {
		if strings.Contains(err.Error(), "duplicate key") {
			http.Error(w, "Record already exists (duplicate key)", http.StatusConflict)
			return
		}
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	w.WriteHeader(http.StatusOK)
}

func deleteFeatureData(w http.ResponseWriter, r *http.Request, userID int, feature string, recordID int) {
	if recordID == 0 {
		http.Error(w, "Record ID required for delete", http.StatusBadRequest)
		return
	}

	var query string
	switch feature {
	case "lpg":
		query = "DELETE FROM data_lpg_connections WHERE id=$1 AND user_id=$2"
	case "upi":
		query = "DELETE FROM data_upi_accounts WHERE id=$1 AND user_id=$2"
	case "employment":
		query = "DELETE FROM data_employment_records WHERE id=$1 AND user_id=$2"
	case "address":
		query = "DELETE FROM data_addresses WHERE id=$1 AND user_id=$2"
	case "pan":
		query = "DELETE FROM data_pan_profiles WHERE id=$1 AND user_id=$2"
	case "credit":
		query = "DELETE FROM data_mobile_profiles WHERE id=$1 AND user_id=$2"
	case "skip_tracing":
		query = "DELETE FROM data_skip_tracing WHERE id=$1 AND user_id=$2"
	case "social_handles":
		query = "DELETE FROM data_social_handles WHERE id=$1 AND user_id=$2"
	default:
		http.Error(w, "Unknown feature", http.StatusNotFound)
		return
	}

	_, err := db.DB.Exec(query, recordID, userID)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	w.WriteHeader(http.StatusNoContent)
}

// Helper to scan rows based on feature type
func scanFeatureRows(rows interface {
	Next() bool
	Scan(...interface{}) error
}, feature string) []map[string]interface{} {
	var results []map[string]interface{}

	for rows.Next() {
		result := make(map[string]interface{})
		switch feature {
		case "lpg":
			var id int
			var cid, name, addr, prov, status, dcode, dname, dcontact interface{}
			rows.Scan(&id, &cid, &name, &addr, &prov, &status, &dcode, &dname, &dcontact)
			result = map[string]interface{}{"id": id, "consumer_id": cid, "name": name, "address": addr, "provider": prov, "status": status, "distributor_code": dcode, "distributor_name": dname, "distributor_contact": dcontact}
		case "upi":
			var id int
			var upiID, holder, accType, ifsc, bank, bankAddr interface{}
			rows.Scan(&id, &upiID, &holder, &accType, &ifsc, &bank, &bankAddr)
			result = map[string]interface{}{"id": id, "upi_id": upiID, "account_holder_name": holder, "account_type": accType, "ifsc_code": ifsc, "bank_name": bank, "bank_address": bankAddr}
		case "employment":
			var id int
			var uan, member, employer, empCode, doj, status, lastContrib interface{}
			rows.Scan(&id, &uan, &member, &employer, &empCode, &doj, &status, &lastContrib)
			result = map[string]interface{}{"id": id, "uan": uan, "member_name": member, "employer_name": employer, "employer_code": empCode, "date_of_joining": doj, "status": status, "last_contribution_month": lastContrib}
		case "address":
			var id int
			var addr, city, state, pincode, reportDate, category interface{}
			rows.Scan(&id, &addr, &city, &state, &pincode, &reportDate, &category)
			result = map[string]interface{}{"id": id, "address": addr, "city": city, "state": state, "pincode": pincode, "reported_date": reportDate, "category": category}
		case "pan":
			var id int
			var pan, fullName, dob, linkedMobile interface{}
			rows.Scan(&id, &pan, &fullName, &dob, &linkedMobile)
			result = map[string]interface{}{"id": id, "pan": pan, "full_name": fullName, "dob": dob, "linked_mobile": linkedMobile}
		case "credit":
			var id int
			var score interface{}
			var altMobilesBytes, altEmailsBytes []byte
			rows.Scan(&id, &score, &altMobilesBytes, &altEmailsBytes)

			var altMobiles, altEmails string
			if len(altMobilesBytes) > 0 {
				_ = json.Unmarshal(altMobilesBytes, &altMobiles)
			}
			if len(altEmailsBytes) > 0 {
				_ = json.Unmarshal(altEmailsBytes, &altEmails)
			}

			result = map[string]interface{}{"id": id, "credit_score": score, "alternate_mobiles": altMobiles, "alternate_emails": altEmails}
		case "skip_tracing":
			var id int
			var currentAddr, prevAddr, courtRecord, empHistory, ecomDeliveryAddr interface{}
			var phoneNumbersBytes, ecommercePlatformsBytes []byte
			rows.Scan(&id, &currentAddr, &prevAddr, &courtRecord, &empHistory, &phoneNumbersBytes, &ecommercePlatformsBytes, &ecomDeliveryAddr)

			// Parse phone_numbers - handle both array and string formats
			var phoneNumbersStr string
			if len(phoneNumbersBytes) > 0 {
				raw := string(phoneNumbersBytes)
				if strings.HasPrefix(raw, "[") {
					var arr []string
					_ = json.Unmarshal(phoneNumbersBytes, &arr)
					phoneNumbersStr = strings.Join(arr, ", ")
				} else {
					phoneNumbersStr = strings.Trim(raw, "\"")
				}
			}

			// Parse ecommerce_platforms - handle both array and string formats
			var ecommercePlatformsStr string
			if len(ecommercePlatformsBytes) > 0 {
				raw := string(ecommercePlatformsBytes)
				if strings.HasPrefix(raw, "[") {
					var arr []string
					_ = json.Unmarshal(ecommercePlatformsBytes, &arr)
					ecommercePlatformsStr = strings.Join(arr, ", ")
				} else {
					ecommercePlatformsStr = strings.Trim(raw, "\"")
				}
			}

			result = map[string]interface{}{
				"id": id, "current_address": currentAddr, "previous_address": prevAddr, 
				"court_record": courtRecord, "employment_history": empHistory,
				"phone_numbers": phoneNumbersStr, "ecommerce_platforms": ecommercePlatformsStr, 
				"ecommerce_delivery_address": ecomDeliveryAddr,
			}
		case "social_handles":
			var id int
			var name, dob, location, number, email, facebook, instagram, linkedin, twitter interface{}
			rows.Scan(&id, &name, &dob, &location, &number, &email, &facebook, &instagram, &linkedin, &twitter)
			result = map[string]interface{}{
				"id": id, "name": name, "dob": dob, "location": location, "number": number,
				"email": email, "facebook": facebook, "instagram": instagram, "linkedin": linkedin, "twitter": twitter,
			}
		}
		results = append(results, result)
	}
	return results
}
