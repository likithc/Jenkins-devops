pipeline {
    agent any

    environment {
        APP_NAME   = 'task-tracker'
        IMAGE_NAME = "task-tracker-app:${env.BUILD_NUMBER}"
        BASE_URL   = "http://localhost:3000"
    }

    stages {
        stage('SCM Pull') {
            steps { checkout scm }
        }

        stage('Test') {
            steps {
                sh 'npm install && npm test'
            }
        }

        stage('Build Image') {
            steps {
                sh "docker build -t ${env.IMAGE_NAME} ."
            }
        }

       stage('Deploy') {
            steps {
HEAD
                sh 'docker rm -f task-tracker-app || true'
                sh 'docker compose down && docker compose up -d --build'
                echo 'Wiping out any existing containers named task-tracker-app globally...'
                // This ignores errors if the container doesn't exist, but forces removal if it does!
                
                
                echo 'Clearing any pre-existing project stacks...'
                sh 'docker compose down'
                
                echo 'Spawning isolated production stacks through Docker Compose...'
                sh 'docker compose up -d --build'
                
                echo 'Awaiting container node transitions to green/healthy status...'

                sh '''
                    attempt=1
                    while [ $attempt -le 6 ] && ! docker ps | grep task-tracker-app | grep -q "(healthy)"; do
                        echo "Waiting for healthcheck (Attempt $attempt)..."
                        sleep 5; attempt=$((attempt+1))
                    done
                '''
            }
        }

        stage('Verify') {
            steps {
                script {
                    sh "curl -sS -i ${env.BASE_URL}/"
                    sh "curl -sS -i ${env.BASE_URL}/health"
                    sh "curl -sS -i ${env.BASE_URL}/api/tasks"
                }
            }
        }
    }

    post {
        always {
            sh 'docker compose down && docker image prune -f'
            cleanWs()
        }
    }
}
