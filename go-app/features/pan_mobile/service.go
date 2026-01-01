package pan_mobile

import (
	"encoding/json"
	"fmt"
)

type Input struct {
	PAN string `json:"pan"`
}

type PANCheckHandler struct{}

func (h *PANCheckHandler) Execute(inputJSON json.RawMessage) (interface{}, error) {
	var input Input
	if err := json.Unmarshal(inputJSON, &input); err != nil {
		return nil, fmt.Errorf("invalid input: %v", err)
	}

	if len(input.PAN) != 10 {
		return nil, fmt.Errorf("PAN must be 10 characters")
	}

	profile, err := FindByPAN(input.PAN)
	if err != nil {
		return nil, fmt.Errorf("PAN not found")
	}

	return profile, nil
}
