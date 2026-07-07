pipeline {
    agent any

    environment {
        APP_NAME     = 'task-tracker'
        IMAGE_NAME   = "task-tracker-app:${env.BUILD_NUMBER}"
        APP_PORT     = '3000'
        BASE_URL     = "http://localhost:3000"
    }

    stages {
        stage('SCM Pull') {
            steps {
                echo 'Pulling tracking updates from the active code repository...'
                checkout scm
            }
        }

        stage('Install Dependencies & Run Tests') {
            steps {
                echo 'Installing testing dependencies and executing verification units...'
                // Uses standard npm install since package-lock isn't used
                sh 'npm install'
                sh 'npm test'
            }
        }

        stage('Build Image') {
            steps {
                echo "Building secure container layout: ${env.IMAGE_NAME}"
                sh "docker build -t ${env.IMAGE_NAME} ."
            }
        }

        stage('Deploy') {
            steps {
                echo 'Spawning isolated production stacks through Docker Compose...'
                // Launches the stack in detached background mode
                sh 'docker compose up -d --build'
                
                echo 'Awaiting container node transitions to green/healthy status...'
                // Polls the docker container health check we wrote into docker-compose
                sh '''
                    attempt=1
                    until [ $attempt -gt 6 ] || docker ps | grep task-tracker-app | grep -q "(healthy)"; do
                        echo "Polling instance lifecycle channels (Attempt $attempt)..."
                        sleep 5
                        attempt=$((attempt+1))
                    done
                '''
            }
        }

        stage('Verify Deployment (Curl)') {
            steps {
                echo 'Validating operational application paths...'
                script {
                    // 1. Root Endpoint
                    echo "--- Validating Index Context Route (/) ---"
                    sh "curl -sS -i ${env.BASE_URL}/"

                    // 2. Health Endpoint
                    echo "--- Validating Microservice Health Route (/health) ---"
                    sh "curl -sS -i ${env.BASE_URL}/health"

                    // 3. Domain API Path
                    echo "--- Validating Domain API Path (/api/tasks) ---"
                    sh "curl -sS -i ${env.BASE_URL}/api/tasks"
                }
            }
        }
    }

    post {
        always {
            echo 'Initiating post-build lifecycle purging loops...'
            // Drops containers to keep the host clean
            sh 'docker compose down'
            // Purges dangling image layers to save disk space
            sh 'docker image prune -f'
            // Wipes the workspace directory on the executor node
            cleanWs()
        }
    }
}
