pipeline {
    agent any
     options {
        skipDefaultCheckout(true)
        timestamps()
        disableConcurrentBuilds()
    }

    parameters {
        string(
            name: 'FRONTEND_DOCKER_IMAGE_TAG',
            defaultValue: '',
            description: 'setting docker image for frontend'
        )
        string(
            name: 'BACKEND_DOCKER_IMAGE_TAG' ,
            defaultValue: '' ,
            description: 'seting docker image tag for backend'
        )
    }

    environment {
        SONAR_HOME = tool "Sonar"
    }
    stages {
       
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
        stage('Install Dependencies') {
            steps {
                sh '''
                    node --version
                    npm --version
                    npm install --prefix backend
                    npm install --prefix frontend
                '''
            }
       }
        
        stage('Trivy Filesystem Scan') {
            steps {
                sh "trivy fs ."
                }
        }
        
        // stage('OWASP Dependency Check') {
        //     steps {
        //          dependencyCheck additionalArguments: '--scan ./', odcInstallation: 'OWASP'
        //         dependencyCheckPublisher pattern: '**/dependency-check-report.xml'
                    
        //     }
        // }   

        // stage('SonarQube Analysis') {
        //     steps {
        //         withSonarQubeEnv("${env.SONARQUBE_API}") {
        //             sh """
        //                 ${SONAR_HOME}/bin/sonar-scanner \
        //                 -Dsonar.projectName=${env.PROJECT_NAME} \
        //                 -Dsonar.projectKey=${env.PROJECT_KEY} \
        //                 -X
        //             """
        //          } 
        //        }
        //     }

        // stage('sonarQube Quality Gate') {
        //     steps {
        //         timeout(time: 1, unit: java.util.concurrent.TimeUnit.MINUTES) {
        //             waitForQualityGate abortPipeline: true
        //         }
        //     }
        // }

        stage('Backend Tests') {
            steps {
                sh '''
                    set -eu

                    MONGO_CONTAINER="wanderlust-mongo-${BUILD_NUMBER}"

                    docker run --detach --rm \
                        --name "$MONGO_CONTAINER" \
                        --publish 127.0.0.1::27017 \
                        mongo:7

                    attempt=0
                    while [ "$attempt" -lt 30 ]; do
                        if docker exec "$MONGO_CONTAINER" \
                            mongosh --quiet --eval 'db.adminCommand("ping").ok' \
                            >/dev/null 2>&1; then
                            break
                        fi
                        attempt=$((attempt + 1))
                        if [ "$attempt" -eq 30 ]; then
                            echo "MongoDB did not become ready for backend tests." >&2
                            exit 1
                        fi
                        sleep 2
                    done

                    MONGO_PORT="$(docker port "$MONGO_CONTAINER" 27017/tcp | sed 's/.*://')"
                    MONGODB_URI="mongodb://127.0.0.1:${MONGO_PORT}/wanderlust" \
                        REDIS_URL= \
                        npm --prefix backend test -- --watchAll=false --runInBand
                '''
            }
        }

        stage('Frontend Tests') {
            steps {
                sh '''
                    npm --prefix frontend test -- --watchAll=false || true 
                '''
            }
        }
        
        stage('docker image build') {
            steps {
                dir('backend') {
                    sh "docker build -t patilraviraj198/wanderlustbackend:${params.BACKEND_DOCKER_IMAGE_TAG} ."
                }
                dir('frontend') {
                    sh "docker build -t patilraviraj198/wanderlustfrontend:${params.FRONTEND_DOCKER_IMAGE_TAG} ."
                }
            }
        }

        stage('Docker Image Push') {
           steps {
               withCredentials([usernamePassword(
                 credentialsId: 'docker-hub-credentials',
                 usernameVariable: 'DOCKER_USER',
                 passwordVariable: 'DOCKER_PASS'
                  )]) {
                  sh '''#!/bin/bash
                     set -euo pipefail
                     trap 'docker logout >/dev/null 2>&1 || true' EXIT

                    docker login -u "$DOCKER_USER" --password-stdin <<< "$DOCKER_PASS"

                    docker push "$DOCKER_USER/wanderlustfrontend:$FRONTEND_DOCKER_IMAGE_TAG"
                    docker push "$DOCKER_USER/wanderlustbackend:$BACKEND_DOCKER_IMAGE_TAG"
                     '''
        }
    }
   }

        
        stage('Update Kubernetes Manifest') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'git-credentials',
                    usernameVariable: 'GIT_USER',
                    passwordVariable: 'GIT_PASS'
                )]) {
                    sh '''#!/bin/bash
                        set -euo pipefail

                        git config user.name "Jenkins CI"
                        git config user.email "jenkins@yourcompany.com"

                        export FRONTEND_IMAGE="patilraviraj198/wanderlustfrontend:$FRONTEND_DOCKER_IMAGE_TAG"
                        export BACKEND_IMAGE="patilraviraj198/wanderlustbackend:$BACKEND_DOCKER_IMAGE_TAG"
                        yq -i '.spec.template.spec.containers[0].image = strenv(FRONTEND_IMAGE)' kubernetes/frontend-deployment.yml
                        yq -i '.spec.template.spec.containers[0].image = strenv(BACKEND_IMAGE)' kubernetes/backend-deployment.yml

                        git add kubernetes/frontend-deployment.yml kubernetes/backend-deployment.yml
                        git diff --cached --quiet && exit 0
                        git commit -m "Update frontend and backend image tags to ${FRONTEND_DOCKER_IMAGE_TAG} [skip ci]"

                        ASKPASS="$(mktemp)"
                        trap 'rm -f "$ASKPASS"' EXIT
                        printf '#!/bin/sh\ncase "$1" in *Username*) echo "$GIT_USER";; *Password*) echo "$GIT_PASS";; esac\n' > "$ASKPASS"
                        chmod 700 "$ASKPASS"

                        export GIT_ASKPASS="$ASKPASS" GIT_TERMINAL_PROMPT=0
                        git pull --rebase --autostash origin main
                        git push origin HEAD:main
                    '''


                }
            }
        }
    }

    post {
        always {
            echo 'Pipeline finished.'
        }
        success {
            echo 'Pipeline completed successfully.'
        }
        failure {
            echo 'Pipeline failed.'
        }
    }
}