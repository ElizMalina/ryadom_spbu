package practices

import (
	"context"
	"fmt"

	"github.com/google/uuid"
	"github.com/mshipilov5/Ryadom_spbu/backend/internal/core"
	"gorm.io/gorm"
)

func (s *store) ListPending(ctx context.Context) ([]core.PracticeSubmission, error) {
	var items []core.PracticeSubmission
	err := s.DB.WithContext(ctx).Raw(`
		SELECT p.*, s.id AS submission_id, s.created_at AS submitted_at
		FROM practice_submissions s JOIN practices p ON p.id = s.practice_id
		WHERE s.status = 'pending'
		ORDER BY s.created_at DESC, s.id DESC
	`).Scan(&items).Error
	if err != nil {
		return nil, fmt.Errorf("list practice submissions: %w", err)
	}
	return items, nil
}

func (s *store) Submit(ctx context.Context, authorID string, practice core.Practice) (string, error) {
	id := uuid.NewString()
	practice.Slug = "custom-" + id
	practice.Status = "draft"
	err := s.DB.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		if err := tx.Create(&practice).Error; err != nil {
			return err
		}
		return tx.Exec(`
			INSERT INTO practice_submissions (id, practice_id, author_id)
			VALUES (?, ?, ?)
		`, id, practice.ID, authorID).Error
	})
	if err != nil {
		return "", fmt.Errorf("submit practice: %w", err)
	}
	return id, nil
}

func (s *store) Decide(ctx context.Context, id, reviewerID, status string) error {
	err := s.DB.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		var practiceID int64
		result := tx.Raw(`
			UPDATE practice_submissions
			SET status = ?, reviewed_by = ?, reviewed_at = NOW()
			WHERE id = ? AND status = 'pending'
			RETURNING practice_id
		`, status, reviewerID, id).Scan(&practiceID)
		if result.Error != nil {
			return result.Error
		}
		if result.RowsAffected == 0 {
			return core.ErrPracticeNotFound
		}
		if status == "approved" {
			return tx.Exec(`
				UPDATE practices SET status = 'published', published_at = NOW(), updated_at = NOW()
				WHERE id = ?
			`, practiceID).Error
		}
		return nil
	})
	if err != nil {
		return fmt.Errorf("review practice: %w", err)
	}
	return nil
}
