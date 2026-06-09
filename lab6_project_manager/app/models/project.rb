class Project < ApplicationRecord
  enum :status, { planned: 0, in_progress: 1, completed: 2, cancelled: 3 }

  belongs_to :category
  has_many :team_members, dependent: :destroy
  has_many :taggings, dependent: :destroy
  has_many :tags, through: :taggings

  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :client, presence: true
  validates :description, presence: true
  validates :budget, numericality: { greater_than_or_equal_to: 0 }
  validates :deadline, presence: true
  validate :deadline_after_start_date

  scope :completed, -> { where(status: :completed) }
  scope :in_progress, -> { where(status: :in_progress) }
  scope :large_budget, -> { where("budget >= ?", 50_000) }
  scope :deadline_soon, -> { where(deadline: Date.current..Date.current + 7.days) }

  private

  def deadline_after_start_date
    return if start_date.blank? || deadline.blank?
    return if deadline > start_date

    errors.add(:deadline, "must be after start date")
  end
end