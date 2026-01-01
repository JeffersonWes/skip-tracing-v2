package mobile_upi

import (
	"encoding/json"
	"fmt"
)

type Input struct {
	Mobile string `json:"mobile"`
}

type UPICheckHandler struct{}

func (h *UPICheckHandler) Execute(inputJSON json.RawMessage) (interface{}, error) {
	var input Input
	if err := json.Unmarshal(inputJSON, &input); err != nil {
		return nil, fmt.Errorf("invalid input: %v", err)
	}

	if len(input.Mobile) != 10 {
		return nil, fmt.Errorf("mobile number must be 10 digits")
	}

	accounts, err := FindByMobile(input.Mobile)
	if err != nil {
		return nil, err
	}

	return accounts, nil
}
