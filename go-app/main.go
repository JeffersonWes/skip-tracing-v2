package main

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"skiptracing/admin"
	"skiptracing/common"
	"skiptracing/config"
	"skiptracing/db"
	"strings"
)

func main() {
	// Load Configuration
	cfg := config.LoadConfig()

	// Connect to Database
	db.Connect(cfg)

	// Setup Router
	http.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		w.Write([]byte("OK"))
	})

	// Admin Routes (Unified)
	http.HandleFunc("/api/admin/users", admin.HandleUsers)
	http.HandleFunc("/api/admin/users/", func(w http.ResponseWriter, r *http.Request) {
		// Distinguish between /api/admin/users/{id}, /api/admin/users/{id}/{feature}, and /api/admin/users/{id}/{feature}/{record_id}
		parts := strings.Split(r.URL.Path, "/")
		if len(parts) == 5 {
			admin.HandleUserDetail(w, r)
		} else if len(parts) >= 6 {
			admin.HandleFeatureAttachment(w, r)
		} else {
			http.Error(w, "Invalid path", http.StatusNotFound)
		}
	})

	// Bulk Processing Route
	http.HandleFunc("/api/bulk/process", admin.HandleBulkProcess)

	// Generic Search API Handler
	handleSearch := func(w http.ResponseWriter, r *http.Request, searchType string) {
		if r.Method != http.MethodPost {
			http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
			return
		}

		var req map[string]interface{}
		if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
			http.Error(w, "Invalid Body", http.StatusBadRequest)
			return
		}

		consent, _ := req["consent"].(bool)
		if !consent {
			http.Error(w, "Consent is required", http.StatusForbidden)
			return
		}

		var mobile, pan string
		if m, ok := req["mobile"].(string); ok {
			mobile = common.NormalizeMobile(m)
		} else if m, ok := req["mobile"].(float64); ok {
			mobile = common.NormalizeMobile(fmt.Sprintf("%.0f", m))
		}
		if p, ok := req["pan"].(string); ok {
			pan = strings.ToUpper(strings.TrimSpace(p))
		}

		var result interface{}
		var err error

		switch searchType {
		case "lpg":
			result, err = searchLPG(mobile)
		case "upi":
			result, err = searchUPI(mobile)
		case "employment":
			result, err = searchEmployment(mobile)
		case "address":
			result, err = searchAddress(mobile)
		case "prefill":
			result, err = searchPrefill(mobile)
		case "pan_mobile":
			result, err = searchPANMobile(pan)
		case "skip_tracing":
			result, err = searchSkipTracing(mobile)
		case "social_handles":
			// Social handles uses multiple optional fields from request
			result, err = searchSocialHandles(req)
		default:
			http.Error(w, "Unknown search type", http.StatusBadRequest)
			return
		}

		if err != nil {
			http.Error(w, fmt.Sprintf("Search failed: %v", err), http.StatusInternalServerError)
			return
		}

		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(result)
	}

	// Feature Search API Routes
	http.HandleFunc("/api/mobile/lpg", func(w http.ResponseWriter, r *http.Request) { handleSearch(w, r, "lpg") })
	http.HandleFunc("/api/mobile/upi", func(w http.ResponseWriter, r *http.Request) { handleSearch(w, r, "upi") })
	http.HandleFunc("/api/mobile/employment", func(w http.ResponseWriter, r *http.Request) { handleSearch(w, r, "employment") })
	http.HandleFunc("/api/mobile/address", func(w http.ResponseWriter, r *http.Request) { handleSearch(w, r, "address") })
	http.HandleFunc("/api/mobile/prefill", func(w http.ResponseWriter, r *http.Request) { handleSearch(w, r, "prefill") })
	http.HandleFunc("/api/mobile/skip-tracing", func(w http.ResponseWriter, r *http.Request) { handleSearch(w, r, "skip_tracing") })
	http.HandleFunc("/api/pan/mobile", func(w http.ResponseWriter, r *http.Request) { handleSearch(w, r, "pan_mobile") })
	http.HandleFunc("/api/social/handles", func(w http.ResponseWriter, r *http.Request) { handleSearch(w, r, "social_handles") })

	// Start Server
	log.Printf("Server starting on port %s...", cfg.ServerPort)
	if err := http.ListenAndServe(":"+cfg.ServerPort, nil); err != nil {
		log.Fatalf("Server failed to start: %v", err)
	}
}

// Search functions
func searchLPG(mobile string) (interface{}, error) {
	rows, err := db.DB.Query(`SELECT l.id, l.consumer_id, l.name, l.address, l.mobile, l.provider, l.status, l.connection_type, l.distributor_code, l.distributor_name, l.distributor_contact 
		FROM data_lpg_connections l JOIN users u ON l.user_id = u.id WHERE u.mobile = $1`, mobile)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return scanToMaps(rows, []string{"id", "consumer_id", "name", "address", "mobile", "provider", "status", "connection_type", "distributor_code", "distributor_name", "distributor_contact"}), nil
}

func searchUPI(mobile string) (interface{}, error) {
	rows, err := db.DB.Query(`SELECT u.upi_id, u.account_holder_name, u.account_type, u.ifsc_code, u.bank_name, u.bank_address 
		FROM data_upi_accounts u JOIN users usr ON u.user_id = usr.id WHERE usr.mobile = $1`, mobile)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return scanToMaps(rows, []string{"upi_id", "account_holder_name", "account_type", "ifsc_code", "bank_name", "bank_address"}), nil
}

func searchEmployment(mobile string) (interface{}, error) {
	rows, err := db.DB.Query(`SELECT e.uan, e.member_name, e.employer_name, e.employer_code, e.date_of_joining, e.status, e.last_contribution_month 
		FROM data_employment_records e JOIN users u ON e.user_id = u.id WHERE u.mobile = $1`, mobile)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return scanToMaps(rows, []string{"uan", "member_name", "employer_name", "employer_code", "date_of_joining", "status", "last_contribution_month"}), nil
}

func searchAddress(mobile string) (interface{}, error) {
	rows, err := db.DB.Query(`SELECT a.address, a.city, a.state, a.pincode, a.reported_date, a.category 
		FROM data_addresses a JOIN users u ON a.user_id = u.id WHERE u.mobile = $1`, mobile)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return scanToMaps(rows, []string{"address", "city", "state", "pincode", "reported_date", "category"}), nil
}

func searchPrefill(mobile string) (interface{}, error) {
	var result = make(map[string]interface{})

	// Get user basic info
	var userID int
	var firstName, lastName, pan, email, gender, dob interface{}
	err := db.DB.QueryRow(`SELECT id, first_name, last_name, pan, email, gender, dob FROM users WHERE mobile = $1`, mobile).
		Scan(&userID, &firstName, &lastName, &pan, &email, &gender, &dob)
	if err != nil {
		return nil, err
	}

	// Get credit profile data
	var creditScore interface{}
	var altMobilesBytes, altEmailsBytes []byte
	db.DB.QueryRow(`SELECT credit_score, alternate_mobiles, alternate_emails FROM data_mobile_profiles WHERE user_id = $1`, userID).
		Scan(&creditScore, &altMobilesBytes, &altEmailsBytes)

	var altMobiles, altEmails string
	if len(altMobilesBytes) > 0 {
		_ = json.Unmarshal(altMobilesBytes, &altMobiles)
	}
	if len(altEmailsBytes) > 0 {
		_ = json.Unmarshal(altEmailsBytes, &altEmails)
	}

	result["profile"] = map[string]interface{}{
		"mobile": mobile, "first_name": firstName, "last_name": lastName, "pan": pan, "email": email, "gender": gender, "dob": dob,
		"credit_score": creditScore, "alternate_mobiles": altMobiles, "alternate_emails": altEmails,
	}

	// Get addresses with reported_date
	rows, _ := db.DB.Query(`SELECT address, city, state, pincode, reported_date, category FROM data_addresses WHERE user_id = $1`, userID)
	defer rows.Close()
	result["addresses"] = scanToMaps(rows, []string{"address", "city", "state", "pincode", "reported_date", "category"})

	return result, nil
}

func searchSkipTracing(mobile string) (interface{}, error) {
	var result = make(map[string]interface{})

	// Get user ID first
	var userID int
	err := db.DB.QueryRow(`SELECT id FROM users WHERE mobile = $1`, mobile).Scan(&userID)
	if err != nil {
		return nil, err
	}

	// Get skip tracing data
	var currentAddress, previousAddress, courtRecord, employmentHistory, ecommerceDeliveryAddress interface{}
	var phoneNumbersBytes, ecommercePlatformsBytes []byte
	err = db.DB.QueryRow(`SELECT current_address, previous_address, court_record, employment_history, 
		phone_numbers, ecommerce_platforms, ecommerce_delivery_address 
		FROM data_skip_tracing WHERE user_id = $1`, userID).
		Scan(&currentAddress, &previousAddress, &courtRecord, &employmentHistory,
			&phoneNumbersBytes, &ecommercePlatformsBytes, &ecommerceDeliveryAddress)
	if err != nil {
		return nil, err
	}

	// Parse JSON arrays - handle both array format ["a","b"] and plain string format "a"
	var phoneNumbers, ecommercePlatforms []string
	if len(phoneNumbersBytes) > 0 {
		phoneStr := string(phoneNumbersBytes)
		if strings.HasPrefix(phoneStr, "[") {
			_ = json.Unmarshal(phoneNumbersBytes, &phoneNumbers)
		} else {
			// Plain string - treat as single item, remove quotes if present
			cleaned := strings.Trim(phoneStr, "\"")
			if cleaned != "" {
				phoneNumbers = []string{cleaned}
			}
		}
	}
	if len(ecommercePlatformsBytes) > 0 {
		ecomStr := string(ecommercePlatformsBytes)
		if strings.HasPrefix(ecomStr, "[") {
			_ = json.Unmarshal(ecommercePlatformsBytes, &ecommercePlatforms)
		} else {
			// Plain string - treat as single item, remove quotes if present
			cleaned := strings.Trim(ecomStr, "\"")
			if cleaned != "" {
				ecommercePlatforms = []string{cleaned}
			}
		}
	}

	result["mobile"] = mobile
	result["current_address"] = currentAddress
	result["previous_address"] = previousAddress
	result["court_record"] = courtRecord
	result["employment_history"] = employmentHistory
	result["phone_numbers"] = phoneNumbers
	result["ecommerce_platforms"] = ecommercePlatforms
	result["ecommerce_delivery_address"] = ecommerceDeliveryAddress

	return result, nil
}

func searchPANMobile(pan string) (interface{}, error) {
	var fullName, dob, linkedMobile interface{}
	err := db.DB.QueryRow(`SELECT full_name, dob, linked_mobile FROM data_pan_profiles WHERE pan = $1`, pan).
		Scan(&fullName, &dob, &linkedMobile)
	if err != nil {
		return nil, err
	}
	return map[string]interface{}{
		"pan": pan, "full_name": fullName, "dob": dob, "linked_mobile": linkedMobile,
	}, nil
}

// Helper to scan rows to map slice
func scanToMaps(rows interface {
	Next() bool
	Scan(...interface{}) error
	Columns() ([]string, error)
}, fields []string) []map[string]interface{} {
	var results []map[string]interface{}
	values := make([]interface{}, len(fields))
	valuePtrs := make([]interface{}, len(fields))
	for i := range values {
		valuePtrs[i] = &values[i]
	}
	for rows.Next() {
		rows.Scan(valuePtrs...)
		m := make(map[string]interface{})
		for i, f := range fields {
			m[f] = values[i]
		}
		results = append(results, m)
	}
	if results == nil {
		return []map[string]interface{}{}
	}
	return results
}

func searchSocialHandles(req map[string]interface{}) (interface{}, error) {
	// Get name (required)
	name, ok := req["name"].(string)
	if !ok || strings.TrimSpace(name) == "" {
		return nil, fmt.Errorf("name is required")
	}
	name = strings.TrimSpace(name)

	// Build dynamic query with optional filters
	query := `SELECT name, dob, location, number, email, facebook, instagram, linkedin, twitter 
		FROM data_social_handles WHERE LOWER(name) LIKE LOWER($1)`
	args := []interface{}{"%" + name + "%"}
	argCount := 1

	// Optional: email
	if email, ok := req["email"].(string); ok && email != "" {
		argCount++
		query += fmt.Sprintf(" AND LOWER(email) = LOWER($%d)", argCount)
		args = append(args, strings.TrimSpace(email))
	}

	// Optional: number
	if number, ok := req["number"].(string); ok && number != "" {
		argCount++
		query += fmt.Sprintf(" AND number = $%d", argCount)
		args = append(args, common.NormalizeMobile(number))
	}

	// Optional: location
	if location, ok := req["location"].(string); ok && location != "" {
		argCount++
		query += fmt.Sprintf(" AND LOWER(location) LIKE LOWER($%d)", argCount)
		args = append(args, "%"+strings.TrimSpace(location)+"%")
	}

	query += " LIMIT 10"

	rows, err := db.DB.Query(query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var results []map[string]interface{}
	for rows.Next() {
		var rName, rLocation, rNumber, rEmail, facebook, instagram, linkedin, twitter interface{}
		var rDob interface{}
		err := rows.Scan(&rName, &rDob, &rLocation, &rNumber, &rEmail, &facebook, &instagram, &linkedin, &twitter)
		if err != nil {
			continue
		}
		results = append(results, map[string]interface{}{
			"name":      rName,
			"dob":       rDob,
			"location":  rLocation,
			"number":    rNumber,
			"email":     rEmail,
			"facebook":  facebook,
			"instagram": instagram,
			"linkedin":  linkedin,
			"twitter":   twitter,
		})
	}

	if len(results) == 0 {
		return nil, fmt.Errorf("no social handles found for: %s", name)
	}

	// Return first match or all matches
	if len(results) == 1 {
		return results[0], nil
	}
	return results, nil
}
