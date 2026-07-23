# Wanderlust Mega Project End to End Implementation
=======
# Wanderlust Project End to End Implementation
>>>>>>> 88cb6d8ebbbaf1d6f3cebfdf71de37bd227db053

### In this we will deploy an end to end three tier MERN stack application on EKS cluster.


## Tech stack used in this project:
- GitHub (Code)
- Docker (Containerization)
- Jenkins (CI)
- OWASP (Dependency check)
- SonarQube (Quality)
- Trivy (Filesystem Scan)
- ArgoCD (CD)
- Redis (Caching)
- AWS EKS (Kubernetes)
- Helm (Monitoring using grafana and prometheus)

### How pipeline will look after deployment:
- <b>CI pipeline to build and push</b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/a2c904c36583d90c63040c434032621026ad0b36/Assets/Screenshot%202026-07-22%20162322.png)

- <b>CD pipeline to update application version</b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/a2c904c36583d90c63040c434032621026ad0b36/Assets/Screenshot%202026-07-22%20162407.png)

- <b>ArgoCD application for deployment on EKS</b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20114154.png)

#
> [!Important]
> Below table helps you to navigate to the particular tool installation section fast.

| Tech stack    | Installation |
| -------- | ------- |
| Jenkins Master | <a href="#Jenkins">Install and configure Jenkins</a>     |
| eksctl | <a href="#EKS">Install eksctl</a>     |
| Argocd | <a href="#Argo">Install and configure ArgoCD</a>     |
| Jenkins-Worker Setup | <a href="#Jenkins-worker">Install and configure Jenkins Worker Node</a>     |
| OWASP setup | <a href="#Owasp">Install and configure OWASP</a>     |
| SonarQube | <a href="#Sonar">Install and configure SonarQube</a>     |
| Email Notification Setup | <a href="#Mail">Email notification setup</a>     |
| Monitoring | <a href="#Monitor">Prometheus and grafana setup using helm charts</a>
| Clean Up | <a href="#Clean">Clean up</a>     |
#

### Pre-requisites to implement this project:
#

> [!Note]
> This project will be implemented on Mumbai ap-south-1
- <b>Create 1 Master machine on AWS with 2CPU, 8GB of RAM (m7i-flex.largee) and 29 GB of storage and install Docker on it.</b>
#
- <b>Open the below ports in security group of master machine and also attach same security group to Jenkins worker node (We will create worker node shortly)</b>
![image](https://github.com/user-attachments/assets/4e5ecd37-fe2e-4e4b-a6ba-14c7b62715a3)

> [!Note]
> We are creating this master machine because we will configure Jenkins master, eksctl, EKS cluster creation from here.

Install & Configure Docker by using below command, "NewGrp docker" will refresh the group config hence no need to restart the EC2 machine.

```bash
sudo apt-get update
```
```bash
sudo apt-get install docker.io -y
sudo usermod -aG docker ubuntu && newgrp docker
```
#
- <b id="Jenkins">Install and configure Jenkins (Master machine)</b>
```bash
sudo apt update
sudo apt install fontconfig openjdk-21-jdk -y
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt update
sudo apt install jenkins -y

```
- <b>Now, access Jenkins Master on the browser on port 8080 and configure it</b>.
#
- <b id="EKS">Create EKS Cluster on AWS (Master machine)</b>
  - IAM user with **access keys and secret access keys**
  - AWSCLI should be configured
  ```bash
  curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
  sudo apt install unzip
  unzip awscliv2.zip
  sudo ./aws/install
  aws configure
  ```

  - Install **kubectl** (Master machine)
  ```bash
  curl -o kubectl https://amazon-eks.s3.us-west-2.amazonaws.com/1.19.6/2021-01-05/bin/linux/amd64/kubectl
  chmod +x ./kubectl
  sudo mv ./kubectl /usr/local/bin
  kubectl version --short --client
  ```

  - Install **eksctl** (Master machine) 
  ```bash
  curl --silent --location "https://github.com/weaveworks/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz" | tar xz -C /tmp
  sudo mv /tmp/eksctl /usr/local/bin
  eksctl version
  ```
  
  - <b>Create EKS Cluster (Master machine)</b>
  ```bash
  eksctl create cluster --name=wanderlust \
                      --region=ap-south-1 \
                      --version=1.31 \
                      --without-nodegroup
  ```
  - <b>Associate IAM OIDC Provider (Master machine)</b>
  ```bash
  eksctl utils associate-iam-oidc-provider \
    --region ap-south-1 \
    --cluster wanderlust \
    --approve
  ```
  - <b>Create Nodegroup (Master machine)</b>
  ```bash
  eksctl create nodegroup --cluster=wanderlust \
                       --region=ap-south-1 \
                       --name=wanderlust \
                       --node-type=m7i-flex.large \
                       --nodes=2 \
                       --nodes-min=2 \
                       --nodes-max=2 \
                       --node-volume-size=29 \
                       --ssh-access \
                       --ssh-public-key=eks-nodegroup-key 
  ```
> [!Note]
>  Make sure the ssh-public-key "eks-nodegroup-key is available in your aws account"
#
- <b id="Jenkins-worker">Setting up jenkins worker node</b>
  - Create a new EC2 instance (Jenkins Worker) with 2CPU, 8GB of RAM (m7i-flex.large) and 29 GB of storage and install java on it
  ```bash
  sudo apt update -y
  sudo apt install fontconfig openjdk-21-jdk -y
  ```
  - Create an IAM role with <mark>administrator access</mark> attach it to the jenkins worker node <mark>Select Jenkins worker node EC2 instance --> Actions --> Security --> Modify IAM role</mark>
  ![image](https://github.com/user-attachments/assets/1a9060db-db11-40b7-86f0-47a65e8ed68b)

  - Configure AWSCLI \
  ```bash
  sudo su
  ```
  ```bash
  curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
  sudo apt install unzip
  unzip awscliv2.zip
  sudo ./aws/install
  aws configure
  ```
#
  - <b>generate ssh keys (Master machine) to setup jenkins master-slave</b>
  ```bash
  ssh-keygen
  ```
  ![image](https://github.com/user-attachments/assets/0c8ecb74-1bc5-46f9-ad55-1e22e8092198)
#
  - <b>Now move to directory where your ssh keys are generated and copy the content of public key and paste to authorized_keys file of the Jenkins worker node.</b>
#
  - <b>Now, go to the jenkins master and navigate to <mark>Manage jenkins --> Nodes</mark>, and click on Add node </b>
    - <b>name:</b> Node
    - <b>type:</b> permanent agent
    - <b>Number of executors:</b> 2
    - Remote root directory
    - <b>Labels:</b> Node
    - <b>Usage:</b> Only build jobs with label expressions matching this node
    - <b>Launch method:</b> Via ssh
    - <b>Host:</b> \<public-ip-worker-jenkins\>
    - <b>Credentials:</b> <mark>Add --> Kind: ssh username with private key --> ID: Worker --> Description: Worker --> Username: root --> Private key: Enter directly --> Add Private key</mark>
    - <b>Host Key Verification Strategy:</b> Non verifying Verification Strategy
    - <b>Availability:</b> Keep this agent online as much as possible
#
  - And your jenkins worker node is added
  ![image](https://github.com/user-attachments/assets/cab93696-a4e2-4501-b164-8287d7077eef)

# 
- <b id="docker">Install docker (Jenkins Worker)</b>

```bash
sudo apt install docker.io -y
sudo usermod -aG docker ubuntu && newgrp docker
```
#
- <b id="Sonar">Install and configure SonarQube (Master machine)</b>
```bash
docker run -itd --name SonarQube-Server -p 9000:9000 sonarqube:lts-community
```
#
- <b id="Trivy">Install Trivy (Jenkins Worker)</b>
```bash
sudo apt-get install wget gnupg
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" | sudo tee -a /etc/apt/sources.list.d/trivy.list
sudo apt-get update
sudo apt-get install trivy
```
#
- <b id="Argo">Install and Configure ArgoCD (Master Machine)</b>
  - <b>Create argocd namespace</b>
  ```bash
  kubectl create namespace argocd
  ```
  - <b>Apply argocd manifest</b>
  ```bash
  kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
  ```
  - <b>Make sure all pods are running in argocd namespace</b>
  ```bash
  watch kubectl get pods -n argocd
  ```
  - <b>Install argocd CLI</b>
  ```bash
  sudo curl --silent --location -o /usr/local/bin/argocd https://github.com/argoproj/argo-cd/releases/download/v2.4.7/argocd-linux-amd64
  ```
  - <b>Provide executable permission</b>
  ```bash
  sudo chmod +x /usr/local/bin/argocd
  ```
  - <b>Check argocd services</b>
  ```bash
  kubectl get svc -n argocd
  ```
  - <b>Change argocd server's service from ClusterIP to NodePort</b>
  ```bash
  kubectl patch svc argocd-server -n argocd -p '{"spec": {"type": "NodePort"}}'
  ```
  - <b>Confirm service is patched or not</b>
  ```bash
  kubectl get svc -n argocd
  ```
  - <b> Check the port where ArgoCD server is running and expose it on security groups of a worker node</b>
  ![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20103846.png)
  - <b>Access it on browser, click on advance and proceed with</b>
  ```bash
  <public-ip-worker>:<port>
  ```
  ![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20104052.png)
  ![image](https://github.com/user-attachments/assets/1ffa85c3-9055-49b4-aab0-0947b95f0dd2)
  - <b>Fetch the initial password of argocd server</b>
  ```bash
  kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo
  ```
  - <b>Username: admin</b>
  - <b> Now, go to <mark>User Info</mark> and update your argocd password
#
## Steps to add email notification
- <b id="Mail">Go to your Jenkins Master EC2 instance and allow 465 port number for SMTPS</b>
#
- <b>Now, we need to generate an application password from our gmail account to authenticate with jenkins</b>
  - <b>Open gmail and go to <mark>Manage your Google Account --> Security</mark></b>
> [!Important]
> Make sure 2 step verification must be on

  ![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20122655.png)

  - <b>Search for <mark>App password</mark> and create a app password for jenkins</b>
  ![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20122721.png)
  ![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20122932.png)
  
#
- <b> Once, app password is create and go back to jenkins <mark>Manage Jenkins --> Credentials</mark> to add username and password for email notification</b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20123201.png)

# 
- <b> Go back to <mark>Manage Jenkins --> System</mark> and search for <mark>Extended E-mail Notification</mark></b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20123054.png)
#
- <b>Scroll down and search for <mark>E-mail Notification</mark> and setup email notification</b>
> [!Important]
> Enter your gmail password which we copied recently in password field <mark>E-mail Notification --> Advance</mark>


#
## Steps to implement the project:
- <b>Go to Jenkins Master and click on <mark> Manage Jenkins --> Plugins --> Available plugins</mark> install the below plugins:</b>
  - OWASP
  - SonarQube Scanner
  - Docker
  - Pipeline: Stage View
#
- <b id="Owasp">Configure OWASP, move to <mark>Manage Jenkins --> Plugins --> Available plugins</mark> (Jenkins Worker)</b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20123306.png)

- <b id="Sonar">After OWASP plugin is installed, Now move to <mark>Manage jenkins --> Tools</mark> (Jenkins Worker)</b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20123347.png)
#
- <b>Login to SonarQube server and create the credentials for jenkins to integrate with SonarQube</b>
  - Navigate to <mark>Administration --> Security --> Users --> Token</mark>
  ![image](https://github.com/user-attachments/assets/86ad8284-5da6-4048-91fe-ac20c8e4514a)
  ![image](https://github.com/user-attachments/assets/6bc671a5-c122-45c0-b1f0-f29999bbf751)
  ![image](https://github.com/user-attachments/assets/e748643a-e037-4d4c-a9be-944995979c60)

#
- <b>Now, go to <mark> Manage Jenkins --> credentials</mark> and add Sonarqube credentials:</b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20123505.png)
#
- <b>Go to <mark> Manage Jenkins --> Tools</mark> and search for SonarQube Scanner installations:</b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20123337.png)
#
- <b> Go to <mark> Manage Jenkins --> credentials</mark> and add Github credentials to push updated code from the pipeline:</b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20123450.png)
> [!Note]
> While adding github credentials add Personal Access Token in the password field.
#
- <b>Go to <mark> Manage Jenkins --> System</mark> and search for SonarQube installations:</b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20123000.pnga)
#
- <b>Now again, Go to <mark> Manage Jenkins --> System</mark> and search for Global Trusted Pipeline Libraries:</b
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20123018.png)
#
- <b>Login to SonarQube server, go to <mark>Administration --> Webhook</mark> and 
 </b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20114515.png)

#
- <b>Now, go to github repository and under <mark>Automations</mark> directory update the <mark>instance-id</mark> field on both the <mark>updatefrontendnew.sh updatebackendnew.sh</mark> with the k8s worker's instance id</b>

#
- <b>Navigate to <mark> Manage Jenkins --> credentials</mark> and add credentials for docker login to push docker image:</b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20122521.png)
#
- <b>Create a <mark>Wanderlust-CI</mark> pipeline</b>
![image](https://github.com/user-attachments/assets/55c7b611-3c20-445f-a49c-7d779894e232)

#
- <b>Create one more pipeline <mark>Wanderlust-CD</mark></b>
![image](https://github.com/user-attachments/assets/23f84a93-901b-45e3-b4e8-a12cbed13986)
![image](https://github.com/user-attachments/assets/ac79f7e6-c02c-4431-bb3b-5c7489a93a63)
![image](https://github.com/user-attachments/assets/46a5937f-e06e-4265-ac0f-42543576a5cd)
#
- <b>Provide permission to docker socket so that docker build and push command do not fail (Jenkins Worker)</b>
```bash
chmod 777 /var/run/docker.sock
```
![image](https://github.com/user-attachments/assets/e231c62a-7adb-4335-b67e-480758713dbf)
#
- <b> Go to Master Machine and add our own eks cluster to argocd for application deployment using cli</b>
  - <b>Login to argoCD from CLI</b>
  ```bash
   argocd login 13.204.159.151:31865 --username admin
  ```
> [!Tip]
> 13.204.159.151:31865 --> This should be your argocd url

  ![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20104852.png)

  - <b>Check how many clusters are available in argocd </b>
  ```bash
  argocd cluster list
  ```
  ![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20104943.png)
  - <b>Get your cluster name</b>
  ```bash
  kubectl config get-contexts
  ```
  ![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20105012.png)
  - <b>Add your cluster to argocd</b>
  ```bash
  argocd cluster add adminWanderlust@wanderlust.ap-south-1.eksctl.io --name wanderlust-eks-cluster
  ```
  > [!Tip]
  > Wanderlust@wanderlust.us-west-1.eksctl.io --> This should be your EKS Cluster Name.

  ![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20105241.png)
  - <b> Once your cluster is added to argocd, go to argocd console <mark>Settings --> Clusters</mark> and verify it</b>
  ![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20105712.png)
#
- <b>Go to <mark>Settings --> Repositories</mark> and click on <mark>Connect repo</mark> </b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20105600.png)
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20105650.png)
> [!Note]
> Connection should be successful

- <b>Now, go to <mark>Applications</mark> and click on <mark>New App</mark></b>

![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20105752.png)

> [!Important]
> Make sure to click on the <mark>Auto-Create Namespace</mark> option while creating argocd application

![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20105833.png)
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20105925.png)

- <b>your application is deployed on AWS EKS Cluster</b>
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20110024.png)
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20114154.png)
- <b>Open port 31000 and 31100 on worker node and Access it on browser</b>
```bash
<worker-public-ip>:31000
```
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20121956.png)
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20114106.png)
- <b>Email Notification</b>


#
## How to monitor EKS cluster, kubernetes components and workloads using prometheus and grafana via HELM (On Master machine)
- <p id="Monitor">Install Helm Chart</p>
```bash
curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3
```
```bash
chmod 700 get_helm.sh
```
```bash
./get_helm.sh
```

#
-  Add Helm Stable Charts for Your Local Client
```bash
helm repo add stable https://charts.helm.sh/stable
```

#
- Add Prometheus Helm Repository
```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
```

#
- Create Prometheus Namespace
```bash
kubectl create namespace prometheus
```
```bash
kubectl get ns
```

#
- Install Prometheus using Helm
```bash
helm install stable prometheus-community/kube-prometheus-stack -n prometheus
```

#
- Verify prometheus installation
```bash
kubectl get pods -n prometheus
```

#
- Check the services file (svc) of the Prometheus
```bash
kubectl get svc -n prometheus
```

#
- Expose Prometheus and Grafana to the external world through Node Port
> [!Important]
> change it from Cluster IP to NodePort after changing make sure you save the file and open the assigned nodeport to the service.

```bash
kubectl edit svc stable-kube-prometheus-sta-prometheus -n prometheus
```
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20110621.png)


#
- Verify service
```bash
kubectl get svc -n prometheus
```

#
- Now,let’s change the SVC file of the Grafana and expose it to the outer world
```bash
kubectl edit svc stable-grafana -n prometheus
```
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20110739.png)

#
- Check grafana service
```bash
kubectl get svc -n prometheus
```

#
- Get a password for grafana
```bash
kubectl get secret --namespace prometheus stable-grafana -o jsonpath="{.data.admin-password}" | base64 --decode ; echo
```
> [!Note]
> Username: admin

#
- Now, view the Dashboard in Grafana
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20113802.png)
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20113833.png)
![image](https://github.com/ravirajpatil198/wanderlust-project/blob/79dfa17d59bd678ed9ae0240421f60b86752bc3c/Assets/Screenshot%202026-07-23%20114036.png)


#
## Clean Up
- <b id="Clean">Delete eks cluster</b>
```bash
eksctl delete cluster --name=wanderlust --ap-south-1
```

#
