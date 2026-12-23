## Creating a EC2 instance and automating a deployment of nginx using cloud-init 


## Configuring the provider 

Before creating any aws resources, I needed to configure the aws provider. This allows Terraform to communicate with aws through its APIs and manage the infrastructure defined in my configuration

   - I configured the provider to be aws so terraform can communicate with aws resources
   - I set the region to London - eu-west-2
   - This was created in main.tf - the root module.
   - I will create all the resources in this file before modularising it later into child modules
<img width="450" height="373" alt="Screenshot 2026-12-23 164312" src="https://github.com/user-attachments/assets/2045420c-4caa-42c4-b454-b6646b319c66" />

## Creating the EC2 instance

An EC2 instance is a virtual server hosted in aws. For this project, I used an EC2 instance to host my nginx web server, which would be automatically installed and configured using cloud-init on its first boot.

   - In the main.tf file in the root
   - I created a EC2 resource block
   - I created input variables and used them for the;
      - AMI
      - Instance type
      - Subnet id
      - Security group ID
   - I enabled `associate_public_ip_address` to assign a public IP address to the instance.
   - I then gave a name tag for our EC2 to be identified through the aws console
<img width="797" height="452" alt="Screenshot 2026-12-23 164645" src="https://github.com/user-attachments/assets/917d9495-05a7-437c-a269-4958f2e41b93" />

## Creating a vpc

A VPC (Virtual Private Cloud) is an isolated virtual network within aws where we can deploy our resources. For this project, I created my own vpc using terraform instead of using the default vpc, giving me greater control over the network configuration, IP address ranges and routing.

   - I created a vpc resource block
   - I gave it a name for terraform to identiy it internally - *Assignment2-VPC*
   - I then selected a CIDR block for the VPC - 10.0.0.0/16
   - This gives us a large amount of Ip addresses we can use - Over 65k
   - I then set the *Instance_tenancy* to *Defualt*
   - This block creates a custom VPC for us in AWS
<img width="717" height="121" alt="Screenshot 2026-12-23 164904" src="https://github.com/user-attachments/assets/99e848bc-1d65-48c5-b395-6a44265c37cb" />

## Creating a custom Subnet 

A subnet is a smaller network within our vpc. For this project, I created a custom subnet within the vpc to provide a network for my EC2 instance. I later configured the routing to make this a public subnet, allowing my web server to be accessed over the internet

   - This creates a custom subnet for us
   - We place the subnet inside our vpc - we referrencing it with the vpc_id line
   - We then set a *CIDR_block* for our subnet - 10.0.0.0/24
   - This cidr range gives us 256 ip addresses we can use
   - We also set the availability zone we want the subnet to be created in - eu-west-2a
<img width="752" height="277" alt="Screenshot 2026-12-23 165203" src="https://github.com/user-attachments/assets/c1fb8a75-da95-4694-8dac-29fdf9a6e59e" />

## Creating a custom Internet Gateway (IGW)

An internet gateway allows communication between resources within our vpc and the internet. For this project, I attached an internet gateway to my custom vpc so my EC2 instance could download the required packages and allow users to access the web server. 

   - We create the resource block and assign it a name for terraform to recognise it
   - We then attach it to our custom vpc using `vpc_id = aws_vpc.Assignment2-VPC.id`
   - We then tag it with a name and this block creates and attaches our igw to our custom vpc
<img width="730" height="222" alt="Screenshot 2026-12-23 165625" src="https://github.com/user-attachments/assets/5262b969-88f2-4be1-b314-a7b78b96e4e2" />


## Creating a custom Route Table 

A route table contains a set of rules that determine where network traffic is directed. I created a custom route table to direct internet-bound traffic through the internet gateway and associated it with my subnet, making it a public subnet.

   - We first made the route table block in which we specified which vpc it should be created in and attached to - `vpc_id = aws_vpc.Assignment2-VPC.id`
   - Within this block, I opened another block `route` to configure the correct routing
   - I set the destination CIDR block to 0.0.0.0/0, representing all IPv4 destinations.
   - I used `gateway_id` to direct traffic matching this route through the internet gateway.
   - I created a *route table association* to link my custom route table to the subnet.
   - This allows traffic from the subnet to be routed through the internet gateway, making it a public subnet
<img width="1036" height="395" alt="Screenshot 2026-12-23 165921" src="https://github.com/user-attachments/assets/ed945dfe-e31e-4970-8ae3-0b7bdc12419f" />

## Creating a custom Security Group 

A security group acts as a virtual firewall, controlling the inbound and outbound traffic of our EC2 instance. For this project, I created a custom security group to allow users to access my nginx web server through http, while allowing outbound traffic so the instance could download and install the required packages.

   - I creating a resource block for the security group and connected it to the VPC
   - I then created a Egress and Ingress rules
   - The egress rules were set at `"-1"` to allow all outbound traffic. This is beneficial for our user_data script, as our isntance will need to access the web to install dependencies for nginx
   - I then created ingress rules for HTTP traffic on port 80
   - Both the ingress and egress resource blocks were referrenced to the security group resource block using `security_group_id = aws_security_group.A2-SG.id` and this security group was then connected to the custom vpc through ` vpc_id      = aws_vpc.Assignment2-VPC.id`
<img width="1012" height="642" alt="Screenshot 2026-12-23 170027" src="https://github.com/user-attachments/assets/c2b1d665-66ca-4ac4-97cd-ee9794cec105" />


## Creating variables 
 **Input Variables
I created a separate variables.tf file to define my input variables. This makes the configuration more flexible, maintainable and reusable while following the DRY principle (Don't Repeat Yourself).

   - I created input variables block for the following variables:
        - *instance type* - t2.micro
        - *instance ami* - ami-00283b13c0c9ad59e
        - *availability zone* - eu-west-2a
        - *vpc cidr* - 10.0.0.0/16
<img width="960" height="712" alt="Screenshot 2026-12-23 170323" src="https://github.com/user-attachments/assets/de510536-312a-4939-8019-6175b40ef04f" />

        - *subnet cidr* - 10.0.0.0/24
        - *aws region* - eu-west-2
        - *allowed port* - 80
        - *allowed cidr* - 0.0.0.0/0
<img width="845" height="632" alt="Screenshot 2026-12-23 170606" src="https://github.com/user-attachments/assets/025c02ef-f9a6-41ff-a9d0-b54381c3cef7" />

   - I defined default values within each input variable block. Terraform uses these values when no alternative values are supplied. For this project, the default values were sufficient
   - I then referenced these variables within my terraform configuration instead of hardcoding values, allowing me to change the configuration without modifying the resource blocks themselves.


 **Output Variables**

Outputs allow us to retrieve and display useful information about our infrastructure after running `terraform apply`. The instance ID and public IP address are retrieved once the EC2 instance has been created 

   - I created a separate outputs.tf file.
   - I defined output blocks for the instance ID and public IP address.
   - I used the description argument to explain each output and the value argument to specify the information being retrieved
<img width="902" height="452" alt="Screenshot 2026-12-23 170703" src="https://github.com/user-attachments/assets/95fb4dfe-71ef-4512-9e87-5edfd8bbb356" />


## Modularising my terraform configuration 

Modules are useful to allow us to separate our terraform configuration into smaller, reusable components. The root module acts as the main entry point for the project, where I configured the aws provider, defined input variables and called the child modules.

**What are child modules?**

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
   
   <img width="407" height="622" alt="Screenshot 2026-12-23 170846" src="https://github.com/user-attachments/assets/6440194d-214a-4519-bd3b-9c62789a2a2f" />

   - **Main.tf**
        - Within the root modules main.tf file, I created two module blocks to call the networking and compute modules
        - I used the source argument within each module block to specify the directory containing the respective child module
        - I passed the relevant input variable values from the root module into each child module through its module block.
    <img width="643" height="543" alt="Screenshot 2026-12-23 171006" src="https://github.com/user-attachments/assets/4a926bfe-3f75-4767-ae27-384c8d4dc410" />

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
   <img width="1167" height="237" alt="Screenshot 2026-12-23 172634" src="https://github.com/user-attachments/assets/45e7c226-63d0-44ca-b1fd-df362cdaca5f" />

   - In the compute modules variables.tf file, I created two input variables for the subnet ID and security group ID. I did not set any default values as these values would come from the networking module
   - In the root modules main.tf file, I passed the outputs from the networking module into the compute module using module.networking.subnet_id and module.networking.vpc_sg_id
<img width="696" height="275" alt="image" src="https://github.com/user-attachments/assets/c3b722da-be17-4afd-8758-542260fa14c5" />


   - I then referenced the two input variables within the EC2 resource block using var.subnet_id and var.vpc_sg_id.

<img width="707" height="226" alt="image" src="https://github.com/user-attachments/assets/68cf1ee2-5b65-467f-8cf2-690bc5e731c8" />

   - This allows my EC2 instance to use the subnet and security group created in the networking module without having to define these resources again in the compute module

   ## Depends_on 

   - I used `depends_on = [module.networking]` within the compute module block in the root main.tf file.
   - Terraform already recognises dependencies through resource references but I wanted to ensure that all networking resources were created before launching the EC2 instance
   - This is key because cloud-init requires internet access during the instances first boot to download and install Nginx
   - Thus, without the correct routing and security rules in place, the installation could fail
<img width="721" height="282" alt="image" src="https://github.com/user-attachments/assets/736db883-917d-4563-af2c-678865c9aa9e" />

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
<img width="1092" height="525" alt="Screenshot 2026-12-23 175402" src="https://github.com/user-attachments/assets/6ca44fc4-a95a-485f-9438-037fe6362b42" />

## Passing cloud-init into the EC2 instance using `file()`

Terraform does not automatically read yaml files as part of its configuration, even if they are in the same directory. I kept my cloud-init configuration in a separate file for better organisation and maintainability. I used the file() function instead of templatefile() because my yaml file does not use any terraform variables

   - Within the EC2 resource block in my compute module, I included:
        - `user_data = file("${path.module}/cloud-init.yaml")`
   - `path.module` references the directory of my compute module, where the yaml file is located.
   - The file() function reads the contents of the yaml file.
   - The user_data argument passes these contents to the EC2 instance.
   - Cloud-init then processes these instructions on the instance's first boot, automatically installing and configuring nginx without any manual intervention
<img width="793" height="438" alt="Screenshot 2026-12-23 175443" src="https://github.com/user-attachments/assets/fa3686da-5a3d-410e-af3a-45b79956ba2a" />

## Deployment 

We typically use 5 terraform commands during the proccess of deployment;

   - `terraform fmt -recursive`

        - terraform fmt automatically formats our Terraform code with the correct spacing where necessary.
        - -recursive is used to format the Terraform files within our subdirectories, including our child modules.
<img width="1028" height="45" alt="image" src="https://github.com/user-attachments/assets/1cafd311-4876-489e-98a3-9f72b74e8e27" />

   - `terraform init`

        - This initialises the backend and installs the required providers and modules.
<img width="1477" height="452" alt="Screenshot 2026-12-21 114523" src="https://github.com/user-attachments/assets/3aa18927-b0ff-4548-bcdc-04dbe0a84a62" />

   - `terraform validate`

        - Validates our code by checking its syntax and internal consistency.
        - It will point out any configuration errors and tell us where the issues are, what they are and which lines they are on. This is very useful for identifying issues before applying.
<img width="952" height="58" alt="image" src="https://github.com/user-attachments/assets/f7f87c3c-a458-4d28-85e9-811e4e6a9a2e" />

   - `terraform plan`

        - This is key before running apply, as it gives us a final preview of the changes we are about to apply.
        - It shows what is going to be created, what will be changed and what will be destroyed.
<img width="1522" height="651" alt="Screenshot 2026-12-23 161037" src="https://github.com/user-attachments/assets/3acd90e7-6641-4441-bbcb-f0fb119968b2" />

   - `terraform apply`

        - This is where we apply our changes and create, update or destroy resources according to the approved plan.
        - This is also where the outputs defined in our root module will be displayed once the deployment is complete.
<img width="1500" height="646" alt="Screenshot 2026-12-23 161105" src="https://github.com/user-attachments/assets/f2ddb6fe-abf3-4666-baf9-eb68c5bdc063" />


## Application now up and running 

<img width="1917" height="905" alt="Screenshot 2026-12-23 161220" src="https://github.com/user-attachments/assets/6cb2a8d7-d6e6-4857-8d0d-6106a440778c" />

<img width="1637" height="622" alt="image" src="https://github.com/user-attachments/assets/2cadbcc1-2499-4e1b-b8b2-4a7f413242ec" />


