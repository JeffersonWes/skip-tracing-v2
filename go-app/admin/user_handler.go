package admin

import (
	"encoding/json"
	"net/http"
	"skiptracing/db"
	"strconv"
	"strings"
)

// HandleUsers deals with GET /api/admin/users and POST /api/admin/users
func HandleUsers(w http.ResponseWriter, r *http.Request) {
	if r.Method == http.MethodGet {
		listUsers(w, r)
	} else if r.Method == http.MethodPost {
		createUser(w, r)
	} else {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
	}
}

// HandleUserDetail deals with GET/PUT/DELETE /api/admin/users/{id}
func HandleUserDetail(w http.ResponseWriter, r *http.Request) {
	// Simple path parsing, assuming /api/admin/users/{id}
	parts := strings.Split(r.URL.Path, "/")
	if len(parts) < 5 {
		http.Error(w, "Invalid path", http.StatusBadRequest)
		return
	}
	idStr := parts[4]
	userID, err := strconv.Atoi(idStr)
	if err != nil {
		http.Error(w, "Invalid User ID", http.StatusBadRequest)
		return
	}

	switch r.Method {
	case http.MethodGet:
		getUserDetail(w, userID)
	case http.MethodPut:
		updateUser(w, r, userID)
	case http.MethodDelete:
		deleteUser(w, userID)
	default:
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
	}
}

func listUsers(w http.ResponseWriter, r *http.Request) {
	rows, err := db.DB.Query("SELECT id, mobile, pan, first_name, last_name, dob, email, gender, created_at FROM users ORDER BY created_at DESC")
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	defer rows.Close()

	var users []db.User
	for rows.Next() {
		var u db.User
		if err := rows.Scan(&u.ID, &u.Mobile, &u.PAN, &u.FirstName, &u.LastName, &u.DOB, &u.Email, &u.Gender, &u.CreatedAt); err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		users = append(users, u)
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(users)
}

func createUser(w http.ResponseWriter, r *http.Request) {
	var u db.User
	if err := json.NewDecoder(r.Body).Decode(&u); err != nil {
		http.Error(w, "Invalid body", http.StatusBadRequest)
		return
	}

	if u.Mobile == "" {
		http.Error(w, "Mobile is required", http.StatusBadRequest)
		return
	}

	// Insert
	query := `INSERT INTO users (mobile, pan, first_name, last_name, dob, email, gender) 
	          VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING id`

	err := db.DB.QueryRow(query, u.Mobile, u.PAN, u.FirstName, u.LastName, u.DOB.Time, u.Email, u.Gender).Scan(&u.ID)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	w.WriteHeader(http.StatusCreated)
	json.NewEncoder(w).Encode(u)
}

func getUserDetail(w http.ResponseWriter, userID int) {
	// Fetch User
	var u db.User
	err := db.DB.QueryRow("SELECT id, mobile, pan, first_name, last_name, dob, email, gender, created_at FROM users WHERE id = $1", userID).
		Scan(&u.ID, &u.Mobile, &u.PAN, &u.FirstName, &u.LastName, &u.DOB, &u.Email, &u.Gender, &u.CreatedAt)

	if err != nil {
		http.Error(w, "User not found", http.StatusNotFound)
		return
	}

	// In a real app we'd fetch all linked features here too,
	// but for now let's just return the user and let client fetch features if needed,
	// OR we can bundle them. The requirements says "Feature pages automatically reflect only available data".
	// Let's bundle minimal flags or just let the frontend call separate APIs?
	// The requirement: "Feature Attachment APIs ...".
	// Let's simply return the user info first. The frontend will likely show tabs.
	// Actually, for "Single User Detail Page", fetching everything in one go or lazy loading are both options.
	// Given the prototype nature, I will stick to returning the User object.
	// The frontend can query feature details separately or we can expand this response later.

	// WAIT: "Feature Lookup APIs ... Each lookup must ... resolve USER -> fetch related data".
	// But this is the ADMIN detail page.

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(u)
}

func updateUser(w http.ResponseWriter, r *http.Request, userID int) {
	var u db.User
	if err := json.NewDecoder(r.Body).Decode(&u); err != nil {
		http.Error(w, "Invalid body", http.StatusBadRequest)
		return
	}

	query := `UPDATE users SET mobile=$1, pan=$2, first_name=$3, last_name=$4, dob=$5, email=$6, gender=$7 WHERE id=$8`
	_, err := db.DB.Exec(query, u.Mobile, u.PAN, u.FirstName, u.LastName, u.DOB.Time, u.Email, u.Gender, userID)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	w.WriteHeader(http.StatusOK)
}

func deleteUser(w http.ResponseWriter, userID int) {
	_, err := db.DB.Exec("DELETE FROM users WHERE id = $1", userID)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	w.WriteHeader(http.StatusNoContent)
}
