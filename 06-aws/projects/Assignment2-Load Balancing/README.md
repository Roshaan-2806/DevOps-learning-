# Application Load Balancing on AWS

## Deploying two EC2 Instances behind an Application Load Balancer

I will deploy 2 EC2 instances behind an ALB, with the ALB acting as a proxy, handling incoming traffic and directing it to one of the instances, whilst performing regular health checks on them.

## Launching the EC2 Instances

What is Amazon EC2?

Amazon Elastic Compute Cloud (EC2) is an AWS service that provides virtual servers, known as instances, in the cloud. These instances can be used to run applications, host websites and process requests without needing physical servers. For this assignment, I launched two EC2 instances running Nginx web servers, each displaying a different message for testing.

   - I navigated to EC2 instances on AWS
   - *Name Tag* - I named my first Instance
   - *Amazon Machine Image (AMI)* - I selected *Amazon Linux* to use
   - *Instance Type* - I used *t2.micro*
   - *Key Pair* - I used my key pair I already made
     **Edit Network Setting**
   - *Select VPC* - I selected the one I used from Assignment 1
   - *Subnet* - I selected a public subnet as I will create the two Instances in different subnets whilst being in the same VPC
   - *Auto-Assign Public IP* - I kept it as enable. This was because I wanted AWS to assign an IP from their pool
   - *Security Group* - I created a new security group and gave it inbound rules *HTTP access on port 80* and set the source type to *anywhere* so anyone can access it
     **User data**
     **What is User Data?**
     User Data is a script that can be provided when launching an EC2 instance to automatically run commands during its initial startup. It can be used to install software, configure services and set up applications without having to do everything manually.
     
   - I created User data for this EC2 Instance so the webpage launches as I launch the instance, allowing me to test that the 2 Instances are working
   - I first ran an update command to get the latest updates and packages
   - I then installed the Nginx web server
   - To follow the installation, I included the start and enable commands to run Nginx
   - *Echo* - I used an echo to configure the message I want displayed when the webpage is visited. I included a number to differentiate it from the other Instance so we can see the ALB working effectively.
   - *Launch Instance* - I then created the EC2 Instance
**Second EC2 Instance**
   - I then repeated the process for my 2nd Instance however, I wanted it in a different availability zone
   - I created a new subnet in a new AZ
   - I then selected the new subnet for my Instance to be created in
   - I then changed the echo return of the Instance to separate it from the first one
   - I then launched it
<img width="1591" height="791" alt="image" src="https://github.com/user-attachments/assets/17c87b3e-0d0c-4ef1-9ca0-58eb2e1fd117" />


## Target Group 

A Target Group is a collection of resources, such as EC2 instances, that receive traffic forwarded by the load balancer. My target group contains both EC2 instances.

   - I navigated to target groups and created a new target group
   - *Target Type* - I chose *Instances* as I am using EC2 Instances
   - *Target Group Name* - To reference and name my target group

   - I set the Protocol to http and the port to 80 because my EC2 instances are running Nginx web servers that listen for HTTP requests
   - *IPv4 Address Type* - I'm using IPv4
<img width="1470" height="887" alt="Screenshot 2026-11-20 200803" src="https://github.com/user-attachments/assets/698c1b68-82ac-4594-bbbc-5958351f1079" />

   - *VPC* - I created it within the VPC I am using
   - *Protocol Version* - I selected HTTP1, which is the HTTP version used to communicate with my EC2 web servers
   - *Health Check Protocol - I used HTTP, so the target group can check whether each EC2 web server is responding
   - *Health Check Path* - I set it to root /  to check the homepage of each instance. A successful response, indicates the web server is healthy.
<img width="1497" height="612" alt="Screenshot 2026-11-22 154242" src="https://github.com/user-attachments/assets/65405371-0ca7-4e93-81ed-58af0015c0bc" />

   - I then select next
   - I then registered my two EC2 Instances by selecting, with the target group 
   - I then saved and created my target group
<img width="1365" height="765" alt="Screenshot 2026-11-20 201359" src="https://github.com/user-attachments/assets/eb1075ef-6ef3-419b-ace4-d23eb571405d" />


**What are health checks?**

Health Checks are used by the load balancer to determine whether an EC2 instance is responding correctly. The ALB regularly sends requests to the configured health check path (/ in my assignment). If an instance becomes unhealthy, the ALB stops forwarding normal traffic to it while healthy targets are available.


## Creating the Application Load Balancer

Elastic Load Balancing (ELB) is an AWS service that automatically distributes incoming traffic across multiple targets, such as EC2 instances. Instead of users connecting directly to individual EC2 instances, they connect to the load balancer, which forwards their requests to healthy instances.

   - Navigate to *Load Balancing* on AWS and create a new load balancer
   - First you select your load balancer. I chose application load balancer as it operates at layer 7 of the OSI model and helps route HTTP and HTTPS traffic, thus it fits my needs
   - *Networking Load Balancer (NLB) is the closely followed alternative, focusing on handling TCP/UDP traffic, operating at layer 4 of the OSI model.
<img width="1067" height="743" alt="Screenshot 2026-11-22 153949" src="https://github.com/user-attachments/assets/9a466bff-5dce-424b-866c-8f0470d0a945" />


   - Once ALB was selected, I gave the load balancer a name
   - *Scheme* - I set it to internet facing, accepting request from users on internet
   - *Load Balancer IP Address Type* - I used IPv4 as I wasn't working with IPv6 for this task

<img width="1732" height="623" alt="Screenshot 2026-11-22 152856" src="https://github.com/user-attachments/assets/e17c083c-08ce-4307-9dac-1a77d2af4e46" />

**Network mapping section*
   - *VPC* - I selected the VPC I was working in, and also where my subnets are located in
   - *Availability Zone* - I selected two different Availability Zones and a public subnet in each. This allows AWS to place an ALB node in each AZ, improving availability if one zone experiences issues.
<img width="1812" height="747" alt="Screenshot 2026-11-22 152950" src="https://github.com/user-attachments/assets/8eeed673-1059-43d9-b641-37700d7e0704" />

  
   - I then created a security group on a seperate page.
   - The security group was configured to allow http traffic and was my ALB's security group.
   - I then returned to the ALB page and selected this security group

<img width="1797" height="215" alt="image" src="https://github.com/user-attachments/assets/effd58ed-f2d9-43d8-a3de-1fbd2998208f" />

   - I set the default action to *forward to target group*. This tells the ALB to forward incoming HTTP requests to the healthy EC2 instances registered in my target group.
   - I then selected the target group I had created
   - 
<img width="1495" height="780" alt="Screenshot 2026-11-20 201612" src="https://github.com/user-attachments/assets/e00acd8a-e1dd-44b5-8c78-86c650475dee" />

   - Finally, I created the load balancer

## Configuring Security Groups 
   - I went to my security group
   - I selected the one I used for the EC2 Instances
   - I edited the inbound rules, keeping HTTP on port 80
   - I changed the source from *Anywhere (0.0.0.0/0)* to my ALB's security group.
   - This ensures that only the ALB can send HTTP traffic to my EC2 instances, preventing users from accessing the web servers directly.
<img width="1555" height="437" alt="Screenshot 2026-11-22 153829" src="https://github.com/user-attachments/assets/e28ac4d0-dfa5-45b5-ae9b-f434be6f5611" />


## Testing the Application Load Balancer
   - I first checked the health check to ensure the 2 instances were running and responding correctly and the status returned *Healthy*, confirming they were

     <img width="1537" height="326" alt="Screenshot 2026-11-21 141239" src="https://github.com/user-attachments/assets/3d465d0e-d161-4ac3-890b-aff42a38c9bc" />

   - I then opened the ALB's DNS name in my web browser and it directed me to my EC2 Instance, returning the echo message
  <img width="1917" height="907" alt="Screenshot 2026-11-21 141357" src="https://github.com/user-attachments/assets/036cd206-c079-4f0c-bff0-71cdf2e9a851" />

   - I then refreshed the page and the echo message from my second EC2 instance was displayed
  <img width="1917" height="907" alt="Screenshot 2026-11-21 141345" src="https://github.com/user-attachments/assets/fdd8d740-b367-4b17-a0f2-9d24ce649279" />

   - This proved my ALB was routing traffic between the two healthy EC2 Instances.
<img width="1587" height="787" alt="image" src="https://github.com/user-attachments/assets/273dbcd5-c763-4e1e-bdb3-e05415b73b6a" />



