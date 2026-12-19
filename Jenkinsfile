pipeline {
  agent { label 'linux' }

  options {
    buildDiscarder(logRotator(numToKeepStr: '10'))
    disableConcurrentBuilds()
    timeout(time: 15, unit: 'MINUTES')
  }

  triggers {
    githubPush()
    pollSCM('H/30 * * * *')
    cron('H/2 * * * *')
  }

  stages {
    stage('Info') {
      steps {
        echo "Build cause: ${currentBuild.getBuildCauses()}"
        sh 'date; hostname'
      }
    }
    stage('Build') {
      steps { sh 'bash scripts/build.sh' }
    }
    stage('Test') {
      steps { sh 'bash scripts/test.sh' }
    }
    stage('Nightly report') {
      when { triggeredBy 'TimerTrigger' }
      steps { echo "NIGHTLY RUN at $(date)" ; sh 'echo "nightly report generated: $(date)"' }
    }
    stage('Archive') {
      when { not { triggeredBy 'TimerTrigger' } }
      steps { archiveArtifacts artifacts: 'dist/*.tar.gz', fingerprint: true }
    }
  }

  post {
    always  { echo "Finished with status: ${currentBuild.currentResult}" }
    cleanup { deleteDir() }
  }
}
