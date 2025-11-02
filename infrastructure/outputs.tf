output "glue_script_bucket_name" {
  value = aws_s3_bucket.glue_script_bucket.bucket
}

output "pending_files_bucket_name" {
  value = aws_s3_bucket.pending_files.bucket
}