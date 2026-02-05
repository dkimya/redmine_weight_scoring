# Redmine Weight Scoring Plugin
Redmine::Plugin.register :redmine_weight_scoring do
  name 'Redmine Weight Scoring'
  author 'Your Name'
  description 'Employee performance tracking based on ticket weight, quality, and delivery'
  version '1.0.0'
  url 'https://github.com/yourname/redmine_weight_scoring'
  
  # Add menu item for reports
  menu :top_menu, :weight_reports, 
       { controller: 'weight_reports', action: 'index' }, 
       caption: 'Performance Reports',
       if: Proc.new { User.current.admin? || User.current.allowed_to?(:view_weight_reports, nil, global: true) }
  
  # Add permissions
  project_module :issue_tracking do
    permission :approve_ticket_weight, {}, require: :member
    permission :view_weight_reports, { weight_reports: [:index, :employee, :team] }, require: :member
  end
  
  # Settings
  settings default: {
    'weight_values' => '1,3,5,8,13',
    'require_weight_approval' => '1',
    'lock_weight_after_in_progress' => '1',
    'completion_on_time' => '1.0',
    'completion_late' => '0.8',
    'completion_reopened' => '0.6',
    'quality_no_rework' => '1.0',
    'quality_minor_rework' => '0.9',
    'quality_major_rework' => '0.7'
  }, partial: 'settings/weight_scoring_settings'
end

# Load patches and controllers
Rails.configuration.to_prepare do
  require_dependency File.expand_path('../lib/issue_patch', __FILE__)
  require_dependency File.expand_path('../app/controllers/weight_reports_controller', __FILE__)
end
