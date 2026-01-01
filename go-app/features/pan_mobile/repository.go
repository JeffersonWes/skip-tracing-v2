package pan_mobile

import (
	"database/sql"
	"skiptracing/db"
)

type PANProfile struct {
	ID           int         `json:"id"`
	PAN          string      `json:"pan"`
	FullName     string      `json:"full_name"`
	DOB          db.NullTime `json:"dob"`
	LinkedMobile string      `json:"linked_mobile"`
}

func FindByPAN(pan string) (*PANProfile, error) {
	query := `SELECT id, pan, full_name, dob, linked_mobile FROM data_pan_profiles WHERE pan = $1`

	row := db.GetDB().QueryRow(query, pan)

	var p PANProfile
	var dob sql.NullTime
	err := row.Scan(&p.ID, &p.PAN, &p.FullName, &dob, &p.LinkedMobile)
	if err != nil {
		return nil, err
	}
	p.DOB = db.NullTime{NullTime: dob}
	return &p, nil
}
