package mobile_lpg

import (
	"skiptracing/common"
	"skiptracing/db"
)

type LPGConnection struct {
	ID                 int    `json:"id"`
	ConsumerID         string `json:"consumer_id"`
	Mobile             string `json:"mobile"`
	Name               string `json:"name"`
	Address            string `json:"address"`
	Status             string `json:"status"`
	Provider           string `json:"provider"`
	ConnectionType     string `json:"connection_type"`
	DistributorCode    string `json:"distributor_code"`
	DistributorName    string `json:"distributor_name"`
	DistributorContact string `json:"distributor_contact"`
}

func FindByMobile(mobile string) ([]LPGConnection, error) {
	// Normalize mobile number
	normalizedMobile := common.NormalizeMobile(mobile)

	// Join with users to ensure consistency
	query := `SELECT l.id, l.consumer_id, l.mobile, l.name, l.address, l.status, l.provider, l.connection_type, l.distributor_code, l.distributor_name, l.distributor_contact 
			  FROM data_lpg_connections l
			  JOIN users u ON l.user_id = u.id
			  WHERE u.mobile = $1`

	rows, err := db.GetDB().Query(query, normalizedMobile)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var results []LPGConnection
	for rows.Next() {
		var c LPGConnection
		err := rows.Scan(&c.ID, &c.ConsumerID, &c.Mobile, &c.Name, &c.Address, &c.Status, &c.Provider, &c.ConnectionType, &c.DistributorCode, &c.DistributorName, &c.DistributorContact)
		if err != nil {
			return nil, err
		}
		results = append(results, c)
	}
	return results, nil
}
