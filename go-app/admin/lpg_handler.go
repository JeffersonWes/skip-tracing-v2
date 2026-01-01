package admin

import (
	"encoding/json"
	"net/http"
	"skiptracing/db"
	"skiptracing/features/mobile_lpg"
)

func HandleLPGData(w http.ResponseWriter, r *http.Request) {
	switch r.Method {
	case http.MethodGet:
		listLPGData(w, r)
	case http.MethodPost:
		createLPGData(w, r)
	default:
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
	}
}

func listLPGData(w http.ResponseWriter, r *http.Request) {
	// Simple list all for admin
	rows, err := db.GetDB().Query("SELECT id, mobile, name, provider, status FROM data_lpg_connections ORDER BY id DESC")
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	defer rows.Close()

	var results []map[string]interface{}
	for rows.Next() {
		var id int
		var mobile, name, provider, status string
		if err := rows.Scan(&id, &mobile, &name, &provider, &status); err != nil {
			continue
		}
		results = append(results, map[string]interface{}{
			"id":       id,
			"mobile":   mobile,
			"name":     name,
			"provider": provider,
			"status":   status,
		})
	}
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(results)
}

func createLPGData(w http.ResponseWriter, r *http.Request) {
	var input mobile_lpg.LPGConnection
	if err := json.NewDecoder(r.Body).Decode(&input); err != nil {
		http.Error(w, "Invalid body", http.StatusBadRequest)
		return
	}

	query := `INSERT INTO data_lpg_connections (mobile, name, address, status, provider, connection_type, distributor_code, distributor_name, distributor_contact)
			  VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)`

	_, err := db.GetDB().Exec(query, input.Mobile, input.Name, input.Address, input.Status, input.Provider, input.ConnectionType, input.DistributorCode, input.DistributorName, input.DistributorContact)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	w.WriteHeader(http.StatusCreated)
}
