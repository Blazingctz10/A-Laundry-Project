package controllers

import (
	"net/http"
	"strconv"
	"time"

	"LaundryProject_backend/config"
	"LaundryProject_backend/models"

	"github.com/gin-gonic/gin"
	"github.com/golang-jwt/jwt/v5"
	"golang.org/x/crypto/bcrypt"
)

// Kunci rahasia untuk Token. (Di project asli, ini ditaruh di file .env agar tidak bocor)
var jwtSecretKey = []byte("rahasia_super_aman_ayo_cuci_2026")

// --- REGISTER ---
func Register(c *gin.Context) {
	var input models.User
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Format data salah"})
		return
	}

	// 1. Enkripsi password
	hashedPassword, _ := bcrypt.GenerateFromPassword([]byte(input.Password), bcrypt.DefaultCost)
	input.Password = string(hashedPassword)

	// 2. Simpan ke DB
	if err := config.DB.Create(&input).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Email sudah terdaftar atau terjadi kesalahan server"})
		return
	}

	c.JSON(http.StatusCreated, gin.H{"message": "Registrasi berhasil!", "email": input.Email})
}

// --- LOGIN ---
func Login(c *gin.Context) {
	var input models.User
	var user models.User

	// 1. Cek input JSON
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Format data salah"})
		return
	}

	// 2. Cari user di DB berdasarkan Email
	if err := config.DB.Where("email = ?", input.Email).First(&user).Error; err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Email tidak ditemukan!"})
		return
	}

	// 3. Cocokkan Password
	err := bcrypt.CompareHashAndPassword([]byte(user.Password), []byte(input.Password))
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Password salah!"})
		return
	}

	// 4. BUAT TOKEN JWT (Berlaku 24 Jam)
	expirationTime := time.Now().Add(24 * time.Hour)
	claims := &jwt.RegisteredClaims{
		Subject:   strconv.Itoa(int(user.ID)), // Simpan ID User di dalam token
		ExpiresAt: jwt.NewNumericDate(expirationTime),
	}

	token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	tokenString, err := token.SignedString(jwtSecretKey)

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal membuat sesi login"})
		return
	}

	// 5. Kirim response sukses beserta Token-nya
	c.JSON(http.StatusOK, gin.H{
		"message": "Login sukses!",
		"token":   tokenString, // Ini yang akan disimpan di HP (Flutter)
		"user": gin.H{
			"id":    user.ID,
			"email": user.Email,
			"role":  user.Role,
		},
	})
}