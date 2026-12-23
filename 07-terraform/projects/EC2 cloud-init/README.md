## Creating a EC2 instance and automating a deployment of nginx using cloud-init 


## Configuring the provider 
   - I configured the provider to be AWS so terraform can communicate with AWS resources
   - I set the region to London - eu-west-2
   - This was created in main.tf - the root module.
   - I will create all the resources in this file before modularising it later into child modules

## Creating the EC2 instance
   - In the main.tf file in the root
   - I created a EC2 resource block
   - I created input variables and use them for the
      - AMI
      - Instance type
      - Subnet id
      - Security group ID
   - I enabled associate_public_ip_address to assign a public IP address to the instance.
   - I then gave a name tag for our EC2 to be identified through the AWS console

## Creating a vpc

In this project, I created a custom VPC this time using IaC. This custom VPC will be where my EC2 instance will be created inside. 

   - I created a vpc resource block
   - I gave it a name for terraform to identiy it internally - *A2-Subnet*
   - I then selected a CIDR block for the VPC - 10.0.0.0/16
   - This gives us a large amount of Ip addresses we can use - Over 65k
   - I then set the *Instance_tenancy* to *Defualt*
   - This block creates a custom VPC for us in AWS

## Creating a custom Subnet 

   - This creates a custom subnet for us
   - We place the subnet inside our vpc - we referrencing it with the vpc_id line
   - We then set a *CIDR_block* for our instance - 10.0.0.0/24
   - This cidr range gives us 255 ip addresses we can use
   - We also set the availability zone we want the subnet to be created in - eu-west-2a

## Creating a custom Internet Gateway (IGW)

Our custom vpc we created will require a internet gateway to control and enable access into and out of it. It acts as a door for the vpc. 

   - We create the resource block and assign it a name for terraform to recognise it
   - We then attach it to our custom vpc using `vpc_id = aws_vpc.Assignment2-VPC.id`
   - We then tag it with a name and this block creates and attaches our igw to our custom vpc

## Creating a custom Route Table 


   - We first made the route table block in which we specified which vpc it should be created in and attached to - `vpc_id = aws_vpc.Assignment2-VPC.id`
   - Within this block, I opened another block `route` to configure the correct routing
   - I set the destination CIDR block to 0.0.0.0/0, representing all IPv4 destinations.
   - I used `gateway_id` to direct traffic matching this route through the internet gateway.
   - I created a *route table association* to link my custom route table to the subnet.
   - This allows traffic from the subnet to be routed through the internet gateway, making it a public subnet

## Creating a custom Security Group 

   - I creating a resource block for the security group and connected it to the VPC
   - I then created a Egress and Ingress rules
   - The egress rules were set at `"-1"` to allow all outbound traffic. This is beneficial for our user_data script, as our isntance will need to access the web to install dependencies for Nginx
   - I then created ingress rules for HTTP traffic on port 80
   - Both the ingress and egress resource blocks were referrenced to the security group resource block using `security_group_id = aws_security_group.A2-SG.id` and this security group was then connected to the custom vpc through ` vpc_id      = aws_vpc.Assignment2-VPC.id`

## Creating variables 
 **Input Variables
I created a separate variables.tf file to define my input variables. This makes the configuration more flexible, maintainable and reusable while following the DRY principle (Don't Repeat Yourself).

   - I created input variables block for the following variables:
        - *instance type* - t2.micro
        - *instance ami* - ami-00283b13c0c9ad59e
        - *availability zone* - eu-west-2a
        - *vpc cidr* - 10.0.0.0/16
        - *subnet cidr* - 10.0.0.0/24
        - *aws region* - eu-west-2
        - *allowed port* - 80
        - *allowed cidr* - 0.0.0.0/0
   - I defined default values within each input variable block. Terraform uses these values when no alternative values are supplied. For this project, the default values were sufficient
   - I then referenced these variables within my terraform configuration instead of hardcoding values, allowing me to change the configuration without modifying the resource blocks themselves.

 **Output Variables**

Outputs allow us to retrieve and display useful information about our infrastructure after running terraform apply. The instance ID and public IP address are retrieved once the EC2 instance has been created 

   - I created a separate outputs.tf file.
   - I defined output blocks for the instance ID and public IP address.
   - I used the description argument to explain each output and the value argument to specify the information being retrieved


## Modularising my terraform configuration 

Modules are useful to allow us to separate our terraform configuration into smaller, reusable components. The root module acts as the main entry point for the project, where I configured the AWS provider, defined input variables and called the child modules.

**what are child modules?**

Child modules allow us to separate different parts of the infrastructure into their own directories, containing their relevant resources, input variables and outputs. This makes the configuration cleaner, easier to maintain and reusable across different projects.


   - For the project, I created two child modules - Networking and compute
   - Both child modules contain 3 files each;
        - main.tf
        - output.tf
        - variable.tf
   - For the compute module I included;
        - The EC2 resource block
        - The input variables required to configure the EC2 instance.
        - The outputs for the instance ID and public IP address.
        - The cloud-init YAML file.
          
   - For the networking module, I included:
        - VPC and subnet
        - Internet Gateway
        - Route table and route table association
        - Security group and its ingress and egress rules
        - The relevant input variables and outputs

   - In the root directory, I had;
        - main.tf
        - variable.tf
        - output.tf
    
   - **Main.tf**
        - Within the root modules main.tf file, I created two module blocks to call the networking and compute modules
        - I used the source argument within each module block to specify the directory containing the respective child module
        - I passed the relevant input variable values from the root module into each child module through its module block.
    
   - **Variable.tf**
        - I defined the default values in the root module's variables.tf file and removed them from the child modules.
        - This allows me to manage the configuration centrally from the root module while keeping the child modules reusable
     
   - **Output.tf**
        - I defined output blocks within the compute module to expose the EC2 instance ID and public IP address.
        - Within the root module's outputs.tf file, I referenced these outputs using `module.compute.instance_id` and  `module.compute.instance_ip` 
        - This allows Terraform to display these values in the terminal after running terraform apply

## Communication between Modules

After separating my infrastructure into two child modules, the compute module could no longer directly reference resources within the networking module. However, the EC2 instance still required the subnet ID and security group ID. To overcome this, I used outputs and input variables to pass information between the two child modules through the root module

   - I created two output blocks in the networking module to retrieve the subnet ID and security group ID
   - In the compute modules variables.tf file, I created two input variables for the subnet ID and security group ID. I did not set any default values as these values would come from the networking module
   - In the root modules main.tf file, I passed the outputs from the networking module into the compute module using module.networking.subnet_id and module.networking.vpc_sg_id
   - I then referenced the two input variables within the EC2 resource block using var.subnet_id and var.vpc_sg_id.
   - This allows my EC2 instance to use the subnet and security group created in the networking module without having to define these resources again in the compute module

   ## Depends_on 

   - I used `depends_on = [module.networking]` within the compute module block in the root main.tf file.
   - Terraform already recognises dependencies through resource references but I wanted to ensure that all networking resources were created before launching the EC2 instance
   - This is key because cloud-init requires internet access during the instances first boot to download and install Nginx
   - Thus, without the correct routing and security rules in place, the installation could fail

## Cloud-init yaml file 

This yaml file is the user data which runs on the first launch of the instance. We use this to configure instructions and the setup we want for our instance on its launch. I used yaml this time to write the script instead of bash as it provides a more structured way of configuring our EC2 instance. As we are isntalling packages, configuring files, yaml is easier to maintain as opposed to a long bash script. 

   - I created a cloud-config yaml file inside my compute child module
   - I then upgraded the system packages by setting `package_upgrade: true`
   - I used `packages` to specify nginx as the package to install.
   - `defer: true` delays writing the HTML file until after the package installation
   - I used `write_files` to create a file at `/var/www/html/index.html` and used content to define the HTML for my custom webpage
   - Following that I set a contents to create a nginx webpage
   - I displayed the contents of our webpage using a html 
   - I used `runcmd` to execute `systemctl start nginx` to start nginx and `systemctl enable nginx` to ensure it starts automatically on future boots

## Passing cloud-init into the EC2 instance using `file()`

Terraform does not automatically read yaml files as part of its configuration, even if they are in the same directory. I kept my cloud-init configuration in a separate file for better organisation and maintainability. I used the file() function instead of templatefile() because my yaml file does not use any terraform variables

   - Within the EC2 resource block in my compute module, I included:
        - `user_data = file("${path.module}/cloud-init.yaml")`
   - `path.module` references the directory of my compute module, where the yaml file is located.
   - The file() function reads the contents of the yaml file.
   - The user_data argument passes these contents to the EC2 instance.
   - Cloud-init then processes these instructions on the instance's first boot, automatically installing and configuring nginx without any manual intervention

## Deployment 

We typically use 5 terraform commands during the proccess of deployment;

   - `terraform fmt -recursive`

        - terraform fmt automatically formats our Terraform code with the correct spacing where necessary.
        - -recursive is used to format the Terraform files within our subdirectories, including our child modules.

   - `terraform init`

        - This initialises the backend and installs the required providers and modules.

   - `terraform validate`

        - Validates our code by checking its syntax and internal consistency.
        - It will point out any configuration errors and tell us where the issues are, what they are and which lines they are on. This is very useful for identifying issues before applying.

   - `terraform plan`

        - This is key before running apply, as it gives us a final preview of the changes we are about to apply.
        - It shows what is going to be created, what will be changed and what will be destroyed.

   - `terraform apply`

        - This is where we apply our changes and create, update or destroy resources according to the approved plan.
        - This is also where the outputs defined in our root module will be displayed once the deployment is complete.





