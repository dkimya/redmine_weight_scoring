module IssuePatch
  def self.included(base)
    base.class_eval do
      validate :validate_ticket_weight_rules
      before_save :track_weight_changes
      
      # Get the Ticket Weight custom field
      def ticket_weight_field
        @ticket_weight_field ||= IssueCustomField.find_by(name: 'Ticket Weight')
      end
      
      # Get the current weight value
      def ticket_weight
        return nil unless ticket_weight_field
        custom_field_value(ticket_weight_field)&.to_i
      end
      
      # Check if weight has been set
      def weight_set?
        ticket_weight.present? && ticket_weight > 0
      end
      
      # Check if issue is in progress or beyond
      def in_progress_or_beyond?
        return false unless status
        # Customize these status names based on your workflow
        progress_statuses = ['In Progress', 'Resolved', 'Feedback', 'Closed']
        progress_statuses.include?(status.name)
      end
      
      private
      
      def validate_ticket_weight_rules
        settings = Setting.plugin_redmine_weight_scoring
        
        # Rule 1: Weight must be set before work starts (In Progress)
        if in_progress_or_beyond? && !weight_set?
          errors.add(:base, "Ticket weight must be set before moving to '#{status.name}' status")
        end
        
        # Rule 2: Weight cannot be changed after In Progress
        if settings['lock_weight_after_in_progress'] == '1'
          if weight_changed_after_in_progress?
            errors.add(:base, "Ticket weight cannot be changed after the issue is In Progress")
          end
        end
      end
      
      def track_weight_changes
        @previous_weight = ticket_weight_was if ticket_weight_field
      end
      
      def weight_changed_after_in_progress?
        return false unless ticket_weight_field
        return false if new_record?
        
        # Check if weight is being changed
        weight_custom_value = custom_field_values.find { |v| v.custom_field_id == ticket_weight_field.id }
        return false unless weight_custom_value&.value_changed?
        
        # Check if issue was already in progress
        if status_id_was.present?
          old_status = IssueStatus.find_by(id: status_id_was)
          return true if old_status && ['In Progress', 'Resolved', 'Feedback', 'Closed'].include?(old_status.name)
        end
        
        false
      end
      
      # Calculate ticket score
      def calculate_ticket_score
        return 0 unless weight_set?
        
        weight = ticket_weight
        completion_factor = get_completion_factor
        quality_factor = get_quality_factor
        
        (weight * completion_factor * quality_factor).round(2)
      end
      
      def get_completion_factor
        settings = Setting.plugin_redmine_weight_scoring
        delivery_status_field = IssueCustomField.find_by(name: 'Delivery Status')
        return 1.0 unless delivery_status_field
        
        delivery_status = custom_field_value(delivery_status_field)
        
        case delivery_status
        when 'On time'
          settings['completion_on_time'].to_f
        when 'Late'
          settings['completion_late'].to_f
        when 'Reopened'
          settings['completion_reopened'].to_f
        else
          1.0
        end
      end
      
      def get_quality_factor
        settings = Setting.plugin_redmine_weight_scoring
        quality_field = IssueCustomField.find_by(name: 'Quality Outcome')
        return 1.0 unless quality_field
        
        quality = custom_field_value(quality_field)
        
        case quality
        when 'No rework'
          settings['quality_no_rework'].to_f
        when 'Minor rework'
          settings['quality_minor_rework'].to_f
        when 'Major rework'
          settings['quality_major_rework'].to_f
        else
          1.0
        end
      end
    end
  end
end

# Apply the patch
Issue.include(IssuePatch)
