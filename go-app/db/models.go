package db

import (
	"database/sql"
	"encoding/json"
	"time"
)

type User struct {
	ID        int            `json:"id"`
	Mobile    string         `json:"mobile"`
	PAN       sql.NullString `json:"pan"`
	FirstName sql.NullString `json:"first_name"`
	LastName  sql.NullString `json:"last_name"`
	DOB       NullTime       `json:"dob"`
	Email     sql.NullString `json:"email"`
	Gender    sql.NullString `json:"gender"`
	CreatedAt time.Time      `json:"created_at"`
}

type Check struct {
	CheckID       string          `json:"check_id"`
	CheckType     string          `json:"check_type"`
	InputPayload  json.RawMessage `json:"input_payload"`
	OutputPayload json.RawMessage `json:"output_payload,omitempty"`
	Status        string          `json:"status"`
	CreatedBy     string          `json:"created_by"`
	CreatedAt     time.Time       `json:"created_at"`
}

type AuditLog struct {
	ID          int             `json:"id"`
	CheckID     string          `json:"check_id"`
	Action      string          `json:"action"`
	Details     json.RawMessage `json:"details"`
	PerformedBy string          `json:"performed_by"`
	Timestamp   time.Time       `json:"timestamp"`
}

// Helper to scan JSONB
type NullTime struct {
	sql.NullTime
}
