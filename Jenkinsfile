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
                echo 'Wiping out any existing containers named task-tracker-app globally...'
                // This ignores errors if the container doesn't exist, but forces removal if it does!
                sh 'docker rm -f task-tracker-app || true'
                
                echo 'Clearing any pre-existing project stacks...'
                sh 'docker compose down'
                
                echo 'Spawning isolated production stacks through Docker Compose...'
                sh 'docker compose up -d --build'
                
                echo 'Awaiting container node transitions to green/healthy status...'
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
            // Drops the running workspace container to prevent background hanging resources
            sh 'docker compose down'
            // Purges dangling image layers to save host storage space
            sh 'docker image prune -f'
            // Clears Jenkins local execution workspace files
            cleanWs()
        }
    }
}
