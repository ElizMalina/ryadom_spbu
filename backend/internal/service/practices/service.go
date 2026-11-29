package practices

import (
	"context"
	"slices"
	"strings"

	"golang.org/x/text/unicode/norm"

	"github.com/mshipilov5/Ryadom_spbu/backend/internal/core"
)

type service struct {
	store core.PracticesStore
}

func New(store core.PracticesStore) core.PracticesService {
	return &service{store: store}
}

func (s *service) ListPublished(ctx context.Context, options core.PracticeListOptions) ([]core.Practice, error) {
	if options.Kind != "" {
		if _, ok := core.PracticeKinds[options.Kind]; !ok {
			return nil, core.ValidationError{Message: "Параметр kind имеет недопустимое значение"}
		}
	}

	practices, err := s.store.ListPublished(ctx)
	if err != nil {
		return nil, err
	}

	terms := strings.Fields(normalizeSearch(options.Query))
	filtered := make([]core.Practice, 0, len(practices))
	for _, practice := range practices {
		if options.Kind != "" && practice.Kind != options.Kind {
			continue
		}
		if !matchesTags(practice.Tags, options.Tags) || !matchesQuery(practice, terms) {
			continue
		}

		filtered = append(filtered, practice)
	}

	return filtered, nil
}

func (s *service) GetPublishedBySlug(ctx context.Context, slug string) (core.Practice, error) {
	return s.store.GetPublishedBySlug(ctx, slug)
}

// Labels match the search fields that the catalog exposes to readers.
var kindLabels = map[string]string{
	core.PracticeKindBreathing:   "Дыхание",
	core.PracticeKindGrounding:   "Заземление",
	core.PracticeKindStress:      "Стресс",
	core.PracticeKindMindfulness: "Осознанность",
	core.PracticeKindChecklist:   "Чек-лист",
}

func normalizeSearch(value string) string {
	return strings.ReplaceAll(strings.ToLower(norm.NFKC.String(value)), "ё", "е")
}

func matchesTags(available, required []string) bool {
	for _, tag := range required {
		if !slices.Contains(available, tag) {
			return false
		}
	}
	return true
}

func matchesQuery(practice core.Practice, terms []string) bool {
	if len(terms) == 0 {
		return true
	}
	fields := []string{practice.Title, practice.Summary, kindLabels[practice.Kind], practice.BeforeStart, practice.Important}
	fields = append(fields, practice.Tags...)
	fields = append(fields, practice.Steps...)
	fields = append(fields, practice.Boundaries...)
	searchable := normalizeSearch(strings.Join(fields, " "))
	for _, term := range terms {
		if !strings.Contains(searchable, term) {
			return false
		}
	}
	return true
}
