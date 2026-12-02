
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'sasoundous/convertisseur-temperature'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
                sh 'git log -1 --oneline'
            }
        }

        stage('Installation') {
            steps {
                sh '''
                    python3 -m venv venv
                    venv/bin/pip install -r requirements.txt
                '''
            }
        }

        stage('Tests unitaires') {
            steps {
                sh '''
                    venv/bin/pytest --junitxml=rapport.xml
                '''
            }
            post {
                always {
                    junit 'rapport.xml'
                }
            }
        }

        stage('Build image') {
            steps {
                sh '''
                    docker build \
                      -t $IMAGE_NAME:$BUILD_NUMBER \
                      -t $IMAGE_NAME:latest .
                '''
            }
        }

        stage('Test de l’image') {
            steps {
                sh '''
                    trap 'docker rm -f convertisseur-test >/dev/null 2>&1 || true' EXIT

                    docker run -d --name convertisseur-test $IMAGE_NAME:$BUILD_NUMBER

                    docker exec convertisseur-test python -c "import time, urllib.request; exec('for i in range(30):\\n try:\\n  urllib.request.urlopen(\\'http://localhost:8501/_stcore/health\\', timeout=2)\\n  break\\n except Exception:\\n  time.sleep(1)\\nelse:\\n raise SystemExit(1)')"
                '''
            }
        }

        stage('Push Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub',
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        echo "$DOCKERHUB_TOKEN" | docker login \
                          -u "$DOCKERHUB_USER" --password-stdin

                        docker push $IMAGE_NAME:$BUILD_NUMBER
                        docker push $IMAGE_NAME:latest
                    '''
                }
            }
        }
    }

    post {
        always {
            sh 'docker logout || true'
        }
    }
}
