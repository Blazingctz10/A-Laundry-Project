package main

import (
	"fmt"

	"LaundryProject_backend/config"
	"LaundryProject_backend/controllers"
	"LaundryProject_backend/models"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
)

func main() {
	fmt.Println("======================================")
	fmt.Println("    MEMULAI SERVER AYO CUCI 2026      ")
	fmt.Println("======================================")

	// 1. Inisialisasi Koneksi Database
	config.ConnectDB()

	// 2. Jalankan Auto Migration
	// Baris ini sangat penting untuk membuat tabel 'users' secara otomatis
	fmt.Println("Menyelaraskan tabel database...")
	err := config.DB.AutoMigrate(&models.User{})
	if err != nil {
		// Jika muncul error di sini, periksa apakah database 'db_ayocuci' sudah dibuat di MySQL
		fmt.Printf("❌ Gagal migrasi database: %v\n", err)
	} else {
		fmt.Println("✅ Tabel database berhasil diselaraskan (Migrasi Sukses).")
	}

	// 3. Setup Gin Engine
	r := gin.Default()

	// 4. Konfigurasi CORS
	// Sangat penting agar Flutter (terutama jika Anda tes di Chrome/Web) bisa mengakses API ini
	r.Use(cors.Default())

	// 5. Definisi Route API (V1)
	api := r.Group("/api/v1")
	{
		// Jalur untuk Pendaftaran dan Masuk
		api.POST("/register", controllers.Register)
		api.POST("/login", controllers.Login)
	}

	// 6. Jalankan Server di Port 8080
	fmt.Println("🚀 Server siap menerima request di http://localhost:8080")
	
	// Jika ingin mengganti port, ubah angka :8080 di bawah ini
	errRun := r.Run(":8080")
	if errRun != nil {
		fmt.Printf("❌ Gagal menjalankan server: %v\n", errRun)
	}
}