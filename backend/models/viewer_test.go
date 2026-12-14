package models

import "testing"

func TestViewerToProtoDisplayAdultContent(t *testing.T) {
	tests := []struct {
		name    string
		options *ViewerOptions
		want    bool
	}{
		{
			name:    "display adult content enabled",
			options: &ViewerOptions{DisplayAdultContent: true},
			want:    true,
		},
		{
			name:    "display adult content disabled",
			options: &ViewerOptions{DisplayAdultContent: false},
			want:    false,
		},
		{
			name:    "nil options defaults to false",
			options: nil,
			want:    false,
		},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			v := &Viewer{
				ID:      1,
				Name:    "test",
				Options: tc.options,
			}
			got := v.ToProto()
			if got == nil {
				t.Fatal("expected non-nil proto viewer")
			}
			if got.DisplayAdultContent != tc.want {
				t.Fatalf("DisplayAdultContent = %v, want %v", got.DisplayAdultContent, tc.want)
			}
		})
	}
}
