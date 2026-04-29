package config

import (
	"fmt"
	"log"

	"gorm.io/driver/mysql"
	"gorm.io/gorm"
)

var DB *gorm.DB

func ConnectDB() {
	// PENTING: Ganti PASSWORD_ANDA dengan password MySQL lokal Anda!
	dsn := "root:12345@tcp(127.0.0.1:3306)/db_ayocuci?charset=utf8mb4&parseTime=True&loc=Local"
	
	db, err := gorm.Open(mysql.Open(dsn), &gorm.Config{})
	if err != nil {
		log.Fatal("Gagal konek ke database: ", err)
	}

	DB = db
	fmt.Println("Sukses! Koneksi database MySQL berhasil tersambung.")
}