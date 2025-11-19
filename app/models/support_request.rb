class SupportRequest < ApplicationRecord
  belongs_to :user, optional: true

  enum :request_type, {
    general: 0,
    feature_request: 1,
    bug_report: 2,
    billing: 3,
    other: 4
  }

  enum :status, {
    open: 0,
    closed: 1,
    solved: 2
  }

  validates :request_type, presence: true
  validates :email, presence: true, format: URI::MailTo::EMAIL_REGEXP
  validates :subject, presence: true, length: { minimum: 10 }
  validates :message, presence: true, length: { minimum: 20 }
  validate :metadata_must_be_hash


  private

  def metadata_must_be_hash
    errors.add(:metadata, "must be a JSON object") unless metadata.is_a?(Hash)
  end
end
