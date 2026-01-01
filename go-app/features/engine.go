package features

import (
	"encoding/json"
	"fmt"
	"log"
	"skiptracing/audit"
	"skiptracing/db"
	"time"
)

// CheckHandler defines the interface for all specific feature checks
type CheckHandler interface {
	Execute(input json.RawMessage) (interface{}, error)
}

var handlers = make(map[string]CheckHandler)

// RegisterHandler registers a new check type handler
func RegisterHandler(checkType string, handler CheckHandler) {
	handlers[checkType] = handler
}

// PerformCheck executes the generic check logic
func PerformCheck(checkID, checkType, userID string, input json.RawMessage) (interface{}, error) {
	// 1. Validate Handler
	handler, exists := handlers[checkType]
	if !exists {
		return nil, fmt.Errorf("check type '%s' not supported", checkType)
	}

	// 2. Create Initial Check Record
	err := createCheckRecord(checkID, checkType, userID, input)
	if err != nil {
		return nil, err
	}

	// 3. Audit Start
	audit.LogAction(checkID, "CHECK_STARTED", userID, map[string]string{"type": checkType})

	// 4. Execute Feature Logic
	result, execErr := handler.Execute(input)

	status := "COMPLETED"
	if execErr != nil {
		status = "FAILED"
	}

	// 5. Update Check Record
	resultJSON, _ := json.Marshal(result)
	updateErr := updateCheckRecord(checkID, resultJSON, status)
	if updateErr != nil {
		log.Printf("Failed to update check record: %v", updateErr)
	}

	// 6. Audit End
	audit.LogAction(checkID, "CHECK_"+status, userID, nil)

	if execErr != nil {
		return nil, execErr
	}

	return result, nil
}

func createCheckRecord(checkID, checkType, userID string, input []byte) error {
	query := `INSERT INTO checks (check_id, check_type, input_payload, status, created_by, created_at) 
			  VALUES ($1, $2, $3, 'PENDING', $4, $5)`
	_, err := db.GetDB().Exec(query, checkID, checkType, input, userID, time.Now())
	return err
}

func updateCheckRecord(checkID string, output []byte, status string) error {
	query := `UPDATE checks SET output_payload = $1, status = $2 WHERE check_id = $3`
	_, err := db.GetDB().Exec(query, output, status, checkID)
	return err
}
