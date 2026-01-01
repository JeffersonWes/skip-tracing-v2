package mobile_upi

import (
	"skiptracing/db"
)

type UPIAccount struct {
	ID                int    `json:"id"`
	Mobile            string `json:"mobile"`
	UPIID             string `json:"upi_id"`
	AccountHolderName string `json:"account_holder_name"`
	AccountType       string `json:"account_type"`
	IFSCCode          string `json:"ifsc_code"`
	BankName          string `json:"bank_name"`
	BankAddress       string `json:"bank_address"`
}

func FindByMobile(mobile string) ([]UPIAccount, error) {
	query := `SELECT id, mobile, upi_id, account_holder_name, account_type, ifsc_code, bank_name, bank_address
			  FROM data_upi_accounts WHERE mobile = $1`

	rows, err := db.GetDB().Query(query, mobile)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var results []UPIAccount
	for rows.Next() {
		var u UPIAccount
		err := rows.Scan(&u.ID, &u.Mobile, &u.UPIID, &u.AccountHolderName, &u.AccountType, &u.IFSCCode, &u.BankName, &u.BankAddress)
		if err != nil {
			return nil, err
		}
		results = append(results, u)
	}
	return results, nil
}
