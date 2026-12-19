pipeline {
  agent { label 'spot' }
  triggers {
    pollSCM('H/2 * * * *')
  }
  options {
    buildDiscarder(logRotator(numToKeepStr: '10'))
    disableConcurrentBuilds()
    timeout(time: 10, unit: 'MINUTES')
  }

  // Add ONE of these per lab, then push and click Build Now once:
  //   triggers { pollSCM('H/2 * * * *') }     // Lab: Poll SCM
  //   triggers { githubPush() }               // Lab: Webhook

  stages {
    stage('Info') {
      steps {
        sh '''
          echo "Node:   $NODE_NAME"
          echo "Cause:  ${BUILD_CAUSE:-see console header}"
          git log -1 --pretty=format:"Commit: %h %an: %s"
          echo
        '''
      }
    }
    stage('Build') {
      steps { sh 'bash scripts/build.sh' }
    }
    stage('Test') {
      steps { sh 'bash scripts/test.sh' }
    }
    stage('Archive') {
      steps { archiveArtifacts artifacts: 'dist/*.tar.gz', fingerprint: true }
    }
  }

  post {
    always  { echo "Result: ${currentBuild.currentResult}" }
    cleanup { deleteDir() }
  }
}
