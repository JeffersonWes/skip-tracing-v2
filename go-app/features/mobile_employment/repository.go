package mobile_employment

import (
	"database/sql"
	"skiptracing/db"
)

type EmploymentRecord struct {
	ID                    int         `json:"id"`
	Mobile                string      `json:"mobile"`
	UAN                   string      `json:"uan"`
	MemberName            string      `json:"member_name"`
	EmployerName          string      `json:"employer_name"`
	EmployerCode          string      `json:"employer_code"`
	EstablishmentID       string      `json:"establishment_id"`
	DateOfJoining         db.NullTime `json:"date_of_joining"`
	Status                string      `json:"status"`
	LastContributionMonth string      `json:"last_contribution_month"`
}

func FindByMobile(mobile string) ([]EmploymentRecord, error) {
	query := `SELECT id, mobile, uan, member_name, employer_name, employer_code, establishment_id, date_of_joining, status, last_contribution_month
			  FROM data_employment_records WHERE mobile = $1`

	rows, err := db.GetDB().Query(query, mobile)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var results []EmploymentRecord
	for rows.Next() {
		var r EmploymentRecord
		var doj sql.NullTime
		err := rows.Scan(&r.ID, &r.Mobile, &r.UAN, &r.MemberName, &r.EmployerName, &r.EmployerCode, &r.EstablishmentID, &doj, &r.Status, &r.LastContributionMonth)
		if err != nil {
			return nil, err
		}
		r.DateOfJoining = db.NullTime{NullTime: doj}
		results = append(results, r)
	}
	return results, nil
}
