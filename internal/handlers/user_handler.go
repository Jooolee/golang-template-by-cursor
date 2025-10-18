package handlers

import (
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"
	"go-template/pkg/models"
)

// UserHandler handles user-related HTTP requests
type UserHandler struct {
	// Add dependencies here (e.g., user service, logger)
}

// NewUserHandler creates a new user handler
func NewUserHandler() *UserHandler {
	return &UserHandler{}
}

// GetUsers handles GET /api/v1/users
func (h *UserHandler) GetUsers(c *gin.Context) {
	// Parse query parameters
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	if page <= 0 {
		page = 1
	}
	
	perPage, _ := strconv.Atoi(c.DefaultQuery("per_page", "10"))
	if perPage <= 0 {
		perPage = 10
	}

	// Mock data - replace with actual service call
	users := []models.User{
		{ID: 1, Username: "john_doe", Email: "john@example.com"},
		{ID: 2, Username: "jane_smith", Email: "jane@example.com"},
	}

	response := models.PaginatedResponse{
		Success: true,
		Message: "Users retrieved successfully",
		Data:    users,
		Pagination: models.Pagination{
			Page:       page,
			PerPage:    perPage,
			Total:      len(users),
			TotalPages: 1,
		},
	}

	c.JSON(http.StatusOK, response)
}

// GetUser handles GET /api/v1/users/:id
func (h *UserHandler) GetUser(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.Atoi(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"success": false,
			"error":   "Invalid user ID",
		})
		return
	}

	// Mock data - replace with actual service call
	user := models.User{
		ID:       id,
		Username: "john_doe",
		Email:    "john@example.com",
	}

	response := models.Response{
		Success: true,
		Message: "User retrieved successfully",
		Data:    user,
	}

	c.JSON(http.StatusOK, response)
}

// CreateUser handles POST /api/v1/users
func (h *UserHandler) CreateUser(c *gin.Context) {
	var req models.CreateUserRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"success": false,
			"error":   "Invalid request body: " + err.Error(),
		})
		return
	}

	// Mock creation - replace with actual service call
	user := models.User{
		ID:       1,
		Username: req.Username,
		Email:    req.Email,
	}

	response := models.Response{
		Success: true,
		Message: "User created successfully",
		Data:    user,
	}

	c.JSON(http.StatusCreated, response)
}

// UpdateUser handles PUT /api/v1/users/:id
func (h *UserHandler) UpdateUser(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.Atoi(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"success": false,
			"error":   "Invalid user ID",
		})
		return
	}

	var req models.UpdateUserRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"success": false,
			"error":   "Invalid request body: " + err.Error(),
		})
		return
	}

	// Mock update - replace with actual service call
	user := models.User{
		ID:       id,
		Username: "updated_user",
		Email:    "updated@example.com",
	}

	response := models.Response{
		Success: true,
		Message: "User updated successfully",
		Data:    user,
	}

	c.JSON(http.StatusOK, response)
}

// DeleteUser handles DELETE /api/v1/users/:id
func (h *UserHandler) DeleteUser(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.Atoi(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"success": false,
			"error":   "Invalid user ID",
		})
		return
	}

	// Mock deletion - replace with actual service call
	response := models.Response{
		Success: true,
		Message: "User deleted successfully",
		Data:    gin.H{"id": id},
	}

	c.JSON(http.StatusOK, response)
}
