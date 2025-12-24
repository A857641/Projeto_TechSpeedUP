resource "github_repository" "iis_app" {
  name = "repos-iis"
  #private     = false
  visibility = "public"
  auto_init  = false
  has_issues = true
  has_wiki   = false
}