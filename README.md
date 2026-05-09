# Terraform Remote Backend Setup with S3 & DynamoDB State Locking

## 📌 Project Overview

This project demonstrates how to configure a **Terraform Remote Backend** using:

* **Amazon S3** → To store the Terraform state file remotely
* **Amazon DynamoDB** → To enable Terraform state locking

The project is divided into two parts:

1. `terraform-backend-setup`
   → Creates S3 bucket and DynamoDB table using Terraform

2. `terraform-remote-state-demo`
   → Uses the created S3 bucket and DynamoDB table as Terraform remote backend

This setup helps teams work safely on the same infrastructure without state conflicts.

---

# 🛠️ Technologies Used

* Terraform
* AWS S3
* AWS DynamoDB
* AWS EC2
* AWS CLI

---

# 📂 Project Structure

```bash id="7u3q7w"
project-folder/
│
├── terraform-backend-setup/
│   ├── provider.tf
│   ├── resources.tf
│   ├── terraform.tfstate
│   └── terraform.tfstate.backup
│
├── terraform-remote-state-demo/
│   ├── terraform.tf
│   ├── main.tf
│   ├── .terraform/
│   └── .terraform.lock.hcl
│
└── images/
    ├── 1_Created_S3_bucket_&_store_state_File.png
    ├── 2_Dynamodb_table_created.png
    ├── 3_Before_instance_count.png
    ├── 4_after_instance_count.png
    ├── 5_Created_lockID_stop_to_other_user.png
    ├── 6_User1_creating.png
    ├── 7_User2_getting_error.png
    └── Folder_Structure.png
```

---

# 📸 Folder Structure

![Folder Structure](./images/Folder_Structure.png)

---

# 🚀 Why Remote Backend is Required

By default, Terraform stores state locally:

```bash id="cwz7kl"
terraform.tfstate
```

Problems with local state:

* Not suitable for teams
* Risk of state corruption
* No locking mechanism
* Difficult collaboration

To solve this:

* Store state remotely in S3
* Use DynamoDB for locking

---

# Phase 1: Create Backend Infrastructure

## 📁 Folder: terraform-backend-setup

This Terraform project creates:

* S3 bucket
* DynamoDB table

These resources are later used by the remote backend configuration.

---

# Step 1: Configure AWS CLI

Run:

```bash id="95e8ew"
aws configure
```

Provide:

* AWS Access Key
* AWS Secret Key
* Region
* Output format

Example:

```bash id="obmmpg"
AWS Access Key ID: ********
AWS Secret Access Key: ********
Default region name: ap-south-1
Default output format: json
```

---

# Step 2: Create Provider Configuration

Create `provider.tf`

```hcl id="m22s42"
provider "aws" {
  region = "ap-south-1"
}
```

This connects Terraform with AWS.

---

# Step 3: Create S3 Bucket & DynamoDB Table Using Terraform

Create `resources.tf`

Example resources:

```hcl id="g73ml2"
resource "aws_s3_bucket" "terraform_state" {
  bucket = "first-my-s3-bucket70111"
}

resource "aws_dynamodb_table" "terraform_locks" {
  name         = "my-first-dynamo-table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}
```

---

# 🔍 Resource Explanation

| Resource           | Purpose                          |
| ------------------ | -------------------------------- |
| aws_s3_bucket      | Stores Terraform state file      |
| aws_dynamodb_table | Provides Terraform state locking |

---

# Step 4: Initialize Terraform

Run:

```bash id="21j18d"
terraform init
```

Terraform downloads required providers.

---

# Step 5: Apply Terraform Configuration

Run:

```bash id="tbdjba"
terraform apply
```

Type:

```bash id="jz1wdu"
yes
```

Terraform creates:

* S3 bucket
* DynamoDB table

---

# 📸 S3 Bucket Created

![S3 Bucket](./images/Created_S3_bucket.png)

---

# 📸 DynamoDB Table Created

![DynamoDB Table](./images/2_Dynamodb_table_created.png)

---

# Phase 2: Configure Terraform Remote Backend

## 📁 Folder: terraform-remote-state-demo

This project uses:

* Existing S3 bucket
* Existing DynamoDB table

created in Phase 1.

---

# Step 6: Configure Backend

Create `terraform.tf`

```hcl id="z0wub8"
terraform {
  backend "s3" {
    bucket         = "first-my-s3-bucket70111"
    key            = "terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "my-first-dynamo-table"
  }
}
```

---

# 🔍 Backend Explanation

| Parameter      | Purpose                           |
| -------------- | --------------------------------- |
| bucket         | S3 bucket storing Terraform state |
| key            | Name of state file                |
| region         | AWS region                        |
| dynamodb_table | Table used for state locking      |

---

# Step 7: Create EC2 Resource

Create `main.tf`

```hcl id="xwqdzp"
provider "aws" {
  region = "ap-south-1"
}

resource "aws_instance" "my_ec2_instance" {
  count         = 1
  ami           = "ami-034a8236c75419857"
  instance_type = "t2.micro"

  tags = {
    name = "my-instance-01"
  }
}
```

---

# Step 8: Initialize Remote Backend

Run:

```bash id="3xmw2x"
terraform init
```

Terraform now:

* Connects to S3 backend
* Uses DynamoDB locking
* Stores state remotely

Expected output:

```bash id="vl3m0u"
Terraform has been successfully initialized!
```

---

# Step 9: Create Infrastructure

Run:

```bash id="7evjhi"
terraform apply
```

Terraform:

* Creates EC2 instance
* Stores state file in S3
* Uses DynamoDB locking

---

# 📸 Terraform State File Stored in S3

![Terraform State](./images/1_Created_S3_bucket_&_store_state_File.png)

---

# Step 10: Modify Infrastructure

Initially:

```hcl id="44k1du"
count = 1
```

---

# 📸 Before Updating Instance Count

![Before Count](./images/3_Before_instance_count.png)

---

Update:

```hcl id="m0l9p2"
count = 2
```

Terraform creates one additional EC2 instance.

---

# 📸 After Updating Instance Count

![After Count](./images/4_after_instance_count.png)

---

# 🔒 Terraform State Locking

Terraform uses DynamoDB to prevent multiple users from modifying infrastructure simultaneously.

---

# Step 11: User1 Starts Terraform Apply

User1 runs:

```bash id="t9gbfx"
terraform apply
```

Terraform creates temporary lock in DynamoDB.

---

# 📸 User1 Running Terraform Apply

![User1 Apply](./images/6_User1_creating.png)

---

# Step 12: LockID Created in DynamoDB

When apply operation starts:

* Terraform inserts LockID entry
* State file becomes locked

---

# 📸 LockID Created

![LockID](./images/5_Created_lockID_stop_to_other_user.png)

---

# Step 13: User2 Attempts Terraform Apply

While User1 apply is running, User2 executes:

```bash id="r4vxga"
terraform apply
```

Terraform checks DynamoDB lock.

Since lock already exists:

* User2 operation is blocked
* Infrastructure remains safe

---

# 📸 User2 Getting Lock Error

![User2 Error](./images/7_User2_getting_error.png)

---

# 🔍 Lock Error Explanation

Example error:

```bash id="r0h5c2"
Error acquiring the state lock
```

Meaning:

* Another Terraform operation is already running
* Wait until current operation completes

---

# 🧹 Force Unlock (If Needed)

If Terraform crashes unexpectedly:

```bash id="8t8n7j"
terraform force-unlock LOCK_ID
```

Example:

```bash id="aezh6k"
terraform force-unlock ab3183c4-839b
```

---

# ✅ Advantages of Remote Backend

* Shared Terraform state
* Team collaboration support
* Prevents state conflicts
* Automatic state locking
* Safer infrastructure management
* Industry standard DevOps workflow
* Consistent state across environments
* Easier recovery from failures

---

# 📘 Key Learnings

In this project, we learned:

* How to create backend infrastructure using Terraform
* How Terraform remote backend works
* How to store state in S3
* How DynamoDB locking prevents conflicts
* How multiple users safely work on same infrastructure
* Real-world Terraform collaboration workflow

---

# ✅ Conclusion

This project demonstrates complete Terraform remote backend setup using:

* S3 for remote state storage
* DynamoDB for state locking

The project also shows how Terraform prevents multiple users from applying infrastructure changes simultaneously, making infrastructure management safe and reliable in team environments.
