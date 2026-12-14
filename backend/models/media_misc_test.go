package models

import "testing"

func TestMediaTagToProtoIsAdult(t *testing.T) {
	tests := []struct {
		name    string
		isAdult bool
	}{
		{
			name:    "adult tag",
			isAdult: true,
		},
		{
			name:    "non-adult tag",
			isAdult: false,
		},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			tag := &MediaTag{
				ID:      42,
				Name:    "Test Tag",
				IsAdult: tc.isAdult,
			}
			got := tag.ToProto()
			if got == nil {
				t.Fatal("expected non-nil proto tag")
			}
			if got.IsAdult != tc.isAdult {
				t.Fatalf("IsAdult = %v, want %v", got.IsAdult, tc.isAdult)
			}
		})
	}
}
