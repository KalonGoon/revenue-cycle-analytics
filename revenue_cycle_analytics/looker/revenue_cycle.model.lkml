# Looker model: connection + explore for the revenue-cycle analytics project.
connection: "claims_warehouse"

include: "/views/*.view.lkml"
include: "/dashboards/*.dashboard.lkml"

explore: fct_claims {
  label: "Revenue Cycle - Claims"
  description: "Claim-grain explore for denial, payment-timeliness, and collection analysis."
}
