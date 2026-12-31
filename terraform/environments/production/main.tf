data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = var.source_dir
  output_path = var.output_zip_path
  # テストを動かしたあとにできる __pycache__ は zip に入れない
  # （入れると CD と CI で zip のハッシュが変わり、plan に毎回 Lambda の差分が出る）
  excludes = ["**/__pycache__/**"]
}

module "feed_release" {
  source = "../../modules/feed-release"

  config_bucket_name = var.config_bucket_name

  state_table_name = var.state_table_name

  lambda_function_name    = var.lambda_function_name
  lambda_zip_path         = data.archive_file.lambda_zip.output_path
  lambda_source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  lambda_timeout          = var.lambda_timeout
  lambda_memory_size      = var.lambda_memory_size

  schedule_expression = var.schedule_expression

  cloudwatch_log_retention_days = var.cloudwatch_log_retention_days

  resource_group_name                 = var.resource_group_name
  create_comprehensive_resource_group = var.create_comprehensive_resource_group

  tags = var.tags
}
