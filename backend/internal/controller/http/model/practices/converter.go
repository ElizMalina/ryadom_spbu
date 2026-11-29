package practices

import "github.com/mshipilov5/Ryadom_spbu/backend/internal/core"

func PreviewFromPractice(practice core.Practice) PracticePreviewResponse {
	return PracticePreviewResponse{
		Slug:              practice.Slug,
		Kind:              practice.Kind,
		Title:             practice.Title,
		Summary:           practice.Summary,
		DurationMinutes:   practice.DurationMinutes,
		DurationEstimated: practice.DurationEstimated,
		Tags:              append([]string{}, practice.Tags...),
	}
}

func DetailFromPractice(practice core.Practice) PracticeDetailResponse {
	return PracticeDetailResponse{
		PracticePreviewResponse: PreviewFromPractice(practice),
		Steps:                   append([]string{}, practice.Steps...),
		Boundaries:              append([]string{}, practice.Boundaries...),
		BeforeStart:             practice.BeforeStart,
		Important:               practice.Important,
	}
}
