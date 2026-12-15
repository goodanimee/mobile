package models

import "testing"

func TestViewerToProtoDisplayAdultContent(t *testing.T) {
	tests := []struct {
		name              string
		options           *ViewerOptions
		wantAdult         bool
		wantAdultInSearch bool
		wantAdultActivity bool
	}{
		{
			name: "all adult options enabled",
			options: &ViewerOptions{
				DisplayAdultContent:         true,
				IncludeAdultContentInSearch: true,
				DisplayAdultActivities:      true,
			},
			wantAdult:         true,
			wantAdultInSearch: true,
			wantAdultActivity: true,
		},
		{
			name: "granular adult options toggled independently",
			options: &ViewerOptions{
				DisplayAdultContent:         true,
				IncludeAdultContentInSearch: false,
				DisplayAdultActivities:      true,
			},
			wantAdult:         true,
			wantAdultInSearch: false,
			wantAdultActivity: true,
		},
		{
			name: "all adult options disabled",
			options: &ViewerOptions{
				DisplayAdultContent:         false,
				IncludeAdultContentInSearch: false,
				DisplayAdultActivities:      false,
			},
			wantAdult:         false,
			wantAdultInSearch: false,
			wantAdultActivity: false,
		},
		{
			name:              "nil options defaults to false",
			options:           nil,
			wantAdult:         false,
			wantAdultInSearch: false,
			wantAdultActivity: false,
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
			if got.DisplayAdultContent != tc.wantAdult {
				t.Fatalf("DisplayAdultContent = %v, want %v", got.DisplayAdultContent, tc.wantAdult)
			}
			if got.IncludeAdultContentInSearch != tc.wantAdultInSearch {
				t.Fatalf("IncludeAdultContentInSearch = %v, want %v", got.IncludeAdultContentInSearch, tc.wantAdultInSearch)
			}
			if got.DisplayAdultActivities != tc.wantAdultActivity {
				t.Fatalf("DisplayAdultActivities = %v, want %v", got.DisplayAdultActivities, tc.wantAdultActivity)
			}
		})
	}
}
