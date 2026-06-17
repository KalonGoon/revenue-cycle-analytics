- dashboard: revenue_cycle_overview
  title: Revenue Cycle Overview
  layout: newspaper
  preferred_viewer: dashboards-next

  filters:
  - name: service_month
    title: Service Month
    type: field_filter
    explore: fct_claims
    field: fct_claims.service_month

  elements:
  - title: Denial Rate by Month
    type: looker_line
    explore: fct_claims
    dimensions: [fct_claims.service_month]
    measures: [fct_claims.denial_rate]
    listen:
      service_month: fct_claims.service_month
    row: 0
    col: 0
    width: 12
    height: 6

  - title: Avg Days to Payment by Month
    type: looker_line
    explore: fct_claims
    dimensions: [fct_claims.service_month]
    measures: [fct_claims.avg_days_to_payment]
    row: 0
    col: 12
    width: 12
    height: 6

  - title: Denials by Category
    type: looker_bar
    explore: fct_claims
    dimensions: [fct_claims.denial_category]
    measures: [fct_claims.denied_claims]
    sorts: [fct_claims.denied_claims desc]
    row: 6
    col: 0
    width: 12
    height: 7

  - title: Denial Rate by Specialty
    type: looker_bar
    explore: fct_claims
    dimensions: [fct_claims.provider_specialty]
    measures: [fct_claims.denial_rate]
    sorts: [fct_claims.denial_rate desc]
    row: 6
    col: 12
    width: 12
    height: 7
