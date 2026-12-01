package main

/*
#include <stdlib.h>
#include <stdint.h>
*/
import "C"

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"math"
	"net/http"
	"strconv"
	"strings"
	"sync"
	"time"
	"unsafe"

	"goodanime-backend/models"

	"google.golang.org/protobuf/proto"
)

const backgroundRateLimitReserve = 20

var nowFunc = time.Now

var httpClient = &http.Client{
	Timeout: 30 * time.Second,
}

type rateLimitTracker struct {
	mu            sync.Mutex
	remaining     int
	resetAt       time.Time
	cooldownUntil time.Time
}

var rateLimit = &rateLimitTracker{
	remaining: -1,
}

func ceilSeconds(d time.Duration) int {
	secs := int(math.Ceil(d.Seconds()))
	if secs < 1 {
		return 1
	}
	return secs
}

func (r *rateLimitTracker) checkCooldown(now time.Time) (int, bool) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if r.cooldownUntil.IsZero() {
		return 0, false
	}
	if !now.Before(r.cooldownUntil) {
		r.cooldownUntil = time.Time{}
		return 0, false
	}
	return ceilSeconds(r.cooldownUntil.Sub(now)), true
}

func (r *rateLimitTracker) updateFromHeaders(headers http.Header, now time.Time) int {
	r.mu.Lock()
	defer r.mu.Unlock()

	if !r.resetAt.IsZero() && !now.Before(r.resetAt) {
		r.resetAt = time.Time{}
	}

	if rawReset := strings.TrimSpace(headers.Get("X-RateLimit-Reset")); rawReset != "" {
		if resetEpoch, err := strconv.ParseInt(rawReset, 10, 64); err == nil && resetEpoch > 0 {
			r.resetAt = time.Unix(resetEpoch, 0)
		}
	}

	if rawRemaining := strings.TrimSpace(headers.Get("X-RateLimit-Remaining")); rawRemaining != "" {
		if rem, err := strconv.Atoi(rawRemaining); err == nil && rem >= 0 {
			r.remaining = rem
		}
	}

	if rawRetryAfter := strings.TrimSpace(headers.Get("Retry-After")); rawRetryAfter != "" {
		if retryAfter, err := strconv.Atoi(rawRetryAfter); err == nil && retryAfter > 0 {
			return retryAfter
		}
	}

	return 0
}

func (r *rateLimitTracker) activateCooldown(retryAfterHeader int, now time.Time) int {
	r.mu.Lock()
	defer r.mu.Unlock()

	retryAfter := retryAfterHeader
	if retryAfter <= 0 && !r.resetAt.IsZero() && r.resetAt.After(now) {
		retryAfter = ceilSeconds(r.resetAt.Sub(now))
	}
	if retryAfter <= 0 {
		retryAfter = 60
	}

	r.remaining = 0
	r.cooldownUntil = now.Add(time.Duration(retryAfter) * time.Second)
	return retryAfter
}

func isRateLimitCooldownActive() bool {
	_, active := rateLimit.checkCooldown(nowFunc())
	return active
}

func currentRateLimitRemaining() int {
	now := nowFunc()
	rateLimit.mu.Lock()
	defer rateLimit.mu.Unlock()
	if !rateLimit.cooldownUntil.IsZero() {
		if now.Before(rateLimit.cooldownUntil) {
			return 0
		}
		rateLimit.cooldownUntil = time.Time{}
	}
	if rateLimit.remaining < 0 || (!rateLimit.resetAt.IsZero() && !now.Before(rateLimit.resetAt)) {
		return -1
	}
	return rateLimit.remaining
}

func hasBackgroundRateLimitBudget() bool {
	if isRateLimitCooldownActive() {
		return false
	}
	rem := currentRateLimitRemaining()
	return rem < 0 || rem > backgroundRateLimitReserve
}

func resetRateLimitState() {
	rateLimit.mu.Lock()
	defer rateLimit.mu.Unlock()
	rateLimit.remaining = -1
	rateLimit.resetAt = time.Time{}
	rateLimit.cooldownUntil = time.Time{}
}

// GetRateLimitRemaining returns the latest known AniList rate-limit remaining count, or -1 if unknown.
//
//export GetRateLimitRemaining
func GetRateLimitRemaining() C.int {
	return C.int(currentRateLimitRemaining())
}

// rawGraphqlRequest sends GraphQL query and returns raw body
func rawGraphqlRequest(token, query string, variables map[string]any) ([]byte, error) {
	if secondsLeft, active := rateLimit.checkCooldown(nowFunc()); active {
		return nil, fmt.Errorf("RATE_LIMITED:%d", secondsLeft)
	}

	q := models.GraphQLQuery{Query: query, Variables: variables}
	body, err := json.Marshal(q)
	if err != nil {
		return nil, fmt.Errorf("failed to marshal request: %w", err)
	}

	req, err := http.NewRequest("POST", "https://graphql.anilist.co", bytes.NewBuffer(body))
	if err != nil {
		return nil, fmt.Errorf("failed to create request: %w", err)
	}
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("Accept", "application/json")
	req.Header.Set("User-Agent", "Goodanime/1.0")
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}

	resp, err := httpClient.Do(req)
	if err != nil {
		return nil, fmt.Errorf("request failed: %w", err)
	}
	defer resp.Body.Close()

	respBody, err := io.ReadAll(resp.Body)
	if err != nil {
		return nil, fmt.Errorf("failed to read response: %w", err)
	}

	now := nowFunc()
	retryAfterHeader := rateLimit.updateFromHeaders(resp.Header, now)

	if resp.StatusCode == http.StatusTooManyRequests {
		retryAfter := rateLimit.activateCooldown(retryAfterHeader, now)
		return nil, fmt.Errorf("RATE_LIMITED:%d", retryAfter)
	}

	var errResp struct {
		Errors []models.GraphQLError `json:"errors"`
	}
	if err := json.Unmarshal(respBody, &errResp); err == nil && len(errResp.Errors) > 0 {
		for _, gqlErr := range errResp.Errors {
			if strings.Contains(strings.ToLower(gqlErr.Message), "too many requests") {
				retryAfter := rateLimit.activateCooldown(retryAfterHeader, now)
				return nil, fmt.Errorf("RATE_LIMITED:%d", retryAfter)
			}
		}
		if resp.StatusCode < 200 || resp.StatusCode >= 300 {
			return nil, fmt.Errorf("%s", errResp.Errors[0].Message)
		}
	}

	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		return nil, fmt.Errorf("HTTP error %d: %s", resp.StatusCode, http.StatusText(resp.StatusCode))
	}

	return respBody, nil
}

// executeGraphQL executes a GraphQL query and parses the response data into T.
func executeGraphQL[T any](token, query string, variables map[string]any) (*T, error) {
	respBody, err := rawGraphqlRequest(token, query, variables)
	if err != nil {
		return nil, err
	}

	var apiResp models.GraphQLResponse[T]
	if err := json.Unmarshal(respBody, &apiResp); err != nil {
		return nil, fmt.Errorf("failed to parse response: %w", err)
	}

	if len(apiResp.Errors) > 0 {
		return nil, fmt.Errorf("%s", apiResp.Errors[0].Message)
	}

	return &apiResp.Data, nil
}

// decodeRequest unmarshals a protobuf request message from C memory buffer.
func decodeRequest(reqPtr *C.uint8_t, reqLen C.int, req proto.Message) error {
	reqBytes := C.GoBytes(unsafe.Pointer(reqPtr), reqLen)
	if err := proto.Unmarshal(reqBytes, req); err != nil {
		return fmt.Errorf("failed to decode request: %w", err)
	}
	return nil
}

// marshalAndReturn marshals protobuf message to C buffer
func marshalAndReturn(msg proto.Message, outLen *C.int) *C.uint8_t {
	data, err := proto.Marshal(msg)
	if err != nil {
		*outLen = -1
		return nil
	}
	*outLen = C.int(len(data))
	if len(data) == 0 {
		return (*C.uint8_t)(C.malloc(1))
	}
	return (*C.uint8_t)(C.CBytes(data))
}
