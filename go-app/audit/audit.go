package audit

import (
	"encoding/json"
	"log"
	"skiptracing/db"
)

func LogAction(checkID, action, performedBy string, details interface{}) {
	detailsJSON, err := json.Marshal(details)
	if err != nil {
		log.Printf("Failed to marshal audit details: %v", err)
		detailsJSON = []byte("{}")
	}

	query := `INSERT INTO audit_logs (check_id, action, performed_by, details) VALUES ($1, $2, $3, $4)`
	_, err = db.GetDB().Exec(query, checkID, action, performedBy, detailsJSON)
	if err != nil {
		log.Printf("Failed to insert audit log: %v", err)
	}
}
