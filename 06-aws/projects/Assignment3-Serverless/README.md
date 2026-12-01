# Serverless API with Lambda, IAM, and API Gateway 

## *Building a REST API, using *API Gateway*, *Lambda*, and *DynamoDB*, which should accept a POST request, store the data and return a response.*

In this assignment, I created a DynamoDB table to store student registration data. I then created a Lambda function to process incoming requests and write the submitted data to DynamoDB. API Gateway acts as a bridge between the client and Lambda, receiving HTTP requests and forwarding them to the function. Once the data is successfully stored, Lambda returns a confirmation response to the client through API Gateway.

## Creating DynamoDB 

   - Navigate to DynamoDB on the AWS console
   - Create a table
     
     > *What is a DynamoDB table?*
     > 
     > A DynamoDB table is a NoSQL database structure used to store data as items and attributes. Each item is identified by a primary key, allowing DynamoDB to efficiently store and retrieve data.
        
   - Then create a partition key and give it a name - I used ID
     > *What is a partition key?*
     >
     > A partition key is an attribute that DynamoDB uses to determine where data is stored and how it can be retrieved. In this project, I named the partition key `id`, which holds a unique UUID for each student registration.
   - Select string next to it on the dropdown
   - Leave the table settings at default.
   - This sets the provisioning to On-Demand capacity mode.
     > Why On-Demand?
     >
     > On-Demnad scales the amount of capacity our DynamoDB requires based of how many requests it is receiving. It helps reduce costs as we are only paying for what we need and when we need it, as opposed to provisioned capacity which takes up costs even when there are minimal to no requests. 
   - Create the table 
<img width="1915" height="767" alt="Screenshot 2026-11-28 110953" src="https://github.com/user-attachments/assets/731cf6c4-1882-4431-90f9-788438a3c993" />


## Lambda 

   - Navigate to Lambda on the AWS console and create a lambda function
   - Select *Author from Scratch*
   - Give your even function a name
   - Use *AWS-Managed Runtimes* as the runtime source. This determines the environment where our code will run and be executed. AWS will do this for us
   - For the *Runtime*, I selected *Python3.15* which means Lambda will use this version of python to execute the Lambda code 
   - By default, Lambda will create an execution role with the basic CloudWatch logging permissions. This is an IAM role AWS creates to give our Lambda permissions to store and write our logs in CloudWatch.
   <img width="1907" height="855" alt="Screenshot 2026-11-28 111645" src="https://github.com/user-attachments/assets/e949e6d7-fe82-4e3e-80dc-cbd2355ea9ad" />

   - We will configure this role later to add additional permissions that enable our Lambda to write and store information inside our DynamoDB 
   - I left durable execution and EC2 capacity provider disabled
<img width="1545" height="237" alt="image" src="https://github.com/user-attachments/assets/5ef8a72c-83c6-4e1c-af2c-fe37715ac4f0" />

   - I then created the Lambda function
           **Writing the python code**
        - Now on Lambda, Navigate to *code*
        - Then input your python code 
        
            >    **Python Code**
            >
            >    - It is responsible for receiving the data submitted through the API
            >      
            >    - It generated a UUID for each registration
            >      
            >    - It generated a timestamp
            >
            >    - Stores the ID, timestamp and payload in DynamoDB
            >      
            >    - Returning a JSON response confirming successful registration
     
        -  Once the Python code is written, select *Deploy* to apply the changes.
<img width="1595" height="757" alt="image" src="https://github.com/user-attachments/assets/4f09ff95-2fa0-4c63-87bc-5f3e15685b93" />

## Configuring IAM permissions

   - We open our Lambda function we created
   - Navigate to the configuration section
   - Select permissions
   - Select your role name and it will direct you to the roles tab where you can configure your permissions
     <img width="1582" height="455" alt="image" src="https://github.com/user-attachments/assets/fa6ecefc-cd3d-4835-bb41-25a92a5ecc17" />

        - Now at the roles tab you select Add Permissions then Create In line Policy
        - Select DynamoDB as the service
        - Set the actions to allow which means the following actions we select will allow us to access them and not deny us permission
        - From the actions, select *putitem*. This will be under the write section
        - Then under *Resources*, select *Specific*
     <img width="1610" height="773" alt="Screenshot 2026-11-28 113655" src="https://github.com/user-attachments/assets/18f75d0b-7107-4e60-a807-e4dc571a88f0" />

        - Click *Add ARN* which will allow you to specifically restrict the Lambda access to only write to our DynamoDB table we created for this task - Following principle of least privilege
          
            >    - Creating the ARN
            >
            >    - *resource in* - Select *This Account*
            > 
            >    - Enter your region, in my case it was eu-west-2
            > 
            >    - Enter the name of our DynamoDB table
            > 
            >    - Then select *Add ARN*
          <img width="763" height="377" alt="Screenshot 2026-11-28 114204" src="https://github.com/user-attachments/assets/0db95dbe-76d0-442a-91e8-6f24cc36e33f" />

   - Then once the ARN is created, click *Next*
   - Review your policy then *create* it
<img width="1642" height="597" alt="Screenshot 2026-11-28 114723" src="https://github.com/user-attachments/assets/b7746eda-550f-469f-843b-2919621ef1c7" />



## API Gateway
   - Navigate to API Gateway on your AWS console
   - Select *Create API*
   - Select the type of API you want to use.
     - I selected REST API for this project.

       > **Why REST API?**
       >
       > - I used REST API because our project only requires the client to submit data and receive a response, rather than maintain a continuous connection like WebSocket.
       >
       > - REST API also provides more control over security, request handling and configuration compared to HTTP API.
   <img width="1717" height="915" alt="Screenshot 2026-11-28 131834" src="https://github.com/user-attachments/assets/c194c5e9-6936-4ae2-b0b6-8856ef208901" />

   - Begin to build the REST API
   - For API details, select *new API* to create a new one
   - Give it a name
   - Set the *Endpoint Type* to *Regional* 
   - For security policy, I chose *TLS 1.3* to ensure secure and encrypted communication between the client and API gateway.
<img width="1516" height="783" alt="Screenshot 2026-11-28 132831" src="https://github.com/user-attachments/assets/32e2f9a5-84f9-4ffe-859e-b568f9b39e0d" />

   - Once the API gateway is created, navigate to *Resources*
   - Click *Create resource*.
   - Set the resource name to *submit*.
   - Leave *Proxy resource* disabled as we only require a specific `/submit` endpoint.
   - Enable *CORS (Cross-Origin Resource Sharing)* to allow browser-based requests from a different origin.
   - Click *Create resource*.
<img width="1572" height="351" alt="Screenshot 2026-11-28 133806" src="https://github.com/user-attachments/assets/fed162e6-91cf-4f4a-ac23-5a00d3b83cb9" />

## Creating the POST method and connecting to lambda 

   - Select the `/submit` resource.
   - Click *Create method*.
     <img width="1610" height="607" alt="image" src="https://github.com/user-attachments/assets/8f25b77f-5709-4e73-94db-cdedb7b24053" />

   - Set the method type to *POST*.
   - Set the integration type to *Lambda function*.
   - Enable *Lambda proxy integration*.
   - Select the region where the Lambda function was created.
   - Select our Lambda function, `Assignment4`.
   - Click *Create method*.
<img width="1497" height="770" alt="Screenshot 2026-11-28 134956" src="https://github.com/user-attachments/assets/729454b6-2464-401e-9679-cca87f70ac62" />

## Deploying the API 
   - Navigate to stages
   - Create a new stage and name it *prod*
   - Click *Deploy*
   - Go to prod in stages, keep opening each file till you reach POST. Copy the Invoke URL
<img width="1593" height="741" alt="image" src="https://github.com/user-attachments/assets/4aa05f84-d0eb-4094-8593-0f2d845ddb64" />

## Testing the URL 

   - Open Postman
   - Create a new HTTP request
   - Set the request to POST
   - Paste the Invoke URL in
   - Then in the body, change the format to JSON
   - Then in the body input, enter the following test data
     ```json
     {
       "Name": "Roshaan"
     }
     ```
   - Click *Send* 

## Verifying our data in DynamoDB 

   - Navigate to DynamoDB on the console
   - Go to *Explore Items*
   - Select the table we created in DynamoDB
   - Verify that the submitted data has been stored - It can be seen
   - Verify the information contains the generated ID, Payload and Timestamp
<img width="1482" height="482" alt="Screenshot 2026-11-28 204617" src="https://github.com/user-attachments/assets/7663d280-0fd6-4a81-992e-71cea1809d29" />

## Verifying CloudWatch 
   - Navigate to CloudWatch on AWS
   - Under *Logs*, select *Log Management*
   - Select your Log Group. Mine was */aws/lambda/Assignment4*
   - Open the latest log
<img width="1887" height="772" alt="image" src="https://github.com/user-attachments/assets/8a469f01-5a03-4135-bc50-049c36ffb182" />

   - Verify that the Lambda function executed successfully by checking the START, END and REPORT logs.
<img width="1617" height="428" alt="Screenshot 2026-11-28 204137" src="https://github.com/user-attachments/assets/5aceb292-fbb3-40f9-8ea2-d1fc3709ac14" />










   
