package main

import (
	"io"
	"net/http"
	"strconv"
	"strings"
	"testing"
	"time"
)

type roundTripFunc func(*http.Request) (*http.Response, error)

func (f roundTripFunc) RoundTrip(req *http.Request) (*http.Response, error) {
	return f(req)
}

func setupRateLimitTest(t *testing.T, initialNow time.Time, rt http.RoundTripper) *time.Time {
	t.Helper()
	origTransport := httpClient.Transport
	origNow := nowFunc

	current := initialNow
	nowFunc = func() time.Time {
		return current
	}
	httpClient.Transport = rt
	resetRateLimitState()

	t.Cleanup(func() {
		httpClient.Transport = origTransport
		nowFunc = origNow
		resetRateLimitState()
	})

	return &current
}

func makeHTTPResponse(status int, headers map[string]string, body string) *http.Response {
	h := make(http.Header)
	for k, v := range headers {
		h.Set(k, v)
	}
	return &http.Response{
		StatusCode: status,
		Status:     http.StatusText(status),
		Header:     h,
		Body:       io.NopCloser(strings.NewReader(body)),
	}
}

func TestRawGraphqlRequestRateLimitRetryAfterAndCooldownShortCircuit(t *testing.T) {
	calls := 0
	now := setupRateLimitTest(t, time.Unix(1700000000, 0), roundTripFunc(func(req *http.Request) (*http.Response, error) {
		calls++
		if calls == 1 {
			return makeHTTPResponse(http.StatusTooManyRequests, map[string]string{
				"Retry-After":           "42",
				"X-RateLimit-Remaining": "0",
			}, `{"errors":[{"message":"Too Many Requests."}]}`), nil
		}
		return makeHTTPResponse(http.StatusOK, map[string]string{
			"X-RateLimit-Remaining": "89",
		}, `{"data":{"ok":true}}`), nil
	}))

	_, err := rawGraphqlRequest("", "query { Viewer { id } }", nil)
	if err == nil || err.Error() != "RATE_LIMITED:42" {
		t.Fatalf("expected RATE_LIMITED:42, got %v", err)
	}
	if calls != 1 {
		t.Fatalf("expected 1 HTTP call, got %d", calls)
	}
	if !isRateLimitCooldownActive() {
		t.Fatal("expected cooldown to be active")
	}
	if got := currentRateLimitRemaining(); got != 0 {
		t.Fatalf("expected remaining 0 during cooldown, got %d", got)
	}

	*now = now.Add(12 * time.Second)
	_, err = rawGraphqlRequest("", "query { Viewer { id } }", nil)
	if err == nil || err.Error() != "RATE_LIMITED:30" {
		t.Fatalf("expected RATE_LIMITED:30 during cooldown, got %v", err)
	}
	if calls != 1 {
		t.Fatalf("expected cooldown short-circuit without HTTP call, got %d calls", calls)
	}

	*now = now.Add(30 * time.Second)
	body, err := rawGraphqlRequest("", "query { Viewer { id } }", nil)
	if err != nil {
		t.Fatalf("expected success after cooldown expiry, got %v", err)
	}
	if string(body) != `{"data":{"ok":true}}` {
		t.Fatalf("unexpected response body: %s", string(body))
	}
	if calls != 2 {
		t.Fatalf("expected 2 HTTP calls after cooldown expiry, got %d", calls)
	}
	if got := currentRateLimitRemaining(); got != 89 {
		t.Fatalf("expected remaining 89 after 200 response, got %d", got)
	}
}

func TestRawGraphqlRequestRateLimitFallsBackToResetHeader(t *testing.T) {
	base := time.Unix(1700000000, 500000000)
	resetEpoch := strconv.FormatInt(base.Unix()+25, 10)
	setupRateLimitTest(t, base, roundTripFunc(func(req *http.Request) (*http.Response, error) {
		return makeHTTPResponse(http.StatusTooManyRequests, map[string]string{
			"X-RateLimit-Reset": resetEpoch,
		}, ""), nil
	}))

	_, err := rawGraphqlRequest("", "query { Viewer { id } }", nil)
	if err == nil || err.Error() != "RATE_LIMITED:25" {
		t.Fatalf("expected RATE_LIMITED:25, got %v", err)
	}
}

func TestRawGraphqlRequestRateLimitDefault60Seconds(t *testing.T) {
	setupRateLimitTest(t, time.Unix(1700000000, 0), roundTripFunc(func(req *http.Request) (*http.Response, error) {
		return makeHTTPResponse(http.StatusTooManyRequests, nil, ""), nil
	}))

	_, err := rawGraphqlRequest("", "query { Viewer { id } }", nil)
	if err == nil || err.Error() != "RATE_LIMITED:60" {
		t.Fatalf("expected RATE_LIMITED:60, got %v", err)
	}
}

func TestRawGraphqlRequestGraphQL200TooManyRequestsTriggersCooldown(t *testing.T) {
	calls := 0
	setupRateLimitTest(t, time.Unix(1700000000, 0), roundTripFunc(func(req *http.Request) (*http.Response, error) {
		calls++
		return makeHTTPResponse(http.StatusOK, map[string]string{
			"Retry-After":           "15",
			"X-RateLimit-Remaining": "5",
		}, `{"data":null,"errors":[{"message":"Too Many Requests."}]}`), nil
	}))

	_, err := rawGraphqlRequest("", "query { Viewer { id } }", nil)
	if err == nil || err.Error() != "RATE_LIMITED:15" {
		t.Fatalf("expected RATE_LIMITED:15, got %v", err)
	}
	if got := currentRateLimitRemaining(); got != 0 {
		t.Fatalf("expected remaining 0 after Too Many Requests error, got %d", got)
	}

	_, err = rawGraphqlRequest("", "query { Viewer { id } }", nil)
	if err == nil || err.Error() != "RATE_LIMITED:15" {
		t.Fatalf("expected short-circuit RATE_LIMITED:15, got %v", err)
	}
	if calls != 1 {
		t.Fatalf("expected 1 HTTP call, got %d", calls)
	}
}

func TestHasBackgroundRateLimitBudget(t *testing.T) {
	remainingHeader := ""
	resetHeader := ""
	now := setupRateLimitTest(t, time.Unix(1700000000, 0), roundTripFunc(func(req *http.Request) (*http.Response, error) {
		headers := map[string]string{}
		if remainingHeader != "" {
			headers["X-RateLimit-Remaining"] = remainingHeader
		}
		if resetHeader != "" {
			headers["X-RateLimit-Reset"] = resetHeader
		}
		return makeHTTPResponse(http.StatusOK, headers, `{"data":{}}`), nil
	}))

	if !hasBackgroundRateLimitBudget() {
		t.Fatal("expected budget true when remaining is unknown (-1)")
	}
	if got := currentRateLimitRemaining(); got != -1 {
		t.Fatalf("expected initial remaining -1, got %d", got)
	}

	remainingHeader = "20"
	resetHeader = strconv.FormatInt(now.Unix()+30, 10)
	if _, err := rawGraphqlRequest("", "query { ok }", nil); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if hasBackgroundRateLimitBudget() {
		t.Fatal("expected budget false when remaining == 20")
	}

	remainingHeader = "21"
	if _, err := rawGraphqlRequest("", "query { ok }", nil); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if !hasBackgroundRateLimitBudget() {
		t.Fatal("expected budget true when remaining == 21")
	}

	remainingHeader = "10"
	resetHeader = strconv.FormatInt(now.Unix()+30, 10)
	if _, err := rawGraphqlRequest("", "query { ok }", nil); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if hasBackgroundRateLimitBudget() {
		t.Fatal("expected budget false when remaining == 10")
	}

	*now = now.Add(30 * time.Second)
	if got := currentRateLimitRemaining(); got != -1 {
		t.Fatalf("expected remaining -1 after resetAt elapsed, got %d", got)
	}
	if !hasBackgroundRateLimitBudget() {
		t.Fatal("expected budget true after resetAt passes")
	}
}
