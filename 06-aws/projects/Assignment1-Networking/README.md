# VPC Networking & Infrastructure on AWS

## Creating and deploying a full custom network from scratch on AWS

I created a custom VPC with one Public and one Private Subnet, and set up the correct routing for internet access, then deployed two EC2 instances accross them 

## Creating the Virtual Private Cloud (VPC)

What is a VPC?

  - A vpc is a isolated network within aws that I configure and control. It allows me to deploy my cloud resources such as EC2 instances, Lambda functions and many more. It allows me to control the networks IP address ranges, routing, subnets and security. They also allow me to control how my resources communicate with each other over and the internet.
  - 
  How did I create one:
  - I created a custom VPC in the AWS Console by searching VPC in the search bar
  - I configured the settings for my VPC inlcuding:
     - *VPC only* - This allows us to manually create our Subnets, Routing Tables, Internet Gateway, NAT Gateway
     - *Name Tag* - I then gave my custom VPC a name
     - *IPv4 Manual CIDR Input* - This selection allows us to manually set our CIDR range for the VPC
     - *IPv4 CIDR Range* - I selected a CIDR range (10.0.0.0/16) for my VPC to use
     - *No IPv6 CIDR Block* - This means my VPC uses only IPv4 addresses
     - <img width="1777" height="707" alt="Screenshot 2026-11-21 185706" src="https://github.com/user-attachments/assets/7bc47679-646d-4557-9f14-8cf281b669d1" />

   

     - *Tenancy Default* - I left the tenancy as default meaning other AWS users can share the same physical hardware whilst the instances remain isolated (Cost efficient)
    
       <img width="1322" height="281" alt="Screenshot 2026-11-19 153403" src="https://github.com/user-attachments/assets/71cceea9-6a8f-4287-b6da-e886d7cf478d" />

     - *Create VPC* - I then officially created the VPC
  
  What does the CIDR range do?

  - It sets the range of IP addresses I can use within the VPC for my resources
  - For my case, 10.0.0.0/16, the /16 represents over 65,000 possible IPv4 addresses I can use within my VPC
  - The /16 means the first 16 bits represent the network whilst the remaining 16 bits are available for addresses within the network
  - By default, AWS reserves 5 IP adresses per subnet
  - It ranges from 10.0.0.0 to 10.0.255.255
  - The subnets CIDR blocks must fall within the VPC CIDR range
  - The subnets CIDR blocks must also not overlap 

## Creating Subnets

A subnet is a smaller network within a VPC that uses a portion of the VPC's CIDR range. Subnets allow us to organise our resources across different Availability Zones and control their network connectivity through route tables, establishing public and private environments.

  - Navigate to subnets in the console and select *Create Subnet*
  - *VPC* - Select the custom VPC we had just built. This will create our subnet within this VPC.
  - *Name Tag* - Give your Subent a name to refer to it
  - *Availability Zone* - Select an availability zone for whichever regiion your based in. I used eu-west-2a and eu-west-2b (Use different AZ's where possible)
  - *IPv4 VPC CIDR Block* - Select the VPC's CIDR block, which sets the range the subnet can work within.
  - *IPv4 Subnet CIDR Block* - Set a range for your CIDR block in this subnet. In our case I used 10.0.0.0/24, which gives us 256 available IPv4 addresses, with 251 available to use as AWS reserves 5.
<img width="1862" height="747" alt="Screenshot 2026-11-21 190158" src="https://github.com/user-attachments/assets/6baf7ac5-906e-41b9-b6a9-0abefc908f0a" />


    
  - *Add New Subnet* - Repeat the process to create 2 subnets at the same time, changing the inputs for the respective subnets, such as different availability zones
  - *Create Subnet* - Officially creates the subnets for you
  <img width="1733" height="707" alt="Screenshot 2026-11-21 190339" src="https://github.com/user-attachments/assets/2bb6e168-9ec4-41c1-a6bd-ba848db3d5a1" />

  - Note: The subnets have now been created, however we havent configured them to be public or private at this point. 

## Internet Gateway

An Internet Gateway allows communication between resources within a VPC that have public IP addresses and the internet, provided the correct routing and security rules are configured.

  - Navigate to the internet gateway on the console and select *Create internet gateway*
  - *Name Tage* - Give your internet gateway a name
Once youve created your internet gateway, it will be in *detached* state and so you need to attach it to your custom VPC. 
<img width="1822" height="557" alt="Screenshot 2026-11-21 190518" src="https://github.com/user-attachments/assets/5a3ee492-63ec-4bd5-8ae6-1719cf283365" />


## Elastic IP

An Elastic IP is a static public IPv4 address allocated to our AWS account. In this assignment, we use it to provide our NAT Gateway with a fixed public IP address.

  - We need to create an elastic IP. This will be used for our NAT gateway
  - Navigate to the *Elastic IP* and select *Allocate Elastic IP*
  - *Amazon Pool of IPv4 Adresses* - Amazon will select and assign an elastic IP from its available IP adresses.
  - *Network Border Group* - I selected eu-west-2 (London) as this is where my NAT gateway will be deployed
  - *Allocate* - To create your elastic IP

    <img width="1912" height="910" alt="Screenshot 2026-11-19 175501" src="https://github.com/user-attachments/assets/021639c5-20ea-4bb4-99a8-f65a1ebbe311" />


## NAT Gateway 

A public NAT Gateway allows resources within private subnets to access the internet without requiring their own public IP addresses, whilst preventing unsolicited inbound connections from the internet.

  - Navigate to NAT gateways and select *Create NAT Gateway*
  - *Name Tag* - Give your NAT gateway a name
  - *Availability Mode* - I used Zonal to manually determine the specific AZ and subnet the NAT gateway should be in
  - *Select VPC* - Select the VPC you are using
  - *Select Subnet* - Select the public subnet you want the NAT gateway to be in
  - *Connectivity Type* - I selected Public as it enables resources in my private subnet to access the internet through the NAT Gateway..
  - *Elastic IP allocation ID* - Allows me to associate the elastic IP i created with this NAT gateway
  - *Create NAT gateway* - Create the NAT gateway
<img width="1917" height="670" alt="image" src="https://github.com/user-attachments/assets/60380e98-9c3a-402c-a4a3-0e0f3c6fd5af" />



## Route Table

Route tables determine where network traffic is directed based on its destination IP address. They allow us to control how resources within our subnets communicate with each other, the internet and other networks.

  - Navigate to Route Tables and create a new one
  - *Name Tag* - Tag it a name
  - *Select VPC* - Select the VPC we are using
  - *Create Route Table*
  - Repeate the process and create a seperate route table for the private subnet

<img width="1906" height="692" alt="Screenshot 2026-11-21 191729" src="https://github.com/user-attachments/assets/b44216b5-05b8-4688-9c3a-24fc2533def0" />


## Setting the Public Routes

This gives our public subnet access the internet through the internet gateway - Establishing our public subnet

  - Select the public route table we created
  - *Edit Routes* - Select 0.0.0.0/0 which represents all IPv4 destinations
  - *Target* - Select the internet gatewya as the tagret
  - Under the internet gateway, select the custom one we made
  - Then *save* the changes
<img width="1912" height="495" alt="Screenshot 2026-11-21 192257" src="https://github.com/user-attachments/assets/b2c36952-4a92-4dd1-a7a6-9d52c0fb5662" />

  - Navigate to subnet associations and select *Edit Subnet Associations*
  - Select our named *Public Subnet* and save the association
   <img width="1915" height="518" alt="Screenshot 2026-11-21 192358" src="https://github.com/user-attachments/assets/534100eb-f656-4bc4-bfcb-972c7a701e8b" />

This gives our public subnet access the internet through the internet gateway - Establishing our public subnet

## Setting the Private Routes
This helps us decide and create our private subnets by deciding the route it takes to access information from the public internet

   - Edit the route for the private route table we made
   - Select 0.0.0.0/0
   - *Target* - Select NAT gateway and under it select the one we created
   - Then *Save*
<img width="1917" height="402" alt="Screenshot 2026-11-21 192457" src="https://github.com/user-attachments/assets/16b6fe36-7871-4f10-8199-fa1ff92e7e07" />

  
   - Now *Edit Subnet Associations* - Select our named "Private Subnet"
   - *Save* the association
<img width="1893" height="521" alt="Screenshot 2026-11-21 192519" src="https://github.com/user-attachments/assets/b36e14fc-4d29-4334-80bd-9506e49e8aee" />


This allows resources within the private subnet to connect to the internet through the NAT gateway, whilst restricting inbound access - Establishing our private subnet

Note: Both route tables contain a local route by default, which allows traffic to be routed between subnets within the VPC, subject to security rules.

## Creating Security Groups

Security groups act as virtual firewalls that allow me to control the inbound and outbound traffic of my EC2 instances.

**Public EC2 Security Group**

- Navigate to Security Groups in the AWS Console and select *Create Security Group*.
- *Security Group Name* - I named mine SSH+HTTP-SG.
- *Description* - Allow HTTP and SSH access from my IP address.
- *VPC* - Select the custom VPC we created.
- *Inbound Rules* - I added two rules:
    - SSH (Port 22) - Source: My IP.
    - HTTP (Port 80) - Source: My IP.
- *Outbound Rules* - I allowed all outbound traffic (0.0.0.0/0).
- *Create Security Group* - Create the security group.
<img width="1891" height="617" alt="Screenshot 2026-11-21 193016" src="https://github.com/user-attachments/assets/ad4e904e-b8c4-405f-8bc7-b2656687ab22" />


This ensures that only my public IP address can initiate SSH and HTTP connections to my public EC2 instance.

**Private EC2 Security Group**

- I repeated the process to create a separate security group for my private EC2 instance.
- *Security Group Name* - I named mine SSH INTERNAL ONLY.
- *Description* - Allow only internal SSH access.
- *VPC* - Select the same custom VPC.
- *Inbound Rules* - I selected SSH (Port 22) and set the source to Custom, selecting the security group ID of my public EC2 security group (SSH+HTTP-SG).
- *Outbound Rules* - I allowed all outbound traffic (0.0.0.0/0).
- *Create Security Group* - Create the security group.
<img width="1862" height="567" alt="Screenshot 2026-11-21 192910" src="https://github.com/user-attachments/assets/17e97f63-2a9f-4353-8a34-6d79ab223559" />

This allows my public EC2 instance to establish an SSH connection to my private EC2 instance without exposing the private instance directly to the internet.

## EC2 Instances

*Now we will deploy two EC2 Instances accross the two subnets*

**Public EC2** 

The public EC2 can communicate directly with the internet through the Internet Gateway using its public IP address, with inbound and outbound traffic controlled by its security group.
   - Navigate to Instances Select *Launch Instances*
   - *Name Tag* your Instance
   - Select your *AMI* - I used Amazon Linux
    
   - *Instance Type* I used a t2.micro as it was sufficient enough for this task
   - *Key Pair* - I created a key pair which I will use for the next Instance as well
    <img width="1202" height="520" alt="Screenshot 2026-11-19 203231" src="https://github.com/user-attachments/assets/46a21c95-3e75-46e3-8056-ba60dda27f9c" />

   - Under *Network settings* I selected the VPC I am using
   - **I chose the subnet I am want this EC2 to be in - in my case this was a public EC2 so it was going in the public subnet**
   - I left *Auto-Assign Public IP* Enabled - This means aws will give us a IP to use
   - *Security Group* - I created a security group seprately and then selected that custom SG I made
   - Under EBS volumes - I left delete on terminations enabled as I didnt want to keep the data once I delete the Instance
   - *Launch Instance* - I then Laucnhed teh EC2 instance in the Public Subnet
<img width="1187" height="692" alt="Screenshot 2026-11-21 193431" src="https://github.com/user-attachments/assets/77d69428-d7a2-4875-b487-cbf6ea2ffa9a" />


**Private EC2**

The private EC2 can access the internet through the NAT Gateway without allowing unsolicited inbound connections from the internet.
   - I repeated the same process to create my second EC2 instance.
   - Key Pair – I used the same key pair as my public EC2 instance.
   - Subnet – I selected the private subnet within my custom VPC.
   - Auto-Assign Public IP – I disabled this as my private EC2 instance does not require a public IP address.
   - Security Group – The private instance should have a separate security group that allows SSH access from the public EC2's security group.
   - Launch Instance – I then launched the EC2 instance within the private subnet.

<img width="1165" height="643" alt="Screenshot 2026-11-21 193557" src="https://github.com/user-attachments/assets/4f849b20-5bcd-4592-b3f4-7f4f9e851ab8" />






