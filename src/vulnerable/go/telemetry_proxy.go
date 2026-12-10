// INTENTIONALLY VULNERABLE: demo code for Polaris multi-language SAST
// (docs/POLARIS-USECASES.md). Not part of the app. Do not fix.
package main

import (
	"crypto/tls"
	"net/http"
	"os/exec"
)

// CWE-78: OS command injection
func traceroute(w http.ResponseWriter, r *http.Request) {
	out, _ := exec.Command("sh", "-c", "traceroute "+r.URL.Query().Get("host")).Output()
	w.Write(out)
}

// CWE-295: TLS certificate verification disabled
func fetchTelemetry(url string) (*http.Response, error) {
	client := &http.Client{Transport: &http.Transport{
		TLSClientConfig: &tls.Config{InsecureSkipVerify: true},
	}}
	return client.Get(url)
}

// CWE-601: open redirect
func redirect(w http.ResponseWriter, r *http.Request) {
	http.Redirect(w, r, r.URL.Query().Get("next"), http.StatusFound)
}

func main() {
	http.HandleFunc("/trace", traceroute)
	http.HandleFunc("/go", redirect)
	_ = http.ListenAndServe(":8081", nil)
}
