class CharacterPolicy < ApplicationPolicy
  def show?
    # Anyone can view a character that is not hidden
    # Or owner can view their own hidden characters
    !record.hidden? || owner?
  end

  def create?
    user.present?
  end

  def new?
    create?
  end

  def update?
    owner?
  end

  def edit?
    update?
  end

  def destroy?
    owner?
  end

  def import?
    user&.admin?
  end

  private

  def owner?
    user.present? && record.managed_by?(user)
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user
        # Logged-in users see all their own characters plus public characters
        scope.where(hidden: false).or(scope.where(user_id: user.id))
      else
        # Anonymous users only see public characters
        scope.where(hidden: false)
      end
    end
  end
end
