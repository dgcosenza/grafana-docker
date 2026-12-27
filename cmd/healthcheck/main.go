// Minimal static HTTP healthcheck for dgcosenza/grafana.
// Maintained by Daniel G. Cosenza from FNX Labs.
package main

import (
	"crypto/tls"
	"encoding/json"
	"fmt"
	"net/http"
	"net/url"
	"os"
	"strings"
	"time"
)

type healthResponse struct {
	Database string `json:"database"`
	Version  string `json:"version"`
}

func buildHealthURL() string {
	scheme := "http"
	proto := strings.ToLower(strings.TrimSpace(os.Getenv("GF_SERVER_PROTOCOL")))
	if proto == "https" || proto == "h2" {
		scheme = "https"
	}

	port := strings.TrimSpace(os.Getenv("GF_SERVER_HTTP_PORT"))
	if port == "" {
		port = "3000"
	}

	prefix := ""
	if strings.EqualFold(strings.TrimSpace(os.Getenv("GF_SERVER_SERVE_FROM_SUB_PATH")), "true") {
		if raw := strings.TrimSpace(os.Getenv("GF_SERVER_ROOT_URL")); raw != "" {
			if parsed, err := url.Parse(raw); err == nil {
				prefix = strings.TrimRight(parsed.Path, "/")
			}
		}
	}

	return fmt.Sprintf("%s://127.0.0.1:%s%s/api/health", scheme, port, prefix)
}

func main() {
	endpoint := buildHealthURL()

	transport := &http.Transport{
		Proxy: nil,
		TLSClientConfig: &tls.Config{
			// Loopback-only local container health probe for optional self-signed TLS setups.
			InsecureSkipVerify: true, // #nosec G402
		},
	}

	client := &http.Client{
		Timeout:   3 * time.Second,
		Transport: transport,
	}

	resp, err := client.Get(endpoint)
	if err != nil {
		fmt.Fprintf(os.Stderr, "healthcheck request failed (%s): %v\n", endpoint, err)
		os.Exit(1)
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		fmt.Fprintf(os.Stderr, "healthcheck returned unexpected HTTP status %d\n", resp.StatusCode)
		os.Exit(1)
	}

	var payload healthResponse
	if err := json.NewDecoder(resp.Body).Decode(&payload); err != nil {
		fmt.Fprintf(os.Stderr, "healthcheck failed to decode JSON response: %v\n", err)
		os.Exit(1)
	}

	if !strings.EqualFold(strings.TrimSpace(payload.Database), "ok") {
		fmt.Fprintf(os.Stderr, "healthcheck reported unhealthy database status: %q\n", payload.Database)
		os.Exit(1)
	}
}
