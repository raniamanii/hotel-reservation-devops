pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        timestamps()
    }

    environment {
        AWS_REGION            = 'us-east-1'
        AWS_ACCESS_KEY_ID     = credentials('aws-access-key-id')
        AWS_SECRET_ACCESS_KEY = credentials('aws-secret-access-key')
        AWS_SESSION_TOKEN     = credentials('aws-session-token')
        SERVICES              = 'api-gateway ms-hotels ms-reservations ms-notifications'
    }

    stages {
        stage('Préparation') {
            steps {
                script {
                    def commit = sh(script: 'git rev-parse --short HEAD', returnStdout: true).trim()
                    env.IMAGE_TAG = "${env.BUILD_NUMBER}-${commit}"
                    def account = sh(script: 'aws sts get-caller-identity --query Account --output text', returnStdout: true).trim()
                    env.REGISTRY = "${account}.dkr.ecr.${env.AWS_REGION}.amazonaws.com"
                }
            }
        }

        stage('Build') {
            steps {
                sh '''
                    set -eu
                    for s in $SERVICES; do
                        docker build --pull -f $s/Dockerfile -t $REGISTRY/hotel/$s:$IMAGE_TAG .
                    done
                '''
            }
        }

        stage('Scan Trivy') {
            steps {
                sh '''
                    set -eu
                    for s in $SERVICES; do
                        trivy image --scanners vuln --severity CRITICAL --ignore-unfixed \
                            --exit-code 1 $REGISTRY/hotel/$s:$IMAGE_TAG
                    done
                '''
            }
        }

        stage('Push ECR') {
            steps {
                sh '''
                    set -eu
                    export DOCKER_CONFIG="$WORKSPACE/.docker"
                    aws ecr get-login-password --region $AWS_REGION \
                        | docker login --username AWS --password-stdin $REGISTRY
                    for s in $SERVICES; do
                        docker push $REGISTRY/hotel/$s:$IMAGE_TAG
                    done
                '''
            }
        }
    }

    post {
        always {
            sh 'rm -rf "$WORKSPACE/.docker"'
        }
    }
}
