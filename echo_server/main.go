package main

import (
	"log"
	"net/http"

	"github.com/gorilla/websocket"
)

var upgrader websocket.Upgrader

func main() {
	http.HandleFunc("/echo", func(w http.ResponseWriter, r *http.Request) {
		conn, err := upgrader.Upgrade(w, r, nil)
		if err != nil {
			return
		}
		defer conn.Close()
		log.Printf("open  %s", r.RemoteAddr)
		for {
			mt, msg, err := conn.ReadMessage()
			if err != nil {
				// apare cand app-ul iese de pe ecranul Live
				log.Printf("close %s: %v", r.RemoteAddr, err)
				return
			}
			log.Printf("frame %s: %s", r.RemoteAddr, msg)
			conn.WriteMessage(mt, msg)
		}
	})
	log.Println("echo server pe :8080")
	log.Fatal(http.ListenAndServe(":8080", nil))
}
