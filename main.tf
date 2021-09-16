resource "github_team" "dataworks" {
  name    = "DataWorks"
  privacy = "closed"
}

resource "github_team" "dataworks_admins" {
  name    = "DataWorksAdmins"
  privacy = "closed"
}

locals {
  common_labels = [
    {
      name   = "invalid"
      colour = "000000"
    }
  ]
  common_topics = [
    "govuk",
    "hacktoberfest",
  ]
  aws_topics = [
    "aws",
    "terraform",
    "infrastructure",
    "infrastructure-as-code",
  ]
}
