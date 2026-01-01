package mobile_prefill

import (
	"encoding/json"
	"fmt"
)

type Input struct {
	Mobile    string `json:"mobile"`
	FirstName string `json:"first_name"`
	LastName  string `json:"last_name"`
}

type Output struct {
	Profile   *MobileProfile `json:"profile"`
	Addresses []Address      `json:"addresses"`
}

type PrefillCheckHandler struct{}

func (h *PrefillCheckHandler) Execute(inputJSON json.RawMessage) (interface{}, error) {
	var input Input
	if err := json.Unmarshal(inputJSON, &input); err != nil {
		return nil, fmt.Errorf("invalid input: %v", err)
	}

	if len(input.Mobile) != 10 {
		return nil, fmt.Errorf("mobile number must be 10 digits")
	}

	// 1. Find Profile
	profile, err := FindProfileByMobile(input.Mobile)
	if err != nil {
		return nil, fmt.Errorf("profile not found")
	}

	// 2. Find Addresses
	addresses, err := FindAddressesByProfileID(profile.ID)
	if err != nil {
		// Log error but continue? or fail? Let's continue with empty addresses
		addresses = []Address{}
	}

	return Output{
		Profile:   profile,
		Addresses: addresses,
	}, nil
}
