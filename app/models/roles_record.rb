# app/models/roles_record.rb
class RolesRecord < ApplicationRecord
  self.abstract_class = true
  # Force normal primary connection; avoids the AR 8 "role" keyword confusion
  connects_to database: { writing: :primary }
end
