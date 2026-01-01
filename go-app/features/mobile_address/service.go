package mobile_address

import (
	"encoding/json"
	"fmt"
)

type Input struct {
	Mobile string `json:"mobile"`
}

type AddressCheckHandler struct{}

func (h *AddressCheckHandler) Execute(inputJSON json.RawMessage) (interface{}, error) {
	var input Input
	if err := json.Unmarshal(inputJSON, &input); err != nil {
		return nil, fmt.Errorf("invalid input: %v", err)
	}

	if len(input.Mobile) != 10 {
		return nil, fmt.Errorf("mobile number must be 10 digits")
	}

	addresses, err := FindAddressesByMobile(input.Mobile)
	if err != nil {
		return nil, err
	}

	return addresses, nil
}
