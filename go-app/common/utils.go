package common

import (
	"regexp"
	"strings"
)

// NormalizeMobile strips leading 0, +91, spaces, dashes and returns the last 10 digits
func NormalizeMobile(mobile string) string {
	// Remove all non-digit characters
	re := regexp.MustCompile(`[^0-9]`)
	digits := re.ReplaceAllString(mobile, "")

	// If starts with 91 and has more than 10 digits, strip 91
	if strings.HasPrefix(digits, "91") && len(digits) > 10 {
		digits = digits[2:]
	}

	// If starts with 0, strip it
	if strings.HasPrefix(digits, "0") && len(digits) > 10 {
		digits = digits[1:]
	}

	// Return last 10 digits (for Indian mobiles)
	if len(digits) > 10 {
		return digits[len(digits)-10:]
	}
	return digits
}
