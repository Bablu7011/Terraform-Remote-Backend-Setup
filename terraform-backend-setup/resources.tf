resource "aws_s3_bucket" "my_S3_bucket" {
	bucket = "first-my-s3-bucket70111"
}


resource "aws_dynamodb_table" "my_dynamo_table" {
	name = "my-first-dynamo-table"
	billing_mode = "PAY_PER_REQUEST"
	hash_key = "LockID"
	attribute  {
	name = "LockID"
	type = "S"

}
}
