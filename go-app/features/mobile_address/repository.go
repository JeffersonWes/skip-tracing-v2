package mobile_address

import (
	"database/sql"
	"skiptracing/db"
)

type Address struct {
	ID           int         `json:"id"`
	Address      string      `json:"address"`
	City         string      `json:"city"`
	State        string      `json:"state"`
	Pincode      string      `json:"pincode"`
	ReportedDate db.NullTime `json:"reported_date"`
	Category     string      `json:"category"`
}

func FindAddressesByMobile(mobile string) ([]Address, error) {
	// Join with mobile profiles
	query := `SELECT a.id, a.address, a.city, a.state, a.pincode, a.reported_date, a.category 
			  FROM data_addresses a
			  JOIN data_mobile_profiles p ON a.mobile_profile_id = p.id
			  WHERE p.mobile = $1`

	rows, err := db.GetDB().Query(query, mobile)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var results []Address
	for rows.Next() {
		var a Address
		var rd sql.NullTime
		if err := rows.Scan(&a.ID, &a.Address, &a.City, &a.State, &a.Pincode, &rd, &a.Category); err != nil {
			return nil, err
		}
		a.ReportedDate = db.NullTime{NullTime: rd}
		results = append(results, a)
	}
	return results, nil
}
