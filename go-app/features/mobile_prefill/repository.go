package mobile_prefill

import (
	"database/sql"
	"encoding/json"
	"skiptracing/db"
)

type MobileProfile struct {
	ID               int             `json:"id"`
	Mobile           string          `json:"mobile"`
	FirstName        string          `json:"first_name"`
	LastName         string          `json:"last_name"`
	Gender           string          `json:"gender"`
	DOB              db.NullTime     `json:"dob"`
	PAN              string          `json:"pan"`
	Email            string          `json:"email"`
	CreditScore      int             `json:"credit_score"`
	AlternateMobiles json.RawMessage `json:"alternate_mobiles"`
	AlternateEmails  json.RawMessage `json:"alternate_emails"`
}

type Address struct {
	ID           int         `json:"id"`
	Address      string      `json:"address"`
	City         string      `json:"city"`
	State        string      `json:"state"`
	Pincode      string      `json:"pincode"`
	ReportedDate db.NullTime `json:"reported_date"`
	Category     string      `json:"category"`
}

func FindProfileByMobile(mobile string) (*MobileProfile, error) {
	query := `SELECT id, mobile, first_name, last_name, gender, dob, pan, email, credit_score, alternate_mobiles, alternate_emails
			  FROM data_mobile_profiles WHERE mobile = $1`

	row := db.GetDB().QueryRow(query, mobile)

	var p MobileProfile
	var dob sql.NullTime
	err := row.Scan(&p.ID, &p.Mobile, &p.FirstName, &p.LastName, &p.Gender, &dob, &p.PAN, &p.Email, &p.CreditScore, &p.AlternateMobiles, &p.AlternateEmails)
	if err != nil {
		return nil, err
	}
	p.DOB = db.NullTime{NullTime: dob}
	return &p, nil
}

func FindAddressesByProfileID(profileID int) ([]Address, error) {
	query := `SELECT id, address, city, state, pincode, reported_date, category FROM data_addresses WHERE mobile_profile_id = $1`
	rows, err := db.GetDB().Query(query, profileID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var results []Address
	for rows.Next() {
		var a Address
		var rd sql.NullTime
		if err := rows.Scan(&a.ID, &a.Address, &a.City, &a.State, &a.Pincode, &rd, &a.Category); err != nil {
			continue
		}
		a.ReportedDate = db.NullTime{NullTime: rd}
		results = append(results, a)
	}
	return results, nil
}
