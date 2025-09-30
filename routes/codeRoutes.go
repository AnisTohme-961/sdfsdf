package routes

import (
	"log"
	"math/rand"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
)

var currentCode string

// Generate random 6-digit code
func generateCode() string {
	rand.Seed(time.Now().UnixNano())
	code := ""
	for i := 0; i < 6; i++ {
		code += string('0' + rune(rand.Intn(10)))
	}
	return code
}

func CodeRoutes(r *gin.Engine) {
	// Endpoint to get a new code
	r.GET("/get-code", func(c *gin.Context) {
		currentCode = generateCode()
		log.Println("Generated code:", currentCode)
		c.JSON(http.StatusOK, gin.H{"code": currentCode})
	})

	// Endpoint to verify submitted code
	r.POST("/verify-code", func(c *gin.Context) {
		var req struct {
			Code string `json:"code"`
		}
		if err := c.BindJSON(&req); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid request"})
			return
		}

		valid := req.Code == currentCode
		c.JSON(http.StatusOK, gin.H{"valid": valid})
	})
}
