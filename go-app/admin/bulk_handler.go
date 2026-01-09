package admin

import (
	"encoding/json"
	"net/http"
	"strings"

	"skiptracing/common"
	"skiptracing/db"
)

// BulkRequest represents a batch processing request
type BulkRequest struct {
	Rows     []BulkRow `json:"rows"`
	Features []string  `json:"features"`
	Consent  bool      `json:"consent"`
}

// BulkRow represents a single row from the Excel file
type BulkRow struct {
	Name     string `json:"name"`
	Phone    string `json:"phone"`
	DOB      string `json:"dob"`
	Email    string `json:"email"`
	Location string `json:"location"`
	PAN      string `json:"pan"`
}

// BulkResult represents results for a single row
type BulkResult struct {
	Input   BulkRow                       `json:"input"`
	Results map[string]map[string]interface{} `json:"results"`
	Errors  map[string]string             `json:"errors"`
}

// HandleBulkProcess handles batch processing of multiple records
func HandleBulkProcess(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}

	var req BulkRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		http.Error(w, "Invalid request body", http.StatusBadRequest)
		return
	}

	if !req.Consent {
		http.Error(w, "Consent is required", http.StatusForbidden)
		return
	}

	if len(req.Rows) == 0 {
		http.Error(w, "No rows to process", http.StatusBadRequest)
		return
	}

	results := make([]BulkResult, len(req.Rows))

	for i, row := range req.Rows {
		result := BulkResult{
			Input:   row,
			Results: make(map[string]map[string]interface{}),
			Errors:  make(map[string]string),
		}

		phone := common.NormalizeMobile(row.Phone)
		name := strings.TrimSpace(row.Name)
		pan := strings.ToUpper(strings.TrimSpace(row.PAN))

		for _, feature := range req.Features {
			switch feature {
			case "lpg":
				if phone == "" {
					result.Errors["lpg"] = "COULD NOT BE FETCHED - INSUFFICIENT DATA (Phone required)"
				} else {
					data := queryLPG(phone)
					if data != nil {
						result.Results["lpg"] = data
					} else {
						result.Errors["lpg"] = "No data found"
					}
				}

			case "upi":
				if phone == "" {
					result.Errors["upi"] = "COULD NOT BE FETCHED - INSUFFICIENT DATA (Phone required)"
				} else {
					data := queryUPI(phone)
					if data != nil {
						result.Results["upi"] = data
					} else {
						result.Errors["upi"] = "No data found"
					}
				}

			case "address":
				if phone == "" {
					result.Errors["address"] = "COULD NOT BE FETCHED - INSUFFICIENT DATA (Phone required)"
				} else {
					data := queryAddress(phone)
					if data != nil {
						result.Results["address"] = data
					} else {
						result.Errors["address"] = "No data found"
					}
				}

			case "employment":
				if phone == "" {
					result.Errors["employment"] = "COULD NOT BE FETCHED - INSUFFICIENT DATA (Phone required)"
				} else {
					data := queryEmployment(phone)
					if data != nil {
						result.Results["employment"] = data
					} else {
						result.Errors["employment"] = "No data found"
					}
				}

			case "skip_tracing":
				if phone == "" {
					result.Errors["skip_tracing"] = "COULD NOT BE FETCHED - INSUFFICIENT DATA (Phone required)"
				} else {
					data := querySkipTracing(phone)
					if data != nil {
						result.Results["skip_tracing"] = data
					} else {
						result.Errors["skip_tracing"] = "No data found"
					}
				}

			case "social_handles":
				if name == "" {
					result.Errors["social_handles"] = "COULD NOT BE FETCHED - INSUFFICIENT DATA (Name required)"
				} else {
					data := querySocialHandles(name, row.Email, phone, row.Location)
					if data != nil {
						result.Results["social_handles"] = data
					} else {
						result.Errors["social_handles"] = "No data found"
					}
				}

			case "pan_mobile":
				if pan == "" {
					result.Errors["pan_mobile"] = "COULD NOT BE FETCHED - INSUFFICIENT DATA (PAN required)"
				} else {
					data := queryPANMobile(pan)
					if data != nil {
						result.Results["pan_mobile"] = data
					} else {
						result.Errors["pan_mobile"] = "No data found"
					}
				}
			}
		}

		results[i] = result
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(results)
}

// Query helper functions
func queryLPG(phone string) map[string]interface{} {
	row := db.DB.QueryRow(`SELECT consumer_id, name, address, provider, status 
		FROM data_lpg_connections l JOIN users u ON l.user_id = u.id WHERE u.mobile = $1 LIMIT 1`, phone)
	var consumerID, name, address, provider, status interface{}
	if err := row.Scan(&consumerID, &name, &address, &provider, &status); err != nil {
		return nil
	}
	return map[string]interface{}{"consumer_id": consumerID, "name": name, "address": address, "provider": provider, "status": status}
}

func queryUPI(phone string) map[string]interface{} {
	row := db.DB.QueryRow(`SELECT upi_id, account_holder_name, bank_name, ifsc_code 
		FROM data_upi_accounts u JOIN users usr ON u.user_id = usr.id WHERE usr.mobile = $1 LIMIT 1`, phone)
	var upiID, holderName, bankName, ifsc interface{}
	if err := row.Scan(&upiID, &holderName, &bankName, &ifsc); err != nil {
		return nil
	}
	return map[string]interface{}{"upi_id": upiID, "account_holder_name": holderName, "bank_name": bankName, "ifsc_code": ifsc}
}

func queryAddress(phone string) map[string]interface{} {
	row := db.DB.QueryRow(`SELECT address, city, state, pincode 
		FROM data_addresses a JOIN users u ON a.user_id = u.id WHERE u.mobile = $1 LIMIT 1`, phone)
	var address, city, state, pincode interface{}
	if err := row.Scan(&address, &city, &state, &pincode); err != nil {
		return nil
	}
	return map[string]interface{}{"address": address, "city": city, "state": state, "pincode": pincode}
}

func queryEmployment(phone string) map[string]interface{} {
	row := db.DB.QueryRow(`SELECT uan, member_name, employer_name, status 
		FROM data_employment_records e JOIN users u ON e.user_id = u.id WHERE u.mobile = $1 LIMIT 1`, phone)
	var uan, memberName, employerName, status interface{}
	if err := row.Scan(&uan, &memberName, &employerName, &status); err != nil {
		return nil
	}
	return map[string]interface{}{"uan": uan, "member_name": memberName, "employer_name": employerName, "status": status}
}

func querySkipTracing(phone string) map[string]interface{} {
	row := db.DB.QueryRow(`SELECT current_address, previous_address, court_record, employment_history, phone_numbers, ecommerce_platforms 
		FROM data_skip_tracing s JOIN users u ON s.user_id = u.id WHERE u.mobile = $1 LIMIT 1`, phone)
	var currAddr, prevAddr, court, empHistory, phones, ecom interface{}
	if err := row.Scan(&currAddr, &prevAddr, &court, &empHistory, &phones, &ecom); err != nil {
		return nil
	}
	return map[string]interface{}{"current_address": currAddr, "previous_address": prevAddr, "court_record": court, "employment_history": empHistory, "phone_numbers": phones, "ecommerce_platforms": ecom}
}

func querySocialHandles(name, email, phone, location string) map[string]interface{} {
	query := `SELECT facebook, instagram, linkedin, twitter FROM data_social_handles WHERE LOWER(name) LIKE LOWER($1)`
	args := []interface{}{"%" + name + "%"}
	
	row := db.DB.QueryRow(query+" LIMIT 1", args...)
	var facebook, instagram, linkedin, twitter interface{}
	if err := row.Scan(&facebook, &instagram, &linkedin, &twitter); err != nil {
		return nil
	}
	return map[string]interface{}{"facebook": facebook, "instagram": instagram, "linkedin": linkedin, "twitter": twitter}
}

func queryPANMobile(pan string) map[string]interface{} {
	row := db.DB.QueryRow(`SELECT pan, full_name, dob, linked_mobile FROM data_pan_profiles WHERE pan = $1 LIMIT 1`, pan)
	var panNum, fullName, dob, mobile interface{}
	if err := row.Scan(&panNum, &fullName, &dob, &mobile); err != nil {
		return nil
	}
	return map[string]interface{}{"pan": panNum, "full_name": fullName, "dob": dob, "linked_mobile": mobile}
}
