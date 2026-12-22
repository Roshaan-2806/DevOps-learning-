# Deploying wordpress using Terraform 

I deployed a WordPress application on AWS using Terraform and Infrastructure as Code (IaC). I configured and launched an EC2 instance with a bash user data script to automatically download WordPress, install its dependencies and configure the application on first boot, without manually accessing the instance.

## Setting up the provider

   - I created a main.tf file to define my terrafomr configuration
   - Inside this file, I first created and configured the provider to AWS as I would be using AWS
   - The aws provider allows terraform to manage aws resources
   - I then defined region to be london for this project - eu-west-2

## Creating the EC2 instance
   - I created a resource block for the EC2 instance
   - This declares the EC2 instance to be created, with the name for terraform to recognise it internally
   - I then input an *AMI* value and *instance type* I want to use
   - This defines the EC2 instance that terraform will provision when terraform apply is executed.

## Security Group 
   - I created a security group resource block - This will define our traffic rules for this instance
   - I configured ingress rules to allow HTTP and HTTPS traffic on ports 80 and 443 respectively, using separate resource blocks for each
   - I created another resource block where I allowed all outbound on egress using "-1". This tells terraform to allow all traffic remoiving the need for to and from ports to be declared.
   - Egress *Ip_protocol = "-1"* allows the instance to download *WordPress* and it's dependencies
   - I linked all 3 resource blocks (2 ingress and 1 egress) to the security group using the security group ID
   - I then attached this security group to the Instance

    Future improvement for the Security group:
     - Althought I allowed port 443, SSL/TLS was not configured, and so nect time I would configure HTTPS and redirect HTTP traffic to HTTPS to provide secure access to the website
     -SSL/TLS provide secure and safe connection as HTTPS uses TLS/SSL to encrypt data exchanged between the user's browser and the web server/
     - I should restrict outbound traffic to only the required destinations for wordpress and it's dependencies, to ensure we follow the principle of least privilege
     - Port 443 should closed until TLS/SSL is configured and HTTPS ia enabled

## Variables 

  **Input Variables**
   - I created input variables in variables.tf for the AMI ID and instance type, rather than hardcoding their values within the resource block
   - I used the string data type because both values are represented as text
   - I used a default argument. This will be a fallback defualt option the variable will use when referenced if no alternative value is supplied
   - I then referrenced these variables in the the resource block using *var.ami_id* for the ami type and *var.instance_type* for the instance type

  **Output Variables**
   - I then used output variables in a seperate file
   - The output variables are used to display information we want when we run terraform apply
   - I used output varibles to display the *instance_ip* and the *instance_id*. These values will be retrieved from the instance by terraform once it has been created.
   - Why display the IP? Displaying the public IP address allows me to access the deployed WordPress website directly, without having to retrieve the IP address manually from the AWS console


## User_data.sh 

   - I wrote the user_data in the main.tf file, inside the EC2 resource block before moving it to a seperate .sh file for better readability and maintainability..
   - In the user data, I installed all the dependencies wordpress required to work effectively
   - These dependencies included;
        - Apache2
        - Mysql-server
        - php
        - php-mysql
        - libapache2-mod-php
   - I also updated the package list and configured it to run apache2 and mysql
   - I used MySQL as the database, created a database user with a password and granted the user privileges to access the WordPress database
   - I then used chmod to set the appropriate read, write and execute permissions on the wordpress files and directories
   - I then used the wget command to download wordpress as a compressed archive
   - I then used tar to extract the files from the compressed archive
   - I then renamed wp-config-sample.php to wp-config.php.
   - wp-config.php contains information such as the database name, username and password. It has placeholders which we will replace
   - These 3 values were not hardcoded as I used input variables in variables.tf which I passed in the script using templatefile()
   - I used sed -i to replace the placeholders within wp-config.php with the database name, username and password
   - This allows WordPress to connect to the MySQL database automatically
     User_data variables;
        - ${database_name}
        - ${username_database}
        - ${user_password}
   - They were in curly braces with a dollar sign as the varibales were used within a string and thus this is known as string interpolation

## Passing user_data with templatefile()
   - I needed to reference the external user_data.sh file within my EC2 resource block
   - As the script contains Terraform template placeholders, I used templatefile() rather than file()
   - I used path.module to locate the script within the WordPress module
   - The templatefile() function reads the script and replaces the placeholders with the supplied input variable values
   - The completed script is then passed to the EC2 instance through the user_data argument
   - Cloud-init executes the script on first boot, automatically installing and configuring WordPress without manual intervention

## Handling Sensitive Data
   - I did not want my database password or any other sensitive data to be pushed to GitHub.
   - To prevent this, I supplied the password value in terraform.tfvars and added this file to .gitignore.
   - I also used sensitive = true in the variable declaration to hide the password from Terraform's normal terminal output.
   - However, this does not encrypt the password, and sensitive values can still be stored in the Terraform state file.
   - Therefore, I also excluded Terraform state files from GitHub using .gitignore

## Modules
I placed my files into individual modules for better organisation and management. These modules also allow us to reuse our terraform code. 
   - I created a child module within my root project directory.
   - I created separate files within the child module and moved the relevant code into each file.
   - I moved my EC2 and security group resource blocks into the child module's main.tf file.
   - I also created separate files for the input variables, outputs and user data script.
   - 
## Callng and connecting our modules
   - In the root module's main.tf, I replaced the resource blocks with a module block.
   - Within the module block, I used the source argument to reference the directory containing my WordPress child module.
   - Terraform automatically reads all .tf files within the same module. However, child modules must be explicitly called using a module block.
   - Within the module block, I passed input variable values from the root module to the child module, as child modules cannot directly access variables declared in the root module.
   - I exposed the EC2 instance ID and public IP through the child module's outputs and referenced them in the root module's outputs.tf file.
   - This allows me to manage the configuration from the root module while keeping the infrastructure code reusable within the child module.


























