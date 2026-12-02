pipeline {
    agent any

    environment {
        // TODO: change to your Docker Hub username
        DH_USER       = "malshanethnuwan"
        // State file lives in Jenkins home -> works on both Mac and the Ubuntu PC without edits
        TFSTATE       = "${env.JENKINS_HOME}/tfstate/terraform.tfstate"
        // Homebrew paths for Mac Jenkins (harmless on Ubuntu)
        PATH          = "/opt/homebrew/bin:/usr/local/bin:${env.PATH}"
        // Avoid the Mac Docker Desktop credential helper inside Jenkins
        DOCKER_CONFIG = "${WORKSPACE}/.docker"
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    triggers { pollSCM('H/5 * * * *') }

    stages {
        stage('Build Images') {
            steps {
                // linux/amd64 so the images run on the Azure VM even when built on an Apple Silicon Mac
                sh '''
                    docker build --platform linux/amd64 \
                        -t $DH_USER/insurance-backend:$BUILD_NUMBER ./backend
                    docker build --platform linux/amd64 \
                        -t $DH_USER/insurance-frontend:$BUILD_NUMBER ./frontend
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-creds',
                                                  usernameVariable: 'U', passwordVariable: 'P')]) {
                    sh '''
                        mkdir -p "$DOCKER_CONFIG"
                        echo "$P" | docker login -u "$U" --password-stdin
                        docker push $DH_USER/insurance-backend:$BUILD_NUMBER
                        docker push $DH_USER/insurance-frontend:$BUILD_NUMBER
                    '''
                }
            }
        }

        stage('Provision Azure (Terraform)') {
            steps {
                withCredentials([
                    string(credentialsId: 'azure-client-id',       variable: 'ARM_CLIENT_ID'),
                    string(credentialsId: 'azure-client-secret',   variable: 'ARM_CLIENT_SECRET'),
                    string(credentialsId: 'azure-tenant-id',       variable: 'ARM_TENANT_ID'),
                    string(credentialsId: 'azure-subscription-id', variable: 'ARM_SUBSCRIPTION_ID'),
                    file(credentialsId: 'vm-ssh-pub',              variable: 'PUBKEY_FILE')
                ]) {
                    sh '''
                        mkdir -p "$(dirname "$TFSTATE")"
                        cd infra/terraform
                        terraform init -input=false
                        terraform apply -auto-approve -input=false -state="$TFSTATE" \
                            -var="ssh_public_key=$(cat "$PUBKEY_FILE")"
                    '''
                }
            }
        }

        stage('Deploy (Ansible)') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'vm-ssh-key',
                                                   keyFileVariable: 'KEY')]) {
                    sh '''
                        IP=$(cd infra/terraform && terraform output -state="$TFSTATE" -raw public_ip)
                        ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook \
                            -i "$IP," -u azureuser --private-key "$KEY" \
                            -e dockerhub_user=$DH_USER -e tag=$BUILD_NUMBER \
                            infra/ansible/deploy.yml
                        echo "=============================================="
                        echo "APP URL: http://$IP"
                        echo "=============================================="
                    '''
                }
            }
        }
    }

    post {
        always { sh 'docker logout || true' }
    }
}
