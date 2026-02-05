class WeightReportsController < ApplicationController
  before_action :require_login
  before_action :authorize_global
  
  def index
    @year = params[:year]&.to_i || Date.today.year
    @month = params[:month]&.to_i || Date.today.month
    
    # Get date range
    @start_date = Date.new(@year, @month, 1)
    @end_date = @start_date.end_of_month
    
    # Get all closed/resolved issues in the period
    @issues = Issue.where(status: IssueStatus.where(is_closed: true))
                   .where('updated_on >= ? AND updated_on <= ?', @start_date, @end_date)
                   .includes(:assigned_to, :custom_values)
    
    # Calculate scores per employee
    @employee_scores = calculate_employee_scores(@issues)
    
    # Overall statistics
    @total_issues = @issues.count
    @total_weight = @issues.sum { |i| i.ticket_weight || 0 }
    @total_score = @employee_scores.values.sum
  end
  
  def employee
    @user = User.find(params[:id])
    @year = params[:year]&.to_i || Date.today.year
    @month = params[:month]&.to_i || Date.today.month
    
    @start_date = Date.new(@year, @month, 1)
    @end_date = @start_date.end_of_month
    
    # Get user's issues
    @issues = Issue.where(assigned_to_id: @user.id)
                   .where(status: IssueStatus.where(is_closed: true))
                   .where('updated_on >= ? AND updated_on <= ?', @start_date, @end_date)
                   .includes(:custom_values, :status, :tracker)
    
    # Calculate detailed breakdown
    @issue_details = @issues.map do |issue|
      {
        issue: issue,
        weight: issue.ticket_weight || 0,
        completion_factor: issue.get_completion_factor,
        quality_factor: issue.get_quality_factor,
        score: issue.calculate_ticket_score
      }
    end
    
    @total_score = @issue_details.sum { |d| d[:score] }
  end
  
  def team
    @project = Project.find(params[:project_id]) if params[:project_id]
    @year = params[:year]&.to_i || Date.today.year
    @month = params[:month]&.to_i || Date.today.month
    
    @start_date = Date.new(@year, @month, 1)
    @end_date = @start_date.end_of_month
    
    # Base query
    scope = Issue.where(status: IssueStatus.where(is_closed: true))
                 .where('updated_on >= ? AND updated_on <= ?', @start_date, @end_date)
    
    scope = scope.where(project_id: @project.id) if @project
    
    @issues = scope.includes(:assigned_to, :custom_values, :project)
    @employee_scores = calculate_employee_scores(@issues)
  end
  
  private
  
  def calculate_employee_scores(issues)
    scores = Hash.new(0)
    
    issues.group_by(&:assigned_to).each do |user, user_issues|
      next unless user # Skip unassigned issues
      
      user_issues.each do |issue|
        scores[user] += issue.calculate_ticket_score
      end
    end
    
    scores.sort_by { |user, score| -score }.to_h
  end
  
  def authorize_global
    unless User.current.admin? || User.current.allowed_to?(:view_weight_reports, nil, global: true)
      render_403
    end
  end
end
