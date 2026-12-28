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
	"runtime/debug"
	"strconv"
	"strings"
	"sync"
	"time"
	"unsafe"

	"goodanime-backend/models"

	"google.golang.org/protobuf/proto"
	"google.golang.org/protobuf/reflect/protoreflect"
)

var nowFunc = time.Now

var httpClient = &http.Client{
	Timeout: 30 * time.Second,
	Transport: &http.Transport{
		MaxIdleConns:        32,
		MaxIdleConnsPerHost: 16,
		IdleConnTimeout:     90 * time.Second,
		ForceAttemptHTTP2:   true,
	},
}

func init() {
	debug.SetMemoryLimit(48 << 20)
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

// GetRateLimitRemaining returns the latest known AniList rate-limit remaining count, or -1 if unknown.
//
//export GetRateLimitRemaining
func GetRateLimitRemaining() C.int {
	return C.int(currentRateLimitRemaining())
}

func bodySnippet(respBody []byte, maxRunes int) string {
	if maxRunes <= 0 {
		return ""
	}
	trimmed := bytes.TrimSpace(respBody)
	if len(trimmed) == 0 {
		return ""
	}
	if maxBytes := maxRunes*4 + 64; len(trimmed) > maxBytes {
		trimmed = trimmed[:maxBytes]
	}
	snippet := strings.TrimSpace(string(trimmed))
	if runes := []rune(snippet); len(runes) > maxRunes {
		return string(runes[:maxRunes])
	}
	return snippet
}

// executeGraphQL executes a GraphQL query and parses the response data into T.
func executeGraphQL[T any](token, query string, variables map[string]any) (*T, error) {
	startedAt := nowFunc()
	ev := httpTelemetryEvent{
		Operation: extractGraphQLOperation(query),
	}

	if secondsLeft, active := rateLimit.checkCooldown(startedAt); active {
		ev.CooldownBlocked = true
		ev.CooldownSeconds = secondsLeft
		ev.DurationMs = nowFunc().Sub(startedAt).Milliseconds()
		recordHttpTelemetry(ev)
		return nil, fmt.Errorf("RATE_LIMITED:%d", secondsLeft)
	}

	q := models.GraphQLQuery{Query: query, Variables: variables}
	body, err := json.Marshal(q)
	if err != nil {
		wrapped := fmt.Errorf("failed to marshal request: %w", err)
		ev.NetworkError = wrapped.Error()
		ev.DurationMs = nowFunc().Sub(startedAt).Milliseconds()
		recordHttpTelemetry(ev)
		return nil, wrapped
	}

	req, err := http.NewRequest("POST", "https://graphql.anilist.co", bytes.NewBuffer(body))
	if err != nil {
		wrapped := fmt.Errorf("failed to create request: %w", err)
		ev.NetworkError = wrapped.Error()
		ev.DurationMs = nowFunc().Sub(startedAt).Milliseconds()
		recordHttpTelemetry(ev)
		return nil, wrapped
	}
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("Accept", "application/json")
	req.Header.Set("User-Agent", "Goodanime/1.0")
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}

	resp, err := httpClient.Do(req)
	if err != nil {
		wrapped := fmt.Errorf("request failed: %w", err)
		ev.NetworkError = wrapped.Error()
		ev.DurationMs = nowFunc().Sub(startedAt).Milliseconds()
		recordHttpTelemetry(ev)
		return nil, wrapped
	}
	defer resp.Body.Close()

	ev.HttpStatus = resp.StatusCode
	setTelemetryHeaders(&ev, resp.Header)

	respBody, err := io.ReadAll(resp.Body)
	if err != nil {
		wrapped := fmt.Errorf("failed to read response: %w", err)
		ev.NetworkError = wrapped.Error()
		ev.DurationMs = nowFunc().Sub(startedAt).Milliseconds()
		recordHttpTelemetry(ev)
		return nil, wrapped
	}

	ev.ResponseBytes = len(respBody)
	now := nowFunc()
	ev.DurationMs = now.Sub(startedAt).Milliseconds()
	retryAfterHeader := rateLimit.updateFromHeaders(resp.Header, now)

	if resp.StatusCode == http.StatusTooManyRequests {
		retryAfter := rateLimit.activateCooldown(retryAfterHeader, now)
		ev.CooldownSeconds = retryAfter
		if snippet := bodySnippet(respBody, 300); snippet != "" {
			ev.NetworkError = snippet
		}
		recordHttpTelemetry(ev)
		return nil, fmt.Errorf("RATE_LIMITED:%d", retryAfter)
	}

	var apiResp models.GraphQLResponse[T]
	unmarshalErr := json.Unmarshal(respBody, &apiResp)
	if unmarshalErr == nil && len(apiResp.Errors) > 0 {
		first := apiResp.Errors[0]
		errMsg := first.Message
		if len(first.Validation) > 0 {
			vBytes, _ := json.Marshal(first.Validation)
			errMsg = fmt.Sprintf("%s: %s", first.Message, string(vBytes))
		}
		maxMsgs := len(apiResp.Errors)
		if maxMsgs > 3 {
			maxMsgs = 3
		}
		telemetryMsgs := make([]string, 0, maxMsgs+1)
		telemetryMsgs = append(telemetryMsgs, errMsg)
		for i := 1; i < maxMsgs; i++ {
			telemetryMsgs = append(telemetryMsgs, apiResp.Errors[i].Message)
		}
		for i, gqlErr := range apiResp.Errors {
			if strings.Contains(strings.ToLower(gqlErr.Message), "too many requests") {
				retryAfter := rateLimit.activateCooldown(retryAfterHeader, now)
				ev.CooldownSeconds = retryAfter
				if i >= maxMsgs {
					telemetryMsgs = append(telemetryMsgs, gqlErr.Message)
				}
				ev.GraphqlError = strings.Join(telemetryMsgs, " | ")
				recordHttpTelemetry(ev)
				return nil, fmt.Errorf("RATE_LIMITED:%d", retryAfter)
			}
		}
		ev.GraphqlError = strings.Join(telemetryMsgs, " | ")
		recordHttpTelemetry(ev)
		return nil, fmt.Errorf("%s", errMsg)
	}

	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		snippet := bodySnippet(respBody, 300)
		var httpErr error
		if snippet != "" {
			httpErr = fmt.Errorf("HTTP error %d: %s - %s", resp.StatusCode, http.StatusText(resp.StatusCode), snippet)
		} else {
			httpErr = fmt.Errorf("HTTP error %d: %s", resp.StatusCode, http.StatusText(resp.StatusCode))
		}
		ev.NetworkError = httpErr.Error()
		recordHttpTelemetry(ev)
		return nil, httpErr
	}

	if unmarshalErr != nil {
		wrapped := fmt.Errorf("failed to parse response: %w", unmarshalErr)
		contentType := resp.Header.Get("Content-Type")
		snippet := bodySnippet(respBody, 300)
		ev.GraphqlError = fmt.Sprintf("parse error (%s): %v | body: %s", contentType, unmarshalErr, snippet)
		recordHttpTelemetry(ev)
		return nil, wrapped
	}

	recordHttpTelemetry(ev)
	return &apiResp.Data, nil
}

// decodeRequest unmarshals a protobuf request message from C memory buffer.
func decodeRequest(reqPtr *C.uint8_t, reqLen C.int, req proto.Message) error {
	var reqBytes []byte
	if reqPtr != nil && reqLen > 0 {
		reqBytes = unsafe.Slice((*byte)(unsafe.Pointer(reqPtr)), int(reqLen))
	}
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

type protoPointer[T any] interface {
	*T
	proto.Message
}

func setProtoError(msg proto.Message, errMsg string) {
	if errMsg == "" {
		return
	}
	refl := msg.ProtoReflect()
	if fd := refl.Descriptor().Fields().ByName("error"); fd != nil {
		refl.Set(fd, protoreflect.ValueOfString(errMsg))
	}
}

func handleFFI[Req any, Resp any, PReq protoPointer[Req], PResp protoPointer[Resp]](
	reqPtr *C.uint8_t,
	reqLen C.int,
	token *C.char,
	outLen *C.int,
	fn func(tk string, req PReq, resp PResp) error,
) (ret *C.uint8_t) {
	var respVal Resp
	resp := PResp(&respVal)
	defer func() {
		if r := recover(); r != nil {
			msg := fmt.Sprintf("backend panic: %v", r)
			recordHttpTelemetry(httpTelemetryEvent{
				Operation:    "ffi_panic",
				NetworkError: msg,
			})
			var zero Resp
			respVal = zero
			setProtoError(resp, msg)
			ret = marshalAndReturn(resp, outLen)
		}
	}()

	tk := C.GoString(token)
	var reqVal Req
	req := PReq(&reqVal)

	if err := decodeRequest(reqPtr, reqLen, req); err != nil {
		setProtoError(resp, err.Error())
		return marshalAndReturn(resp, outLen)
	}

	if err := fn(tk, req, resp); err != nil {
		setProtoError(resp, err.Error())
	}
	return marshalAndReturn(resp, outLen)
}

func handleTokenFFI[Resp any, PResp protoPointer[Resp]](
	token *C.char,
	outLen *C.int,
	fn func(tk string, resp PResp) error,
) (ret *C.uint8_t) {
	var respVal Resp
	resp := PResp(&respVal)
	defer func() {
		if r := recover(); r != nil {
			msg := fmt.Sprintf("backend panic: %v", r)
			recordHttpTelemetry(httpTelemetryEvent{
				Operation:    "ffi_panic",
				NetworkError: msg,
			})
			var zero Resp
			respVal = zero
			setProtoError(resp, msg)
			ret = marshalAndReturn(resp, outLen)
		}
	}()

	tk := C.GoString(token)

	if err := fn(tk, resp); err != nil {
		setProtoError(resp, err.Error())
	}
	return marshalAndReturn(resp, outLen)
}

func normalizePagination(page, perPage, defaultPerPage, maxPerPage int32) (int32, int32) {
	if page <= 0 {
		page = 1
	}
	if perPage <= 0 {
		perPage = defaultPerPage
	}
	if maxPerPage > 0 && perPage > maxPerPage {
		perPage = maxPerPage
	}
	return page, perPage
}

func setPtr[T any](vars map[string]any, key string, val *T) {
	if val != nil {
		vars[key] = *val
	}
}

func setSlice[T any](vars map[string]any, key string, val []T) {
	if len(val) > 0 {
		vars[key] = val
	}
}

func toggleEntityFavourite[Req any, Resp any, PReq protoPointer[Req], PResp protoPointer[Resp]](
	reqPtr *C.uint8_t,
	reqLen C.int,
	token *C.char,
	outLen *C.int,
	mutation string,
	varKey string,
	getID func(PReq) int32,
	setID func(PResp, int32),
) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req PReq, resp PResp) error {
		id := getID(req)
		if _, err := executeGraphQL[any](tk, mutation, map[string]any{varKey: id}); err != nil {
			return err
		}
		setID(resp, id)
		return nil
	})
}
