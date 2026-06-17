# Looker view over the dbt mart `fct_claims` (claim grain).
# Demonstrates dimensions, dimension_groups, and measures incl. ratio metrics.

view: fct_claims {
  sql_table_name: main.fct_claims ;;

  # ---------- Dimensions ----------
  dimension: claim_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.claim_id ;;
  }
  dimension: claim_status {
    type: string
    sql: ${TABLE}.claim_status ;;
  }
  dimension: plan_type {
    type: string
    sql: ${TABLE}.plan_type ;;
  }
  dimension: provider_specialty {
    type: string
    sql: ${TABLE}.provider_specialty ;;
  }
  dimension: denial_category {
    type: string
    sql: ${TABLE}.denial_category ;;
  }
  dimension: payer_id {
    type: string
    sql: ${TABLE}.payer_id ;;
  }
  dimension: risk_score {
    type: number
    sql: ${TABLE}.risk_score ;;
  }
  dimension: days_to_payment {
    type: number
    sql: ${TABLE}.days_to_payment ;;
  }
  dimension: days_to_submission {
    type: number
    sql: ${TABLE}.days_to_submission ;;
  }
  dimension_group: service {
    type: time
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}.service_date ;;
  }

  # ---------- Measures ----------
  measure: claim_count {
    type: count
    drill_fields: [claim_id, claim_status, plan_type, provider_specialty]
  }
  measure: denied_claims {
    type: sum
    sql: ${TABLE}.is_denied ;;
  }
  measure: adjudicated_claims {
    type: sum
    sql: ${TABLE}.is_adjudicated ;;
  }
  measure: paid_claims {
    type: sum
    sql: ${TABLE}.is_paid ;;
  }
  measure: denial_rate {
    type: number
    sql: 1.0 * ${denied_claims} / nullif(${adjudicated_claims}, 0) ;;
    value_format_name: percent_1
    description: "Denied claims / adjudicated claims."
  }
  measure: first_pass_acceptance_rate {
    type: number
    sql: 1.0 * ${paid_claims} / nullif(${adjudicated_claims}, 0) ;;
    value_format_name: percent_1
  }
  measure: avg_days_to_payment {
    type: average
    sql: ${TABLE}.days_to_payment ;;
    value_format_name: decimal_1
  }
  measure: total_billed {
    type: sum
    sql: ${TABLE}.billed_amount ;;
    value_format_name: usd
  }
  measure: total_paid {
    type: sum
    sql: ${TABLE}.paid_amount ;;
    value_format_name: usd
  }
  measure: collection_rate {
    type: number
    sql: 1.0 * ${total_paid} / nullif(${total_billed}, 0) ;;
    value_format_name: percent_1
  }
}
