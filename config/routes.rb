get 'weight_reports', to: 'weight_reports#index'
get 'weight_reports/employee/:id', to: 'weight_reports#employee', as: 'employee_weight_reports'
get 'weight_reports/team', to: 'weight_reports#team'
