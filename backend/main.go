package main

import (
	"context"
	"fmt"
	"log"
	"net/http"
	"os"
	"time"

	database "github.com/clarknologies/capstone/database/models"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/joho/godotenv"
)

type Server struct {
	q *database.Queries
}

func main() {
	_ = godotenv.Load()

	log.SetFlags(log.LstdFlags | log.Lshortfile)

	mux := http.NewServeMux()
	connectionString := os.Getenv("POSTGRES_CONNECTION_STRING")

	pool, err := pgxpool.New(context.Background(), connectionString)
	if err != nil {
		fmt.Println(err)
	}
	defer pool.Close()

	srv := Server{q: database.New(pool)}

	mux.HandleFunc("GET /events", srv.getAllEvents)
	mux.HandleFunc("GET /events/{eventId}", srv.getEventById)

	httpSrv := http.Server{
		Addr:         ":8080",
		ReadTimeout:  15 * time.Second,
		WriteTimeout: 15 * time.Second,
		Handler:      mux,
	}
	fmt.Printf("Running on %s\n", httpSrv.Addr)
	log.Fatal(httpSrv.ListenAndServe())
}
