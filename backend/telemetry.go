package main

/*
#include <stdlib.h>
#include <stdint.h>
*/
import "C"

import (
	"encoding/json"
	"net/http"
	"regexp"
	"sync"
)

const (
	maxTelemetryEvents    = 128
	maxTelemetryTextRunes = 512
)

var (
	graphqlOperationPattern = regexp.MustCompile("^(?:[\\s,]|#[^\\n]*\\n)*(?:query|mutation)\\s+([_A-Za-z][_0-9A-Za-z]*)\\b")
	bearerTokenPattern      = regexp.MustCompile("(?i)Bearer\\s+[^\\s,;)'\"]+")
	graphqlOpCache          sync.Map
)

type httpTelemetryEvent struct {
	TsMs               int64  `json:"tsMs"`
	Operation          string `json:"operation"`
	HttpStatus         int    `json:"httpStatus,omitempty"`
	DurationMs         int64  `json:"durationMs"`
	ResponseBytes      int    `json:"responseBytes,omitempty"`
	RateLimitLimit     string `json:"rateLimitLimit,omitempty"`
	RateLimitRemaining string `json:"rateLimitRemaining,omitempty"`
	RateLimitReset     string `json:"rateLimitReset,omitempty"`
	RetryAfter         string `json:"retryAfter,omitempty"`
	CooldownBlocked    bool   `json:"cooldownBlocked,omitempty"`
	CooldownSeconds    int    `json:"cooldownSeconds,omitempty"`
	DroppedCount       int    `json:"droppedCount,omitempty"`
	GraphqlError       string `json:"graphqlError,omitempty"`
	NetworkError       string `json:"networkError,omitempty"`
}

type httpTelemetryBuffer struct {
	mu      sync.Mutex
	events  [maxTelemetryEvents]httpTelemetryEvent
	head    int
	count   int
	dropped int
}

var telemetryBuffer = &httpTelemetryBuffer{}

func (b *httpTelemetryBuffer) push(ev httpTelemetryEvent) {
	b.mu.Lock()
	defer b.mu.Unlock()
	if b.count < maxTelemetryEvents {
		b.events[(b.head+b.count)%maxTelemetryEvents] = ev
		b.count++
		return
	}
	b.events[b.head] = ev
	b.head = (b.head + 1) % maxTelemetryEvents
	b.dropped++
}

func (b *httpTelemetryBuffer) drain() []httpTelemetryEvent {
	b.mu.Lock()
	defer b.mu.Unlock()
	if b.count == 0 && b.dropped == 0 {
		return nil
	}
	extra := 0
	if b.dropped > 0 {
		extra = 1
	}
	out := make([]httpTelemetryEvent, 0, b.count+extra)
	if b.dropped > 0 {
		out = append(out, httpTelemetryEvent{
			TsMs:         nowFunc().UnixMilli(),
			Operation:    "telemetry_overflow",
			DroppedCount: b.dropped,
		})
		b.dropped = 0
	}
	for i := 0; i < b.count; i++ {
		out = append(out, b.events[(b.head+i)%maxTelemetryEvents])
	}
	clear(b.events[:])
	b.head = 0
	b.count = 0
	return out
}

func extractGraphQLOperation(query string) string {
	if cached, ok := graphqlOpCache.Load(query); ok {
		return cached.(string)
	}
	op := "anonymous"
	if matches := graphqlOperationPattern.FindStringSubmatch(query); len(matches) >= 2 {
		op = matches[1]
	}
	graphqlOpCache.Store(query, op)
	return op
}

func sanitizeTelemetryText(s string) string {
	if s == "" {
		return ""
	}
	redacted := bearerTokenPattern.ReplaceAllString(s, "Bearer [REDACTED]")
	if runes := []rune(redacted); len(runes) > maxTelemetryTextRunes {
		return string(runes[:maxTelemetryTextRunes])
	}
	return redacted
}

func setTelemetryHeaders(ev *httpTelemetryEvent, headers http.Header) {
	ev.RateLimitLimit = headers.Get("X-RateLimit-Limit")
	ev.RateLimitRemaining = headers.Get("X-RateLimit-Remaining")
	ev.RateLimitReset = headers.Get("X-RateLimit-Reset")
	ev.RetryAfter = headers.Get("Retry-After")
}

func recordHttpTelemetry(ev httpTelemetryEvent) {
	if ev.TsMs == 0 {
		ev.TsMs = nowFunc().UnixMilli()
	}
	ev.GraphqlError = sanitizeTelemetryText(ev.GraphqlError)
	ev.NetworkError = sanitizeTelemetryText(ev.NetworkError)
	telemetryBuffer.push(ev)
}

// DrainHttpTelemetry returns and clears buffered HTTP telemetry events as JSON.
//
//export DrainHttpTelemetry
func DrainHttpTelemetry(outLen *C.int) *C.uint8_t {
	events := telemetryBuffer.drain()
	if len(events) == 0 {
		*outLen = 0
		return nil
	}
	data, err := json.Marshal(events)
	if err != nil {
		*outLen = -1
		return nil
	}
	*outLen = C.int(len(data))
	return (*C.uint8_t)(C.CBytes(data))
}
