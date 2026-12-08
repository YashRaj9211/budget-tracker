// Command vapid prints a new VAPID key pair for Web Push.
//
//	go run ./cmd/vapid
//
// Put the output in the backend environment (VAPID_PUBLIC_KEY, VAPID_PRIVATE_KEY and
// VAPID_SUBJECT, e.g. mailto:you@example.com). Keep the private key secret, and do not
// rotate it casually: existing device subscriptions are tied to the public key.
package main

import (
	"fmt"
	"log"

	webpush "github.com/SherClockHolmes/webpush-go"
)

func main() {
	priv, pub, err := webpush.GenerateVAPIDKeys()
	if err != nil {
		log.Fatal(err)
	}
	fmt.Printf("VAPID_PUBLIC_KEY=%s\nVAPID_PRIVATE_KEY=%s\nVAPID_SUBJECT=mailto:you@example.com\n", pub, priv)
}
